import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'core/storage/token_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final uri = Uri.base;

  final token = uri.queryParameters['token'];
  final userId = int.tryParse(uri.queryParameters['userId'] ?? "");
  final email = uri.queryParameters['email'];

  final tokenStorage = TokenStorage();

  final authBloc = AuthBloc(tokenStorage);

  if (token != null) {
    authBloc.add(LoggedIn(token, userId ?? 0, email ?? ""));
  } else {
    authBloc.add(AppStarted());
  }

  runApp(
    RepositoryProvider.value(
      value: tokenStorage,
      child: BlocProvider.value(value: authBloc, child: const MyApp()),
    ),
  );
}
