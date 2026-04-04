import 'package:flutter/material.dart';
import '../models/room_state_model.dart';

class ProblemList extends StatelessWidget {
  final List<ParticipantProblem> problems;

  const ProblemList({super.key, required this.problems});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: problems.map((p) {
        return ListTile(
          title: Text("Problem ${p.problemId}"),
          subtitle: Text("Attempts: ${p.attempts}"),
          trailing: Icon(
            p.solved ? Icons.check_circle : Icons.cancel,
            color: p.solved ? Colors.green : Colors.red,
          ),
        );
      }).toList(),
    );
  }
}