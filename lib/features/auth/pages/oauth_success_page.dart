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
    _handleOAuthCallback();
  }

  void _handleOAuthCallback() {
    final uri = Uri.base;
    final token = uri.queryParameters['token'];
    final userId = int.tryParse(uri.queryParameters['userId'] ?? '') ?? 0;
    final email = uri.queryParameters['email'] ?? '';

    if (token != null && token.isNotEmpty) {
      context.read<AuthBloc>().add(LoggedIn(token, userId, email));
    }

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) context.go('/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Signing you in…'),
          ],
        ),
      ),
    );
  }
}