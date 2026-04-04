abstract class ContestEvent {}

class ConnectToRoomEvent extends ContestEvent {
  final int roomId;

  ConnectToRoomEvent(this.roomId);
}

class RoomStateUpdatedEvent extends ContestEvent {
  final dynamic json;

  RoomStateUpdatedEvent(this.json);
}