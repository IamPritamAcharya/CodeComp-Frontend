import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../models/room_state_model.dart';

class ProblemPanel extends StatelessWidget {
  final List<ParticipantProblem> myProblems;
  final List<ParticipantProblem> opponentProblems;
  final int? selectedProblemId;
  final List<dynamic> problemDetails;
  final ValueChanged<int> onSelect;

  const ProblemPanel({
    super.key,
    required this.myProblems,
    required this.opponentProblems,
    required this.selectedProblemId,
    required this.problemDetails,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const labels = ['A', 'B', 'C', 'D', 'E'];

    final selected = selectedProblemId != null
        ? myProblems.where((p) => p.problemId == selectedProblemId).firstOrNull
        : null;
    final detail = selectedProblemId != null
        ? problemDetails
              .where(
                (d) =>
                    (d['id'] != null &&
                        (d['id'] as num).toInt() == selectedProblemId) ||
                    (d['problemId'] != null &&
                        (d['problemId'] as num).toInt() == selectedProblemId),
              )
              .firstOrNull
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 3,
                    height: 13,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'PROBLEMS',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${myProblems.where((p) => p.solved).length}/${myProblems.length} solved',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: myProblems.asMap().entries.map((entry) {
                  final i = entry.key;
                  final p = entry.value;
                  final label = i < labels.length ? labels[i] : '$i';
                  final isSelected = selectedProblemId == p.problemId;
                  return _ProblemTab(
                    label: label,
                    solved: p.solved,
                    attempts: p.attempts,
                    isSelected: isSelected,
                    onTap: () => onSelect(p.problemId),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const Divider(height: 20, color: AppColors.border),

        if (detail != null)
          _ProblemBody(
            detail: detail,
            myStatus: selected,
            opponentProblems: opponentProblems,
            selectedId: selectedProblemId!,
          )
        else
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Select a problem above to view it.',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textMuted,
              ),
            ),
          ),
      ],
    );
  }
}

