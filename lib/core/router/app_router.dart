import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/auth/bloc/auth_state.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/oauth_success_page.dart';
import '../../features/rooms/pages/create_room_page.dart';
import '../../features/rooms/pages/home_page.dart';
import '../../features/rooms/pages/join_room_page.dart';
import '../../features/contest/pages/contest_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final authState = context.read<AuthBloc>().state;

      final isAuth = authState is AuthAuthenticated;
      final isGoingToLogin = state.uri.path == '/';

      if (!isAuth && !isGoingToLogin) {
        return '/';
      }

      if (isAuth && isGoingToLogin) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/oauth-success',
        builder: (context, state) => const OAuthSuccessPage(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomePage()),
      GoRoute(
        path: '/create-room',
        builder: (context, state) => CreateRoomPage(),
      ),
      GoRoute(path: '/join-room', builder: (context, state) => JoinRoomPage()),
      GoRoute(
        path: '/contest/:roomId',
        builder: (context, state) {
          final roomId = int.parse(state.pathParameters['roomId']!);
          return ContestPage(roomId: roomId);
        },
      ),
    ],
  );
}
