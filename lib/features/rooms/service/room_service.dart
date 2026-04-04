import 'package:dio/dio.dart';

import '../../../core/config/api_endpoints.dart';
import '../../../core/network/dio_client.dart';

class RoomService {
  final Dio dio;

  RoomService(DioClient client) : dio = client.dio;

  Future<Map<String, dynamic>> createRoom(String? password) async {
    final response = await dio.post(
      ApiEndpoints.createRoom,
      queryParameters: {if (password != null && password.isNotEmpty) 'password': password},
    );
    return response.data;
  }

  Future<String> joinRoom(int roomId, String password) async {
    final response = await dio.post(
      ApiEndpoints.joinRoom,
      queryParameters: {'roomId': roomId, 'password': password},
    );
    return response.data.toString();
  }

  Future<String> startContest(int roomId) async {
    final response = await dio.post(
      ApiEndpoints.startContest,
      queryParameters: {'roomId': roomId},
    );
    return response.data.toString();
  }

  Future<Map<String, dynamic>> endContest(int roomId) async {
    final response = await dio.post(
      ApiEndpoints.endContest,
      queryParameters: {'roomId': roomId},
    );
    return response.data;
  }

  Future<List<dynamic>> getLeaderboard(int roomId) async {
    final response = await dio.get(
      ApiEndpoints.leaderboard,
      queryParameters: {'roomId': roomId},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> getStats() async {
    final response = await dio.get(ApiEndpoints.stats);
    return response.data;
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await dio.get(ApiEndpoints.profile);
    return response.data;
  }

  Future<Map<String, dynamic>> getRoomState(int roomId) async {
    final response = await dio.get(
      ApiEndpoints.roomState,
      queryParameters: {'roomId': roomId},
    );
    return response.data;
  }

  Future<List<dynamic>> getRoomProblems(int roomId) async {
    final response = await dio.get(
      ApiEndpoints.problems,
      queryParameters: {'roomId': roomId},
    );
    return response.data;
  }
}
