import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const VulnerableApp());
}

class VulnerableApp extends StatelessWidget {
  const VulnerableApp({super.key});

  // VULN 1: Hardcoded fake secrets
  // These are fake values for testing Semgrep / secrets scanning only.
  static const String apiKey = 'sk_test_51FAKE_SECRET_KEY_FOR_TESTING_ONLY';
  static const String adminPassword = 'P@ssw0rd123!';
  static const String jwtToken =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.fake.payload.signature';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vulnerable Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.red,
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String result = 'Enter credentials and press Login';

  // VULN 2: Plain HTTP URL instead of HTTPS
  final String insecureApiUrl = 'http://example.com/api/login';

  Future<void> vulnerableLogin() async {
    final String email = emailController.text;
    final String password = passwordController.text;

    // VULN 3: Logging sensitive information
    debugPrint('User email: $email');
    debugPrint('User password: $password');
    debugPrint('API key: ${VulnerableApp.apiKey}');
    debugPrint('JWT token: ${VulnerableApp.jwtToken}');

    // VULN 4: SQL injection-style unsafe string concatenation
    final String unsafeQuery =
        "SELECT * FROM users WHERE email = '$email' AND password = '$password'";

    debugPrint('Unsafe SQL query: $unsafeQuery');

    // VULN 5: Weak random number generator for security-sensitive value
    final int insecureOtp = Random().nextInt(999999);
    debugPrint('Generated insecure OTP: $insecureOtp');

    // VULN 6: Accepting all bad SSL certificates
    final HttpClient client = HttpClient();
    client.badCertificateCallback = (
      X509Certificate certificate,
      String host,
      int port,
    ) {
      return true;
    };

    try {
      // VULN 7: Sending credentials over insecure HTTP
      final Uri uri = Uri.parse(
        '$insecureApiUrl?email=$email&password=$password',
      );

      final HttpClientRequest request = await client.getUrl(uri);
      request.headers.set('Authorization', 'Bearer ${VulnerableApp.jwtToken}');

      final HttpClientResponse response = await request.close();

      setState(() {
        result = 'Login request sent. Status code: ${response.statusCode}';
      });
    } catch (error) {
      setState(() {
        result = 'Request failed: $error';
      });
    } finally {
      client.close();
    }
  }

  void fakeAdminCheck() {
    final String password = passwordController.text;

    // VULN 8: Hardcoded password comparison
    if (password == VulnerableApp.adminPassword) {
      setState(() {
        result = 'Admin login successful';
      });
    } else {
      setState(() {
        result = 'Admin login failed';
      });
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vulnerable Flutter Demo'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 48,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Intentionally Vulnerable App',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: false,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: vulnerableLogin,
                    child: const Text('Login'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: fakeAdminCheck,
                    child: const Text('Fake Admin Check'),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    result,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}