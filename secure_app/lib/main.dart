import 'package:flutter/material.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:http/http.dart' as http;
import 'dart:convert';

class EncryptionHelper {
  static final key = encrypt.Key.fromUtf8('0123456789abcdef0123456789abcdef'); // 32 bytes para AES-256
  static final iv = encrypt.IV.fromUtf8('abcdef9876543210'); // 16 bytes

  static String encryptData(String plainText) {
    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    return encrypted.base64;
  }

  static String decryptData(String encryptedText) {
    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));
    final decrypted = encrypter.decrypt64(encryptedText, iv: iv);
    return decrypted;
  }
}

void main() {
  runApp(const SecureLoginApp());
}

class SecureLoginApp extends StatelessWidget {
  const SecureLoginApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isEncryptedPasswordVisible = false;
  bool _isDecryptedPasswordVisible = false;
  String? _encryptedPassword;
  String? _decryptedPassword;

  void _encryptPassword() {
    String password = _passwordController.text.trim();
    if (password.isEmpty) {
      return;
    }
    setState(() {
      _encryptedPassword = EncryptionHelper.encryptData(password);
      _decryptedPassword = null;
      _isEncryptedPasswordVisible = false;
    });
  }

  void _sendDataToServer() async {
    final String name = _nameController.text.trim();
    final String email = _emailController.text.trim();
    final String? password = _encryptedPassword;

    if (name.isEmpty || email.isEmpty || password == null) {
      return;
    }

    final url = Uri.parse("http://127.0.0.1:3000/enviar");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nombre": name,
          "correo": email,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        setState(() {
          _decryptedPassword = responseData["decryptedPassword"];
        });
      }
    } catch (e) {
      print("Error de conexión: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registro Seguro")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Nombre",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: "Correo Electrónico",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: "Contraseña",
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _encryptPassword,
              icon: const Icon(Icons.lock),
              label: const Text("Cifrar Contraseña"),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _sendDataToServer,
              icon: const Icon(Icons.send),
              label: const Text("Enviar Datos"),
            ),
            const SizedBox(height: 20),
            if (_encryptedPassword != null) ...[
              const Text("Contraseña Encriptada:"),
              SelectableText(
                _isEncryptedPasswordVisible ? _encryptedPassword! : "••••••••••••••••",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              IconButton(
                icon: Icon(
                  _isEncryptedPasswordVisible ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _isEncryptedPasswordVisible = !_isEncryptedPasswordVisible;
                  });
                },
              ),
            ],
            if (_decryptedPassword != null) ...[
              const Text("Contraseña Descifrada desde el Servidor:"),
              SelectableText(
                _isDecryptedPasswordVisible ? _decryptedPassword! : "••••••••••••••••",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              IconButton(
                icon: Icon(
                  _isDecryptedPasswordVisible ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _isDecryptedPasswordVisible = !_isDecryptedPasswordVisible;
                  });
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}