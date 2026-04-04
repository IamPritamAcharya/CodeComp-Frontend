abstract class RoomState {}

class RoomInitial extends RoomState {}

class RoomLoading extends RoomState {}

class RoomSuccess extends RoomState {
  final dynamic data;
  RoomSuccess(this.data);
}

class RoomError extends RoomState {
  final String message;
  RoomError(this.message);
}

class RoomStarted extends RoomState {
  final int roomId;
  RoomStarted(this.roomId);
}

class RoomEnded extends RoomState {
  final int? winnerUserId;
  final String result; // WIN | DRAW
  RoomEnded({this.winnerUserId, required this.result});
}