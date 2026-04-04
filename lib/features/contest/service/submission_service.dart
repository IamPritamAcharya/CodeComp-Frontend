import 'package:dio/dio.dart';

import '../../../core/config/api_endpoints.dart';
import '../../../core/network/dio_client.dart';

class SubmissionService {
  final Dio dio;

  SubmissionService(DioClient client) : dio = client.dio;

  Future<Map<String, dynamic>> submitCode({
    required int roomId,
    required int problemId,
    required String code,
    required int languageId,
  }) async {
    final response = await dio.post(
      ApiEndpoints.submit,
      data: {
        "roomId": roomId,
        "problemId": problemId,
        "code": code,
        "languageId": languageId,
      },
    );

    return response.data;
  }
}