class ParticipantProblem {
  final int id;
  final int userId;
  final int roomId;
  final int problemId;
  final int attempts;
  final int penalty;
  final bool solved;
  final int? solvedAt;

  ParticipantProblem({
    required this.id,
    required this.userId,
    required this.roomId,
    required this.problemId,
    required this.attempts,
    required this.penalty,
    required this.solved,
    this.solvedAt,
  });

  factory ParticipantProblem.fromJson(Map<String, dynamic> json) {
    return ParticipantProblem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      roomId: (json['roomId'] as num?)?.toInt() ?? 0,
      problemId: (json['problemId'] as num?)?.toInt() ?? 0,
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
      penalty: (json['penalty'] as num?)?.toInt() ?? 0,
      solved: json['solved'] as bool? ?? false,
      solvedAt: (json['solvedAt'] as num?)?.toInt(),
    );
  }
}

class LeaderboardEntry {
  final int userId;
  final int solved;
  final int penalty;
  final int? lastSolvedTime;
  final int rank;

  LeaderboardEntry({
    required this.userId,
    required this.solved,
    required this.penalty,
    this.lastSolvedTime,
    required this.rank,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: (json['userId'] as num).toInt(),
      solved: (json['solved'] as num).toInt(),
      penalty: (json['penalty'] as num).toInt(),
      lastSolvedTime: (json['lastSolvedTime'] as num?)?.toInt(),
      rank: (json['rank'] as num).toInt(),
    );
  }
}

/// Full room state — mirrors the backend RoomStateResponse DTO.
/// Returned by GET /rooms/state and broadcast via WebSocket /topic/room/{id}.
class RoomStateModel {
  final int roomId;

  /// "WAITING" | "ACTIVE" | "FINISHED"
  final String status;

  /// Epoch ms when contest started (null before start)
  final int? startTime;

  /// Contest duration in milliseconds (typically 600_000 = 10 min)
  final int? duration;

  /// The authenticated user's id (only set when fetched via REST, null in WS broadcasts)
  final int? currentUserId;

  /// The opponent's user id (null when no 2nd player has joined yet)
  final int? opponentUserId;

  final List<LeaderboardEntry> leaderboard;
  final List<ParticipantProblem> myProblems;
  final List<ParticipantProblem> opponentProblems;

  RoomStateModel({
    required this.roomId,
    required this.status,
    this.startTime,
    this.duration,
    this.currentUserId,
    this.opponentUserId,
    required this.leaderboard,
    required this.myProblems,
    required this.opponentProblems,
  });

  factory RoomStateModel.fromJson(Map<String, dynamic> json) {
    return RoomStateModel(
      roomId: (json['roomId'] as num).toInt(),
      status: json['status'] as String? ?? 'WAITING',
      startTime: (json['startTime'] as num?)?.toInt(),
      duration: (json['duration'] as num?)?.toInt(),
      currentUserId: (json['currentUserId'] as num?)?.toInt(),
      opponentUserId: (json['opponentUserId'] as num?)?.toInt(),
      leaderboard: (json['leaderboard'] as List? ?? [])
          .map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      myProblems: (json['myProblems'] as List? ?? [])
          .map((e) => ParticipantProblem.fromJson(e as Map<String, dynamic>))
          .toList(),
      opponentProblems: (json['opponentProblems'] as List? ?? [])
          .map((e) => ParticipantProblem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Remaining milliseconds based on startTime + duration.
  /// Returns null if the contest hasn't started yet.
  int? get remainingMs {
    if (startTime == null || duration == null) return null;
    final elapsed = DateTime.now().millisecondsSinceEpoch - startTime!;
    final remaining = duration! - elapsed;
    return remaining > 0 ? remaining : 0;
  }
}