import 'package:dio/dio.dart';

import '../../../../core/api/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/safety_models.dart';

class SafetyRemoteDataSource {
  final DioClient _dioClient;

  SafetyRemoteDataSource(this._dioClient);

  Future<void> submitReport({
    required ReportTargetType targetType,
    required String targetId,
    required ReportReason reason,
    String? description,
  }) async {
    await _dioClient.post(
      ApiEndpoints.reports,
      data: {
        'targetType': targetType.apiValue,
        'targetId': targetId,
        'reason': reason.apiValue,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
      },
    );
  }

  Future<void> blockUser(String userId) async {
    await _dioClient.post(ApiEndpoints.blockUser(userId));
  }

  Future<void> unblockUser(String userId) async {
    await _dioClient.delete(ApiEndpoints.blockUser(userId));
  }

  Future<List<BlockedUserModel>> getBlockedUsers() async {
    final response = await _dioClient.get(ApiEndpoints.blockedUsers);
    final dynamic data = response.data;
    dynamic list;
    if (data is List) {
      list = data;
    } else if (data is Map) {
      list =
          data['data'] ??
          data['users'] ??
          data['blockedUsers'] ??
          data['blocked'];
      if (list is Map) {
        list = list['users'] ?? list['items'] ?? list['blockedUsers'];
      }
    }

    if (list is! List) {
      throw const FormatException('Invalid blocked users response');
    }
    return list
        .whereType<Map>()
        .map(
          (item) => BlockedUserModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .where((user) => user.id.isNotEmpty)
        .toList(growable: false);
  }

  static String errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final message = data['message'] ?? data['error'] ?? data['detail'];
        if (message is List && message.isNotEmpty) {
          return message.map((item) => item.toString()).join('\n');
        }
        if (message != null && message.toString().isNotEmpty) {
          return message.toString();
        }
      }

      switch (error.response?.statusCode) {
        case 401:
          return 'Please sign in again to continue.';
        case 403:
          return 'You are not allowed to perform this action.';
        case 404:
          return 'This content or account is no longer available.';
        case 429:
          return 'Too many requests. Please try again later.';
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return 'Network error. Check your connection and try again.';
      }
    }
    if (error is FormatException) return error.message;
    return 'Something went wrong. Please try again.';
  }
}
