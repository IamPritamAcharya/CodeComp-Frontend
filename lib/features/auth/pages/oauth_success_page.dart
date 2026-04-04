import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';

class OAuthSuccessPage extends StatelessWidget {
  const OAuthSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uri = Uri.base;

    final token = uri.queryParameters['token'];
    final userId = int.parse(uri.queryParameters['userId'] ?? "0");
    final email = uri.queryParameters['email'] ?? "";

    if (token != null) {
      context.read<AuthBloc>().add(
            LoggedIn(token, userId, email),
          );
    }

    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            context.go('/home');
          },
          child: const Text("Continue"),
        ),
      ),
    );
  }
}