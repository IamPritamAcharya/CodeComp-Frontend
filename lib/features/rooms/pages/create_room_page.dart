import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/room_bloc.dart';
import '../bloc/room_event.dart';
import '../bloc/room_state.dart';

class CreateRoomPage extends StatelessWidget {
  CreateRoomPage({super.key});

  final TextEditingController passwordController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Room")),
      body: BlocConsumer<RoomBloc, RoomState>(
        listener: (context, state) {
          if (state is RoomSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Room Created")),
            );
          } else if (state is RoomError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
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