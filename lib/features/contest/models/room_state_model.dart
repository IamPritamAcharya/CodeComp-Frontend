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

  RoomStateModel({
    required this.roomId,
    required this.leaderboard,
  });

  factory RoomStateModel.fromJson(Map<String, dynamic> json) {
    return RoomStateModel(
      roomId: json['roomId'],
      leaderboard: (json['leaderboard'] as List)
          .map((e) => LeaderboardEntry.fromJson(e))
          .toList(),
    );
  }
}