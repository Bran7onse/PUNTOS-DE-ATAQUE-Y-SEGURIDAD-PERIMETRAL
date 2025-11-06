const express = require('express');
const crypto = require('crypto');
const bodyParser = require('body-parser');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(bodyParser.json());

const key = '0123456789abcdef0123456789abcdef'; // 32 bytes para AES-256
const iv = 'abcdef9876543210'; // 16 bytes para IV

function decryptData(encryptedText) {
    try {
        let decipher = crypto.createDecipheriv('aes-256-cbc', Buffer.from(key, 'utf8'), Buffer.from(iv, 'utf8'));
        let decrypted = Buffer.concat([decipher.update(Buffer.from(encryptedText, 'base64')), decipher.final()]);
        return decrypted.toString();
    } catch (error) {
        console.error("Error al desencriptar los datos:", error.message);
        return null;
    }
}

// Ruta GET para verificar si el servidor está activo
app.get('/', (req, res) => {
    res.send('Servidor funcionando correctamente. Usa POST /enviar para enviar datos encriptados.');
});

// Ruta para manejar la recepción de datos
app.post('/enviar', (req, res) => {
    try {
        const { nombre, correo, password } = req.body;

        console.log("Datos recibidos:");
        console.log("Nombre:", nombre);
        console.log("Correo:", correo);
        console.log("Contraseña encriptada:", password);

        const decryptedPassword = decryptData(password);
        if (!decryptedPassword) {
            return res.status(400).json({ message: "Error en la desencriptación de la contraseña" });
        }

        console.log("Contraseña desencriptada:", decryptedPassword);

        res.json({
            message: "Datos recibidos correctamente",
            nombre: nombre,
            correo: correo,
            encryptedPassword: password,  // Se envía la contraseña encriptada
            decryptedPassword: decryptedPassword  // Se envía la contraseña desencriptada
        });
    } catch (error) {
        res.status(500).json({ message: "Error al procesar los datos", error: error.message });
    }
});

const PORT = 3000;
app.listen(PORT, () => {
    console.log(`Servidor corriendo en http://localhost:${PORT}`);
});
