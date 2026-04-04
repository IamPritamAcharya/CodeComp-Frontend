abstract class SubmissionEvent {}

class ResetSubmissionEvent extends SubmissionEvent {}

class SubmitCodeEvent extends SubmissionEvent {
  final int roomId;
  final int problemId;
  final String code;
  final int languageId;

  SubmitCodeEvent({
    required this.roomId,
    required this.problemId,
    required this.code,
    required this.languageId,
  });
}