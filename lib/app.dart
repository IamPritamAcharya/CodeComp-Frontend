import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/router/app_router.dart';
import 'core/storage/token_storage.dart';
import 'core/network/dio_client.dart';
import 'core/network/socket_service.dart';
import 'core/theme/app_theme.dart';

import 'features/auth/bloc/auth_bloc.dart';

import 'features/rooms/service/room_service.dart';
import 'features/rooms/bloc/room_bloc.dart';

import 'features/contest/bloc/contest_bloc.dart';

import 'features/contest/service/submission_service.dart';
import 'features/contest/bloc/submission_bloc.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: context.read<TokenStorage>()),

        RepositoryProvider(
          create: (context) => DioClient(context.read<TokenStorage>()),
        ),

        RepositoryProvider(
          create: (context) => RoomService(context.read<DioClient>()),
        ),

        RepositoryProvider(create: (_) => SocketService()),

        RepositoryProvider(
          create: (context) => SubmissionService(context.read<DioClient>()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => RoomBloc(context.read<RoomService>()),
          ),

          BlocProvider(
            create: (context) => ContestBloc(
              context.read<SocketService>(),
              context.read<RoomService>(),
            ),
          ),

          BlocProvider(
            create: (context) =>
                SubmissionBloc(context.read<SubmissionService>()),
          ),
        ],
        child: Builder(
          builder: (context) {
            final authBloc = context.read<AuthBloc>();

            return MaterialApp.router(
              title: 'CodeComp',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.dark,
              routerConfig: AppRouter.createRouter(authBloc),
            );
          },
        ),
      ),
    );
  }
}
