class ParticipantProblem {
  final int problemId;
  final int attempts;
  final int penalty;
  final bool solved;

  ParticipantProblem({
    required this.problemId,
    required this.attempts,
    required this.penalty,
    required this.solved,
  });

  factory ParticipantProblem.fromJson(Map<String, dynamic> json) {
    return ParticipantProblem(
      problemId: json['problemId'],
      attempts: json['attempts'] ?? 0,
      penalty: json['penalty'] ?? 0,
      solved: json['solved'] ?? false,
    );
  }
}

class LeaderboardEntry {
  final int userId;
  final int solved;
  final int penalty;
  final int rank;

  LeaderboardEntry({
    required this.userId,
    required this.solved,
    required this.penalty,
    required this.rank,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: json['userId'],
      solved: json['solved'],
      penalty: json['penalty'],
      rank: json['rank'],
    );
  }
}

class RoomStateModel {
  final int roomId;
  final List<LeaderboardEntry> leaderboard;
  final List<ParticipantProblem> myProblems;
  final List<ParticipantProblem> opponentProblems;

  RoomStateModel({
    required this.roomId,
    required this.leaderboard,
    required this.myProblems,
    required this.opponentProblems,
  });

  factory RoomStateModel.fromJson(Map<String, dynamic> json) {
    return RoomStateModel(
      roomId: json['roomId'],
      leaderboard: (json['leaderboard'] as List)
          .map((e) => LeaderboardEntry.fromJson(e))
          .toList(),
      myProblems: (json['myProblems'] as List)
          .map((e) => ParticipantProblem.fromJson(e))
          .toList(),
      opponentProblems: (json['opponentProblems'] as List)
          .map((e) => ParticipantProblem.fromJson(e))
          .toList(),
    );
  }
}