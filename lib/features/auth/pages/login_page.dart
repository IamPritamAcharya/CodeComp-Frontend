import 'dart:html' as html;
import 'package:flutter/material.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            html.window.location.href =
                "http://localhost:8081/oauth2/authorization/google";
          },
          child: const Text("Login with Google"),
        ),
      ),
    );
  }
}
