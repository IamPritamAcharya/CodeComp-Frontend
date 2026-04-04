import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../features/auth/bloc/auth_bloc.dart';
import '../../../features/auth/bloc/auth_state.dart';
import '../bloc/contest_bloc.dart';
import '../bloc/contest_event.dart';
import '../bloc/contest_state.dart';
import '../bloc/submission_bloc.dart';
import '../bloc/submission_event.dart';
import '../bloc/submission_state.dart';
import '../widgets/code_editor.dart';
import '../widgets/contest_timer.dart';
import '../widgets/leaderboard_widget.dart';
import '../widgets/problem_panel.dart';
import '../../rooms/bloc/room_bloc.dart';
import '../../rooms/bloc/room_event.dart';
import '../../rooms/bloc/room_state.dart';

class ContestPage extends StatefulWidget {
  final int roomId;

  final bool isHost;

  const ContestPage({super.key, required this.roomId, this.isHost = false});

  @override
  State<ContestPage> createState() => _ContestPageState();
}

class _ContestPageState extends State<ContestPage> {
  final _codeController = TextEditingController();
  int? _selectedProblemId;
  int _selectedLanguageId = 62;

  bool _navigatedToResult = false;

  bool _submissionWasPending = false;

  int get _currentUserId {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) return authState.user.userId;
    return 0;
  }

  @override
  void initState() {
    super.initState();
    context.read<ContestBloc>().add(LoadContestEvent(widget.roomId));
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_selectedProblemId == null) return;
    if (_codeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write some code before submitting.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    context.read<SubmissionBloc>().add(
      SubmitCodeEvent(
        roomId: widget.roomId,
        problemId: _selectedProblemId!,
        code: _codeController.text,
        languageId: _selectedLanguageId,
      ),
    );
  }

  void _navigateToResult({int? winnerUserId, required String result}) {
    if (_navigatedToResult) return;
    _navigatedToResult = true;
    context.go(
      '/result',
      extra: {
        'roomId': widget.roomId,
        'winnerUserId': winnerUserId,
        'result': result,
        'currentUserId': _currentUserId,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: MultiBlocListener(
        listeners: [
          BlocListener<RoomBloc, RoomState>(
            listener: (context, state) {
              if (state is RoomEnded) {
                _navigateToResult(
                  winnerUserId: state.winnerUserId,
                  result: state.result,
                );
              }
              if (state is RoomError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
          ),

          BlocListener<ContestBloc, ContestState>(
            listener: (context, state) {
              if (state is ContestLoaded) {
                final roomState = state.state;

                if (_selectedProblemId == null &&
                    roomState.myProblems.isNotEmpty) {
                  setState(() {
                    _selectedProblemId = roomState.myProblems.first.problemId;
                  });
                }

                if (_submissionWasPending) {
                  _submissionWasPending = false;
                  context.read<SubmissionBloc>().add(ResetSubmissionEvent());
                }

                if (roomState.status == 'FINISHED' && !_navigatedToResult) {
                  final leaderboard = roomState.leaderboard;
                  final userId = _currentUserId;
                  int? winnerUserId;
                  String result = 'DRAW';

                  if (leaderboard.isNotEmpty) {
                    final topEntry = leaderboard.first;
                    if (leaderboard.length == 1 ||
                        leaderboard[0].solved != leaderboard[1].solved ||
                        leaderboard[0].penalty != leaderboard[1].penalty) {
                      winnerUserId = topEntry.userId;
                      result = topEntry.userId == userId ? 'WIN' : 'LOSS';
                    }
                  }
                  _navigateToResult(winnerUserId: winnerUserId, result: result);
                }
              }
            },
          ),

          BlocListener<SubmissionBloc, SubmissionState>(
            listener: (context, state) {
              if (state is SubmissionPending) {
                _submissionWasPending = true;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Submission queued — judging...',
                          style: GoogleFonts.inter(fontSize: 13),
                        ),
                      ],
                    ),
                    backgroundColor: AppColors.pending,
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
              if (state is SubmissionError) {
                _submissionWasPending = false;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
          ),
        ],
        child: Scaffold(
          appBar: _buildAppBar(),
          body: BlocBuilder<ContestBloc, ContestState>(
            builder: (context, state) {
              if (state is ContestLoading) return _buildLoading();
              if (state is ContestError) return _buildError(state.message);
              if (state is ContestLoaded) return _buildContent(state);
              return _buildLoading();
            },
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.glass,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      title: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.neon,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: AppColors.neon.withValues(alpha: 0.35),
                  blurRadius: 10,
                ),
              ],
            ),
            child: const Center(
              child: Icon(Icons.bolt_rounded, color: Colors.black, size: 16),
            ),
          ),
          const SizedBox(width: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Room ',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextSpan(
                  text: '#${widget.roomId}',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.neon,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.border),
      ),
      actions: [
        BlocBuilder<ContestBloc, ContestState>(
          buildWhen: (prev, next) {
            if (next is ContestLoaded) {
              final prevLoaded = prev is ContestLoaded ? prev : null;
              return prevLoaded?.state.startTime != next.state.startTime ||
                  prevLoaded?.state.duration != next.state.duration;
            }
            return false;
          },
          builder: (context, state) {
            int? st;
            int? dur;
            if (state is ContestLoaded) {
              st = state.state.startTime;
              dur = state.state.duration;
            }
            return ContestTimer(startTime: st, duration: dur);
          },
        ),
        const SizedBox(width: 8),
        if (widget.isHost)
          BlocBuilder<RoomBloc, RoomState>(
            builder: (context, state) {
              return TextButton.icon(
                onPressed: state is RoomLoading
                    ? null
                    : () => _showEndConfirm(context),
                icon: const Icon(Icons.stop_circle_outlined, size: 16),
                label: const Text('End'),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
              );
            },
          ),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Loading contest...',
            style: GoogleFonts.inter(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 48),
          const SizedBox(height: 16),
          Text(
            message,
            style: GoogleFonts.inter(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => context.read<ContestBloc>().add(
              LoadContestEvent(widget.roomId),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ContestLoaded state) {
    final roomState = state.state;
    final problems = state.problems;
    final userId = _currentUserId;

    return Row(
      children: [
        Container(
          width: 600,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(right: BorderSide(color: AppColors.border)),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ProblemPanel(
                        myProblems: roomState.myProblems,
                        opponentProblems: roomState.opponentProblems,
                        selectedProblemId: _selectedProblemId,
                        problemDetails: problems,
                        onSelect: (id) =>
                            setState(() => _selectedProblemId = id),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 4),
                      LeaderboardWidget(
                        entries: roomState.leaderboard,
                        currentUserId: userId,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        Expanded(
          child: Column(
            children: [
              Expanded(
                child: CodeEditor(
                  controller: _codeController,
                  selectedLanguageId: _selectedLanguageId,
                  onLanguageChanged: (id) =>
                      setState(() => _selectedLanguageId = id),
                ),
              ),
              _SubmitBar(
                onSubmit: _submit,
                selectedProblemId: _selectedProblemId,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showEndConfirm(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(
          'End Contest?',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to end the contest early? Results will be calculated immediately.',
          style: GoogleFonts.inter(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(dialogCtx);
              context.read<RoomBloc>().add(EndRoomEvent(widget.roomId));
            },
            child: const Text('End Contest'),
          ),
        ],
      ),
    );
  }
}

class _SubmitBar extends StatelessWidget {
  final VoidCallback onSubmit;
  final int? selectedProblemId;

  const _SubmitBar({required this.onSubmit, required this.selectedProblemId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubmissionBloc, SubmissionState>(
      builder: (context, state) {
        final isLoading = state is SubmissionLoading;
        final isPending = state is SubmissionPending;

        return Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (isPending)
                Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pending.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.pending.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 13,
                        height: 13,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.pending,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Judging...',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.pending,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                height: 44,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        (isLoading || isPending || selectedProblemId == null)
                        ? const Color(0xFF1A1A1A)
                        : AppColors.neon,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: const Color(0xFF1A1A1A),
                    disabledForegroundColor: const Color(0xFF444444),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  onPressed:
                      (isLoading || isPending || selectedProblemId == null)
                      ? null
                      : onSubmit,
                  icon: isLoading
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Icon(
                          Icons.send_rounded,
                          size: 15,
                          color: Colors.black,
                        ),
                  label: Text(
                    isLoading ? 'Submitting...' : 'Submit Solution',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