class _ProblemTab extends StatefulWidget {
  final String label;
  final bool solved;
  final int attempts;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProblemTab({
    required this.label,
    required this.solved,
    required this.attempts,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_ProblemTab> createState() => _ProblemTabState();
}

class _ProblemTabState extends State<_ProblemTab> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color border;
    final Color textColor;
    if (widget.solved) {
      bg = AppColors.success.withValues(alpha: 0.12);
      border = AppColors.success.withValues(alpha: 0.4);
      textColor = AppColors.success;
    } else if (widget.isSelected) {
      bg = AppColors.primary.withValues(alpha: 0.15);
      border = AppColors.primary.withValues(alpha: 0.5);
      textColor = AppColors.primaryLight;
    } else if (widget.attempts > 0) {
      bg = AppColors.error.withValues(alpha: 0.08);
      border = AppColors.error.withValues(alpha: 0.3);
      textColor = AppColors.error;
    } else {
      bg = _hovering ? AppColors.glass : Colors.transparent;
      border = _hovering ? AppColors.glassBorder : AppColors.border;
      textColor = AppColors.textSecondary;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 10,
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: widget.solved
                ? const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: AppColors.success,
                  )
                : Text(
                    widget.label,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ProblemBody extends StatelessWidget {
  final dynamic detail;
  final ParticipantProblem? myStatus;
  final List<ParticipantProblem> opponentProblems;
  final int selectedId;

  const _ProblemBody({
    required this.detail,
    required this.myStatus,
    required this.opponentProblems,
    required this.selectedId,
  });

  @override
  Widget build(BuildContext context) {
    final title = detail['title'] as String? ?? 'Problem';
    final difficulty = (detail['difficulty'] as String? ?? '').toLowerCase();
    final description =
        detail['description'] as String? ??
        detail['statement'] as String? ??
        detail['problemStatement'] as String? ??
        '';
    final constraints = detail['constraints'] as String? ?? '';
    final inputFormat = detail['inputFormat'] as String? ?? '';
    final outputFormat = detail['outputFormat'] as String? ?? '';

    final rawSamples =
        detail['sampleTestCases'] ??
        detail['examples'] ??
        detail['testCases'] ??
        detail['samples'];

    final List<dynamic> samples = rawSamples is List ? rawSamples : [];

    final solved = myStatus?.solved ?? false;
    final attempts = myStatus?.attempts ?? 0;
    final opStatus = opponentProblems
        .where((p) => p.problemId == selectedId)
        .firstOrNull;

    Color diffColor = AppColors.textMuted;
    String diffLabel = difficulty;
    if (difficulty == 'easy') {
      diffColor = AppColors.success;
      diffLabel = 'Easy';
    }
    if (difficulty == 'medium') {
      diffColor = AppColors.warning;
      diffLabel = 'Medium';
    }
    if (difficulty == 'hard') {
      diffColor = AppColors.error;
      diffLabel = 'Hard';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (difficulty.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: diffColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: diffColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    diffLabel,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: diffColor,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              _StatusChip(label: 'You', solved: solved, attempts: attempts),
              const SizedBox(width: 8),
              if (opStatus != null)
                _StatusChip(
                  label: 'Opponent',
                  solved: opStatus.solved,
                  attempts: opStatus.attempts,
                ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),

          if (description.isNotEmpty) ...[
            _SectionTag(label: 'Description'),
            const SizedBox(height: 8),
            _ProseText(text: description),
            const SizedBox(height: 16),
          ],

          if (inputFormat.isNotEmpty) ...[
            _SectionTag(label: 'Input Format'),
            const SizedBox(height: 6),
            _ProseText(text: inputFormat),
            const SizedBox(height: 12),
          ],
          if (outputFormat.isNotEmpty) ...[
            _SectionTag(label: 'Output Format'),
            const SizedBox(height: 6),
            _ProseText(text: outputFormat),
            const SizedBox(height: 12),
          ],

          if (constraints.isNotEmpty) ...[
            _SectionTag(label: 'Constraints'),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                constraints,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          if (samples.isNotEmpty) ...[
            _SectionTag(label: 'Examples'),
            const SizedBox(height: 8),
            ...samples.asMap().entries.map(
              (e) => _SampleCard(
                index: e.key,
                sample: e.value,
              ).animate().fadeIn(delay: Duration(milliseconds: e.key * 60)),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool solved;
  final int attempts;
  const _StatusChip({
    required this.label,
    required this.solved,
    required this.attempts,
  });

  @override
  Widget build(BuildContext context) {
    final color = solved
        ? AppColors.success
        : attempts > 0
        ? AppColors.error
        : AppColors.textMuted;
    final icon = solved
        ? Icons.check_circle_rounded
        : attempts > 0
        ? Icons.cancel_rounded
        : Icons.radio_button_unchecked_rounded;
    final text = solved
        ? 'Solved'
        : attempts > 0
        ? '$attempts WA'
        : 'Unattempted';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            '$label: $text',
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTag extends StatelessWidget {
  final String label;
  const _SectionTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 1.1,
      ),
    );
  }
}

class _ProseText extends StatelessWidget {
  final String text;
  const _ProseText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 12.5,
        color: AppColors.textSecondary,
        height: 1.65,
      ),
    );
  }
}

class _SampleCard extends StatelessWidget {
  final int index;
  final dynamic sample;
  const _SampleCard({required this.index, required this.sample});

  @override
  Widget build(BuildContext context) {
    final input =
        sample['input'] as String? ?? sample['stdin'] as String? ?? '';
    final output =
        sample['output'] as String? ??
        sample['expectedOutput'] as String? ??
        sample['stdout'] as String? ??
        '';
    final explanation =
        sample['explanation'] as String? ?? sample['note'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.glass,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Text(
              'Example ${index + 1}',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (input.isNotEmpty) ...[
                  _IOField(label: 'Input', value: input),
                  const SizedBox(height: 6),
                ],
                if (output.isNotEmpty) _IOField(label: 'Output', value: output),
                if (explanation != null && explanation.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    '💡 $explanation',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontStyle: FontStyle.italic,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IOField extends StatelessWidget {
  final String label;
  final String value;
  const _IOField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 42,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              value,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
