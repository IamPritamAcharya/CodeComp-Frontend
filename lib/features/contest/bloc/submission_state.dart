abstract class SubmissionState {}

class SubmissionInitial extends SubmissionState {}

class SubmissionLoading extends SubmissionState {}

class SubmissionPending extends SubmissionState {}

class SubmissionError extends SubmissionState {
  final String message;

  SubmissionError(this.message);
}