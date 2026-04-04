import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => context.go('/create-room'),
              child: const Text("Create Room"),
            ),
            ElevatedButton(
              onPressed: () => context.go('/join-room'),
              child: const Text("Join Room"),
            ),
          ],
        ),
      ),
    );
  }
}
