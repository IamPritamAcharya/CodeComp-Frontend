import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/room_bloc.dart';
import '../bloc/room_event.dart';
import '../bloc/room_state.dart';

class JoinRoomPage extends StatelessWidget {
  JoinRoomPage({super.key});

  final TextEditingController roomIdController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Join Room")),
      body: BlocConsumer<RoomBloc, RoomState>(
        listener: (context, state) {
          if (state is RoomSuccess) {
            final roomId = int.tryParse(roomIdController.text.trim());

            if (roomId != null) {
              context.go('/contest/$roomId');
            }
          } else if (state is RoomError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: roomIdController,
                  decoration: const InputDecoration(hintText: "Room ID"),
                ),
                TextField(
                  controller: passwordController,
                  decoration: const InputDecoration(hintText: "Password"),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: state is RoomLoading
                      ? null
                      : () {
                          final text = roomIdController.text.trim();

                          if (text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Enter Room ID")),
                            );
                            return;
                          }

                          final roomId = int.tryParse(text);

                          if (roomId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Invalid Room ID")),
                            );
                            return;
                          }

                          context.read<RoomBloc>().add(
                            JoinRoomEvent(
                              roomId,
                              passwordController.text.trim(),
                            ),
                          );
                        },
                  child: state is RoomLoading
                      ? const CircularProgressIndicator()
                      : const Text("Join Room"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
