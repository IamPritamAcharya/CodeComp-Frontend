import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/socket_service.dart';
import '../../rooms/service/room_service.dart';
import '../models/room_state_model.dart';
import 'contest_event.dart';
import 'contest_state.dart';

class ContestBloc extends Bloc<ContestEvent, ContestState> {
  final SocketService socket;
  final RoomService roomService;

  ContestBloc(this.socket, this.roomService) : super(ContestInitial()) {
    on<LoadContestEvent>(_loadContest);
    on<RoomStateUpdatedEvent>(_updateState);
  }

  void _updateState(RoomStateUpdatedEvent event, Emitter<ContestState> emit) {
    try {
      if (state is ContestLoaded) {
        final current = state as ContestLoaded;

        final updatedState = RoomStateModel.fromJson(event.json);

        emit(ContestLoaded(updatedState, current.problems));
      }
    } catch (e) {
      emit(ContestError(e.toString()));
    }
  }

  Future<void> _loadContest(
    LoadContestEvent event,
    Emitter<ContestState> emit,
  ) async {
    emit(ContestLoading());

    try {
      final stateJson = await roomService.getRoomState(event.roomId);

      final problems = await roomService.getRoomProblems(event.roomId);

      final stateModel = RoomStateModel.fromJson(stateJson);

      emit(ContestLoaded(stateModel, problems));

      socket.connect(
        onConnected: () {
          socket.subscribeToRoom(event.roomId, (frame) {
            final data = jsonDecode(frame.body!);
            add(RoomStateUpdatedEvent(data));
          });
        },
      );
    } catch (e) {
      emit(ContestError(e.toString()));
    }
  }
}
