import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/room_bloc.dart';
import '../bloc/room_event.dart';
import '../bloc/room_state.dart';

class CreateRoomPage extends StatelessWidget {
  CreateRoomPage({super.key});

  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Room")),
      body: BlocConsumer<RoomBloc, RoomState>(
        listener: (context, state) {
          if (state is RoomSuccess) {
            final data = state.data;

            context.go(
              '/waiting-room',
              extra: {
                'roomId': data['id'],
                'password': data['password'],
                'isHost': true,
              },
            );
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
                  controller: passwordController,
                  decoration: const InputDecoration(
                    hintText: "Optional Password",
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: state is RoomLoading
                      ? null
                      : () {
                          context.read<RoomBloc>().add(
                            CreateRoomEvent(
                              passwordController.text.isEmpty
                                  ? null
                                  : passwordController.text,
                            ),
                          );
                        },
                  child: state is RoomLoading
                      ? const CircularProgressIndicator()
                      : const Text("Create Room"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
