import 'package:flutter_bloc/flutter_bloc.dart';

import '../service/room_service.dart';
import 'room_event.dart';
import 'room_state.dart';

class RoomBloc extends Bloc<RoomEvent, RoomState> {
  final RoomService service;

  RoomBloc(this.service) : super(RoomInitial()) {
    on<CreateRoomEvent>(_createRoom);
    on<JoinRoomEvent>(_joinRoom);
    on<StartRoomEvent>(_startRoom);
    on<EndRoomEvent>(_endRoom);
  }

  Future<void> _createRoom(
      CreateRoomEvent event, Emitter<RoomState> emit) async {
    emit(RoomLoading());
    try {
      final data = await service.createRoom(event.password);
      emit(RoomSuccess(data));
    } catch (e) {
      emit(RoomError(_extractError(e)));
    }
  }

  Future<void> _joinRoom(
      JoinRoomEvent event, Emitter<RoomState> emit) async {
    emit(RoomLoading());
    try {
      final message = await service.joinRoom(event.roomId, event.password);
      if (message == 'Joined successfully') {
        emit(RoomSuccess(message));
      } else {
        emit(RoomError(message));
      }
    } catch (e) {
      emit(RoomError(_extractError(e)));
    }
  }

  Future<void> _startRoom(
      StartRoomEvent event, Emitter<RoomState> emit) async {
    emit(RoomLoading());
    try {
      await service.startContest(event.roomId);
      emit(RoomStarted(event.roomId));
    } catch (e) {
      emit(RoomError(_extractError(e)));
    }
  }

  Future<void> _endRoom(
      EndRoomEvent event, Emitter<RoomState> emit) async {
    emit(RoomLoading());
    try {
      final data = await service.endContest(event.roomId);
      emit(RoomEnded(
        winnerUserId: data['winnerUserId'] != null
            ? (data['winnerUserId'] as num).toInt()
            : null,
        result: data['result'] as String? ?? 'DRAW',
      ));
    } catch (e) {
      emit(RoomError(_extractError(e)));
    }
  }

  String _extractError(Object e) {
    return e.toString().replaceAll('Exception: ', '');
  }
}