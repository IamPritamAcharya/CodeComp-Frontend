import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/contest_bloc.dart';
import '../bloc/contest_event.dart';
import '../bloc/contest_state.dart';

import '../bloc/submission_bloc.dart';
import '../bloc/submission_event.dart';
import '../bloc/submission_state.dart';

import '../widgets/code_editor.dart';

class ContestPage extends StatelessWidget {
  final int roomId;

  ContestPage({super.key, required this.roomId});

  final TextEditingController codeController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    context.read<ContestBloc>().add(ConnectToRoomEvent(roomId));

    return Scaffold(
      appBar: AppBar(title: Text("Room $roomId")),
      body: Column(
        children: [
          /// Leaderboard
          Expanded(
            child: BlocBuilder<ContestBloc, ContestState>(
              builder: (context, state) {
                if (state is ContestLoading) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                if (state is ContestLoaded) {
                  final leaderboard = state.state.leaderboard;

                  return ListView.builder(
                    itemCount: leaderboard.length,
                    itemBuilder: (context, index) {
                      final entry = leaderboard[index];

                      return ListTile(
                        title: Text("User ${entry.userId}"),
                        subtitle:
                            Text("Solved: ${entry.solved}"),
                        trailing: Text("#${entry.rank}"),
                      );
                    },
                  );
                }

                return const Center(
                    child: Text("Waiting for data..."));
              },
            ),
          ),

          /// Code Editor
          Padding(
            padding: const EdgeInsets.all(12),
            child: CodeEditor(controller: codeController),
          ),

          /// Submit Button
          BlocConsumer<SubmissionBloc, SubmissionState>(
            listener: (context, state) {
              if (state is SubmissionPending) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text("Submission Pending...")),
                );
              } else if (state is SubmissionError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
            builder: (context, state) {
              return ElevatedButton(
                onPressed: state is SubmissionLoading
                    ? null
                    : () {
                        context.read<SubmissionBloc>().add(
                              SubmitCodeEvent(
                                roomId: roomId,
                                problemId: 1, // TEMP FIX
                                code: codeController.text,
                                languageId: 54, // C++ (Judge0)
                              ),
                            );
                      },
                child: state is SubmissionLoading
                    ? const CircularProgressIndicator()
                    : const Text("Submit Code"),
              );
            },
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }
}