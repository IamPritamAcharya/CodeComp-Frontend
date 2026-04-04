class ApiEndpoints {
  // AUTH
  static const String login = "/auth/login";
  static const String oauthSuccess = "/auth/oauth-success";

  // ROOMS
  static const String createRoom = "/rooms/create";
  static const String joinRoom = "/rooms/join";
  static const String startContest = "/rooms/start";
  static const String endContest = "/rooms/end";

  // SUBMISSION
  static const String submit = "/rooms/submit";

  // DATA
  static const String leaderboard = "/rooms/leaderboard";
  static const String stats = "/rooms/stats";
  static const String profile = "/rooms/profile";

  static const String roomState = "/rooms/state";
  static const String problems = "/rooms/problems";
}

class SocketEndpoints {
  static const String baseWs = "http://localhost:8081/ws";

  static String roomTopic(int roomId) => "/topic/room/$roomId";
}
