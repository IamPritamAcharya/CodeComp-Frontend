abstract class RoomEvent {}

class CreateRoomEvent extends RoomEvent {
  final String? password;

  CreateRoomEvent(this.password);
}

class JoinRoomEvent extends RoomEvent {
  final int roomId;
  final String password;

  JoinRoomEvent(this.roomId, this.password);
}