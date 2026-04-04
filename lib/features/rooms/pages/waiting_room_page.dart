import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/room_bloc.dart';
import '../bloc/room_event.dart';
import '../bloc/room_state.dart';

class WaitingRoomPage extends StatelessWidget {
  final int roomId;
  final String password;
  final bool isHost;

  const WaitingRoomPage({
    super.key,
    required this.roomId,
    required this.password,
    required this.isHost,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<RoomBloc, RoomState>(
      listener: (context, state) {
        if (state is RoomStarted) {
          context.go('/contest/${state.roomId}');
        }

        if (state is RoomError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Waiting Room")),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                children: [
                  Expanded(child: Text("Room ID: $roomId")),
                  IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: roomId.toString()),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(child: Text("Password: $password")),
                  IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: password),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 24),

              const Text(
                "Players",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              const Text("Waiting for opponent..."),

              const Spacer(),

              if (isHost)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<RoomBloc>().add(
                            StartRoomEvent(roomId),
                          );
                    },
                    child: const Text("Start Contest"),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}