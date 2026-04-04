import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/socket_service.dart';
import '../models/room_state_model.dart';
import 'contest_event.dart';
import 'contest_state.dart';

class ContestBloc extends Bloc<ContestEvent, ContestState> {
  final SocketService socket;

  ContestBloc(this.socket) : super(ContestInitial()) {
    on<ConnectToRoomEvent>(_connect);
    on<RoomStateUpdatedEvent>(_updateState);
  }

  void _connect(
      ConnectToRoomEvent event, Emitter<ContestState> emit) {
    emit(ContestLoading());

    socket.connect(
      onMessage: (_) {},
    );

    socket.subscribeToRoom(event.roomId, (frame) {
      final data = jsonDecode(frame.body!);
      add(RoomStateUpdatedEvent(data));
    });
  }

  void _updateState(
      RoomStateUpdatedEvent event, Emitter<ContestState> emit) {
    try {
      final stateModel = RoomStateModel.fromJson(event.json);
      emit(ContestLoaded(stateModel));
    } catch (e) {
      emit(ContestError(e.toString()));
    }
  }
}