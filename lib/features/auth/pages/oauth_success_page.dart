import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';

class OAuthSuccessPage extends StatefulWidget {
  const OAuthSuccessPage({super.key});

  @override
  State<OAuthSuccessPage> createState() => _OAuthSuccessPageState();
}

class _OAuthSuccessPageState extends State<OAuthSuccessPage> {
  @override
  void initState() {
    super.initState();

    final uri = Uri.base;

    final token = uri.queryParameters['token'];
    final userId = int.parse(uri.queryParameters['userId'] ?? "0");
    final email = uri.queryParameters['email'] ?? "";

    print("OAuth hit: $token");

    if (token != null) {
      context.read<AuthBloc>().add(
            LoggedIn(token, userId, email),
          );
    }
    Future.delayed(const Duration(milliseconds: 300), () {
      print("Navigating to home");
      context.go('/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}