import '../datasource/safety_remote_data_source.dart';
import '../models/safety_models.dart';

class SafetyRepository {
  final SafetyRemoteDataSource _remoteDataSource;

  SafetyRepository(this._remoteDataSource);

  Future<void> submitReport({
    required ReportTargetType targetType,
    required String targetId,
    required ReportReason reason,
    String? description,
  }) {
    return _remoteDataSource.submitReport(
      targetType: targetType,
      targetId: targetId,
      reason: reason,
      description: description,
    );
  }

  Future<void> blockUser(String userId) => _remoteDataSource.blockUser(userId);

  Future<void> unblockUser(String userId) =>
      _remoteDataSource.unblockUser(userId);

  Future<List<BlockedUserModel>> getBlockedUsers() =>
      _remoteDataSource.getBlockedUsers();

  static String errorMessage(Object error) =>
      SafetyRemoteDataSource.errorMessage(error);
}
