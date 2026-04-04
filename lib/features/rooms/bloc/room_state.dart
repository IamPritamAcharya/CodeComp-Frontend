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