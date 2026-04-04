import '../models/room_state_model.dart';

abstract class ContestState {}

class ContestInitial extends ContestState {}

class ContestLoading extends ContestState {}

class ContestLoaded extends ContestState {
  final RoomStateModel state;
  final List<dynamic> problems;

  ContestLoaded(this.state, this.problems);
}

class ContestError extends ContestState {
  final String message;

  ContestError(this.message);
}

