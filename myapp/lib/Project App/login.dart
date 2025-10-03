import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:myapp/Project%20App/Borrowlistlecturer.dart';
import 'package:myapp/Project%20App/Borrowliststudent.dart';
import 'package:myapp/Project%20App/EditlistStaff.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'register.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final String url = 'http://192.168.95.1:3000'; 
  bool isWaiting = false;
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  String errorMessage = '';

  void popDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _login() async {
    if (usernameController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      setState(() {
        errorMessage = 'Please enter both username and password.';
      });
      return;
    }

    setState(() {
      isWaiting = true;
      errorMessage = '';
    });

    try {
      Uri uri = Uri.parse('$url/login'); 
      Map account = {
        'username': usernameController.text.trim(),
        'password': passwordController.text.trim()
      };

      // Send POST request to login API
      http.Response response = await http.post(
        uri,
        body: jsonEncode(account),
        headers: {'Content-Type': 'application/json'},
      ).timeout(
        const Duration(seconds: 10),
      );

      // Check response status and handle accordingly
      if (response.statusCode == 200) {
        // Parse the JSON response body
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        String token = responseData['token']; // Assuming the response body contains a 'token'

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);

        // Decode the JWT token
        final jwt = JWT.decode(token);
        Map payload = jwt.payload;

        // Navigate based on role
        if (payload['role'] == 3) {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (BuildContext context) => const BorrowlistLecturer()),
          );
        } else if (payload['role'] == 1) {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (BuildContext context) => const Borrowliststudent()),
          );
        } else if (payload['role'] == 2) {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (BuildContext context) => const EditlistStaff()),
          );
        } else {
          popDialog('Error', 'Invalid role.');
        }
      } else {
        // Handle API error response
        setState(() {
          errorMessage = response.body;
        });
      }
    } on TimeoutException {
      popDialog('Error', 'Timeout error, please try again.');
    } catch (e) {
      popDialog('Error', 'An unknown error occurred. Please try again.');
    } finally {
      setState(() {
        isWaiting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            stops: [0.0, 0.17, 0.6, 1.0],
            colors: [
              Color(0xFFBFDBFE),
              Color(0xFFAAC3E2),
              Color(0xFFFBFCFE),
              Color(0xFFFFFFFF),
            ],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 50),
            const Text(
              'Login',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                fontFamily: 'Righteous',
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sign in',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildTextField('Username', Icons.person,
                          controller: usernameController),
                      const SizedBox(height: 16),
                      _buildTextField('Password', Icons.lock,
                          isPassword: true, controller: passwordController),
                      const SizedBox(height: 20),
                      if (errorMessage.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10.0),
                          child: Text(
                            errorMessage,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: _login,
                          child: const Text(
                            'LOGIN',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'AlbertSans',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              "Don't have an account? ",
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: 'Roboto',
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RegisterScreen(),
                                  ),
                                );
                              },
                              child: const Text(
                                'Sign up',
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Roboto',
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, IconData icon,
      {bool isPassword = false, required TextEditingController controller}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
    );
  }
}
