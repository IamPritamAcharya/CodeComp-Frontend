import 'package:flutter_bloc/flutter_bloc.dart';

import '../service/submission_service.dart';
import 'submission_event.dart';
import 'submission_state.dart';

class SubmissionBloc
    extends Bloc<SubmissionEvent, SubmissionState> {
  final SubmissionService service;

  SubmissionBloc(this.service) : super(SubmissionInitial()) {
    on<ResetSubmissionEvent>(_reset);
    on<SubmitCodeEvent>(_submit);
  }

  void _reset(ResetSubmissionEvent event, Emitter<SubmissionState> emit) {
    emit(SubmissionInitial());
  }

  Future<void> _submit(
      SubmitCodeEvent event,
      Emitter<SubmissionState> emit) async {
    emit(SubmissionLoading());

    try {
      final res = await service.submitCode(
        roomId: event.roomId,
        problemId: event.problemId,
        code: event.code,
        languageId: event.languageId,
      );

      if (res["status"] == "PENDING") {
        emit(SubmissionPending());
      } else {
        emit(SubmissionError("Unexpected response"));
      }
    } catch (e) {
      emit(SubmissionError(e.toString()));
    }
  }
}