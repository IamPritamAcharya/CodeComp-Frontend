import 'package:flutter/material.dart';

class CodeEditor extends StatelessWidget {
  final TextEditingController controller;

  const CodeEditor({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: 20,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        hintText: "Write your code here...",
      ),
      style: const TextStyle(
        fontFamily: 'monospace',
      ),
    );
  }
}