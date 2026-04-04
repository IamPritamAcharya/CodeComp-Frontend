import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/auth/bloc/auth_state.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/oauth_success_page.dart';
import '../../features/rooms/pages/create_room_page.dart';
import '../../features/rooms/pages/home_page.dart';
import '../../features/rooms/pages/join_room_page.dart';
import '../../features/contest/pages/contest_page.dart';
import '../../features/contest/pages/result_page.dart';
import '../../features/rooms/pages/waiting_room_page.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  static GoRouter createRouter(AuthBloc authBloc) {
    return GoRouter(
      refreshListenable: GoRouterRefreshStream(authBloc.stream),

      redirect: (context, state) {
        final isAuth = authBloc.state is AuthAuthenticated;
        final path = state.uri.path;

        if (path == '/oauth-success') return null;

        if (!isAuth && path != '/') {
          return '/';
        }

        if (isAuth && path == '/') {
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
          builder: (context, state) => const CreateRoomPage(),
        ),

        GoRoute(
          path: '/join-room',
          builder: (context, state) => const JoinRoomPage(),
        ),

        GoRoute(
          path: '/contest/:roomId',
          builder: (context, state) {
            final roomId = int.parse(state.pathParameters['roomId']!);
            final extra = state.extra as Map<String, dynamic>?;
            final isHost = extra?['isHost'] as bool? ?? false;
            return ContestPage(roomId: roomId, isHost: isHost);
          },
        ),

        GoRoute(
          path: '/waiting-room',
          builder: (context, state) {
            final extra = state.extra;

            if (extra == null || extra is! Map<String, dynamic>) {
              return const Scaffold(
                body: Center(child: Text('Invalid room data')),
              );
            }

            return WaitingRoomPage(
              roomId: extra['roomId'] as int,
              password: extra['password'] as String,
              isHost: extra['isHost'] as bool,
            );
          },
        ),

        GoRoute(
          path: '/result',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>;
            return ResultPage(
              roomId: extra['roomId'] as int,
              winnerUserId: extra['winnerUserId'] as int?,
              result: extra['result'] as String,
              currentUserId: extra['currentUserId'] as int,
            );
          },
        ),
      ],
    );
  }
}
