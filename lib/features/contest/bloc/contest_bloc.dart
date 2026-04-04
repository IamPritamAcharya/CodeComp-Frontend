import 'dart:async';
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

  Timer? _pollTimer;

  ContestBloc(this.socket, this.roomService) : super(ContestInitial()) {
    on<LoadContestEvent>(_loadContest);
    on<RoomStateUpdatedEvent>(_updateState);
  }

  void _updateState(RoomStateUpdatedEvent event, Emitter<ContestState> emit) {
    try {
      final raw = event.json as Map<String, dynamic>;
      final wsState = RoomStateModel.fromJson(raw);

      int? currentUserId;
      List<dynamic> problems = [];

      if (state is ContestLoaded) {
        final current = state as ContestLoaded;
        currentUserId = current.state.currentUserId;
        problems = current.problems;
      }

      RoomStateModel corrected;

      if (currentUserId != null) {
        final allProblems = [
          ...wsState.myProblems,
          ...wsState.opponentProblems,
        ];

        final seen = <int>{};
        final deduplicated = allProblems.where((p) => seen.add(p.id)).toList();

        final mine = deduplicated
            .where((p) => p.userId == currentUserId)
            .toList();
        final theirs = deduplicated
            .where((p) => p.userId != currentUserId)
            .toList();

        corrected = RoomStateModel(
          roomId: wsState.roomId,
          status: wsState.status,
          startTime: wsState.startTime,
          duration: wsState.duration,
          currentUserId: currentUserId,
          opponentUserId: wsState.opponentUserId,
          leaderboard: wsState.leaderboard,
          myProblems: mine,
          opponentProblems: theirs,
        );
      } else {
        corrected = wsState;
      }

      emit(ContestLoaded(corrected, problems));
    } catch (_) {}
  }

  Future<void> _loadContest(
    LoadContestEvent event,
    Emitter<ContestState> emit,
  ) async {
    emit(ContestLoading());

    try {
      final results = await Future.wait([
        roomService.getRoomState(event.roomId),
        roomService.getRoomProblems(event.roomId),
      ]);

      final stateModel = RoomStateModel.fromJson(
        results[0] as Map<String, dynamic>,
      );
      final problems = results[1] as List<dynamic>;

      emit(ContestLoaded(stateModel, problems));

      socket.connect(
        onConnected: () {
          socket.subscribeToRoom(event.roomId, (frame) {
            if (frame.body != null && frame.body!.isNotEmpty) {
              try {
                final data = jsonDecode(frame.body!);
                add(RoomStateUpdatedEvent(data));
              } catch (_) {}
            }
          });
        },
      );

      _pollTimer?.cancel();
      _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
        if (isClosed) return;
        try {
          final data = await roomService.getRoomState(event.roomId);
          if (!isClosed) add(RoomStateUpdatedEvent(data));
        } catch (_) {}
      });
    } catch (e) {
      emit(ContestError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    socket.disconnect();
    return super.close();
  }
}
