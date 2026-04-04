import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';

const Map<String, int> kLanguages = {
  'Java': 62,
  'C++': 54,
  'Python': 71,
  'C': 50,
  'JavaScript': 63,
};

class CodeEditor extends StatefulWidget {
  final TextEditingController controller;
  final int selectedLanguageId;
  final ValueChanged<int> onLanguageChanged;

  const CodeEditor({
    super.key,
    required this.controller,
    required this.selectedLanguageId,
    required this.onLanguageChanged,
  });

  @override
  State<CodeEditor> createState() => _CodeEditorState();
}

class _CodeEditorState extends State<CodeEditor> {
  String _selectedLang = 'Java';

  @override
  void initState() {
    super.initState();
    _selectedLang = kLanguages.entries
        .firstWhere(
          (e) => e.value == widget.selectedLanguageId,
          orElse: () => const MapEntry('Java', 62),
        )
        .key;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.tab) {
      final ctrl = widget.controller;
      final text = ctrl.text;
      final sel = ctrl.selection;
      if (!sel.isValid) return KeyEventResult.ignored;

      const spaces = '  '; 
      final newText = text.replaceRange(sel.start, sel.end, spaces);
      ctrl.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: sel.start + spaces.length),
      );
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final langColor = _langColor(_selectedLang);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
       
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: const Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              // Traffic-light dots
              _TrafficDots(),
              const SizedBox(width: 14),
              Container(width: 1, height: 18, color: AppColors.border),
              const SizedBox(width: 14),
              Icon(
                Icons.insert_drive_file_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                'solution.${_ext(_selectedLang)}',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
             
              Container(
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: langColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: langColor.withValues(alpha: 0.3)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedLang,
                    isDense: true,
                    dropdownColor: AppColors.surfaceElevated,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: langColor,
                    ),
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: langColor,
                    ),
                    items: kLanguages.keys
                        .map(
                          (lang) => DropdownMenuItem<String>(
                            value: lang,
                            child: Text(lang),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedLang = val);
                        widget.onLanguageChanged(kLanguages[val]!);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: Focus(
            onKeyEvent: _handleKeyEvent,
            child: Container(
              color: const Color(0xFF0D1117),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LineNumberGutter(controller: widget.controller),

                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      style: AppTheme.codeStyle,
                      cursorColor: AppColors.primaryLight,
                      cursorWidth: 2,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: _getBoilerplate(_selectedLang),
                        hintStyle: AppTheme.codeStyle.copyWith(
                          color: AppColors.textMuted.withValues(alpha: 0.5),
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(
                          4,
                          14,
                          16,
                          14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _langColor(String lang) {
    switch (lang) {
      case 'Java':
        return const Color(0xFFFF6B35);
      case 'C++':
        return const Color(0xFF00599C);
      case 'Python':
        return const Color(0xFF3572A5);
      case 'C':
        return const Color(0xFF555555);
      case 'JavaScript':
        return const Color(0xFFF7DF1E);
      default:
        return AppColors.primary;
    }
  }

  String _ext(String lang) {
    switch (lang) {
      case 'Java':
        return 'java';
      case 'C++':
        return 'cpp';
      case 'Python':
        return 'py';
      case 'C':
        return 'c';
      case 'JavaScript':
        return 'js';
      default:
        return 'txt';
    }
  }

  String _getBoilerplate(String lang) {
    switch (lang) {
      case 'Java':
        return 'public class Main {\n    public static void main(String[] args) {\n        // your code here\n    }\n}';
      case 'C++':
        return '#include <bits/stdc++.h>\nusing namespace std;\n\nint main() {\n    // your code here\n    return 0;\n}';
      case 'Python':
        return '# your code here\n';
      case 'C':
        return '#include <stdio.h>\n\nint main() {\n    // your code here\n    return 0;\n}';
      case 'JavaScript':
        return '// your code here\n';
      default:
        return '';
    }
  }
}

// ── Traffic-light decorative dots ───────────────────────────────────────────
class _TrafficDots extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: const [
        _Dot(color: Color(0xFFFF5F57)),
        SizedBox(width: 6),
        _Dot(color: Color(0xFFFFBD2E)),
        SizedBox(width: 6),
        _Dot(color: Color(0xFF28CB42)),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot({required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

// ── Line number gutter ───────────────────────────────────────────────────────
class _LineNumberGutter extends StatefulWidget {
  final TextEditingController controller;
  const _LineNumberGutter({required this.controller});

  @override
  State<_LineNumberGutter> createState() => _LineNumberGutterState();
}

class _LineNumberGutterState extends State<_LineNumberGutter> {
  int _lineCount = 1;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_update);
  }

  void _update() {
    final lines = '\n'.allMatches(widget.controller.text).length + 1;
    if (lines != _lineCount) setState(() => _lineCount = lines);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_update);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const lineH = 20.8;
    return Container(
      width: 44,
      color: const Color(0xFF0A0E15),
      padding: const EdgeInsets.only(top: 14, right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(
          _lineCount,
          (i) => SizedBox(
            height: lineH,
            child: Text(
              '${i + 1}',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                color: AppColors.textMuted.withValues(alpha: 0.6),
                height: 1.0,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ),
      ),
    );
  }
}
