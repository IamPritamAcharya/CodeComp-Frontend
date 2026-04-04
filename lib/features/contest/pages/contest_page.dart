import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/contest_bloc.dart';
import '../bloc/contest_event.dart';
import '../bloc/contest_state.dart';

import '../bloc/submission_bloc.dart';
import '../bloc/submission_event.dart';
import '../bloc/submission_state.dart';

import '../widgets/code_editor.dart';
import '../widgets/contest_timer.dart';

class ContestPage extends StatefulWidget {
  final int roomId;

  const ContestPage({super.key, required this.roomId});

  @override
  State<ContestPage> createState() => _ContestPageState();
}

class _ContestPageState extends State<ContestPage> {
  final TextEditingController codeController = TextEditingController();

  int? selectedProblemId;

  @override
  void initState() {
    super.initState();

    context.read<ContestBloc>().add(LoadContestEvent(widget.roomId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Room ${widget.roomId}"),
        actions: const [
          Padding(
            padding: EdgeInsets.all(12),
            child: ContestTimer(durationMs: 10 * 60 * 1000),
          ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 2,
            child: BlocBuilder<ContestBloc, ContestState>(
              builder: (context, state) {
                if (state is ContestLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is ContestLoaded) {
                  final contestState = state.state;
                  final problems = state.problems;

                  if (selectedProblemId == null && problems.isNotEmpty) {
                    selectedProblemId = problems.first["id"];
                  }

                  return Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          children: [
                            const Text("Problems"),

                            ...problems.map((p) {
                              final id = p["id"];

                              return ListTile(
                                title: Text(p["title"]),
                                subtitle: Text(p["difficulty"]),
                                selected: selectedProblemId == id,
                                onTap: () {
                                  setState(() {
                                    selectedProblemId = id;
                                  });
                                },
                              );
                            }),

                            const Divider(),

                            const Text("Leaderboard"),

                            ...contestState.leaderboard.map(
                              (e) => ListTile(
                                title: Text("User ${e.userId}"),
                                trailing: Text("#${e.rank}"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                if (state is ContestError) {
                  return Center(child: Text(state.message));
                }

                return const Center(child: Text("Loading contest..."));
              },
            ),
          ),

          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: CodeEditor(controller: codeController),
                  ),
                ),

                BlocConsumer<SubmissionBloc, SubmissionState>(
                  listener: (context, state) {
                    if (state is SubmissionPending) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Submission Pending...")),
                      );
                    }
                  },
                  builder: (context, state) {
                    return ElevatedButton(
                      onPressed:
                          (state is SubmissionLoading ||
                              selectedProblemId == null)
                          ? null
                          : () {
                              context.read<SubmissionBloc>().add(
                                SubmitCodeEvent(
                                  roomId: widget.roomId,
                                  problemId: selectedProblemId!,
                                  code: codeController.text,
                                  languageId: 54,
                                ),
                              );
                            },
                      child: state is SubmissionLoading
                          ? const CircularProgressIndicator()
                          : const Text("Submit"),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
