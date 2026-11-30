import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../explore/presentation/providers/explore_provider.dart';
import '../../../home/presentation/providers/home_feed_provider.dart';
import '../../../messages/presentation/providers/messages_provider.dart';
import '../../../stories/presentation/providers/stories_provider.dart';
import '../../data/models/safety_models.dart';
import '../../data/repository/safety_repository.dart';
import 'report_dialog.dart';

abstract final class SafetyActions {
  static Future<void> showUserMenu(
    BuildContext context, {
    required ReportTargetType targetType,
    required String targetId,
    required String userId,
    required String displayName,
    VoidCallback? onBlocked,
  }) async {
    final isSelf =
        userId.isEmpty || userId == LocalStorage.instance.getUserId();
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (targetId.isNotEmpty && !isSelf)
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Report'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  report(context, targetType: targetType, targetId: targetId);
                },
              ),
            if (!isSelf)
              ListTile(
                leading: const Icon(
                  Icons.block_outlined,
                  color: AppColors.danger,
                ),
                title: const Text('Block user'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  block(
                    context,
                    userId: userId,
                    displayName: displayName,
                    onBlocked: onBlocked,
                  );
                },
              ),
            if (isSelf)
              const ListTile(
                title: Text('No actions available'),
                enabled: false,
              ),
          ],
        ),
      ),
    );
  }

  static Future<void> report(
    BuildContext context, {
    required ReportTargetType targetType,
    required String targetId,
  }) async {
    if (targetId.isEmpty) return;
    final repository = sl<SafetyRepository>();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (_) => ReportDialog(
        targetType: targetType,
        targetId: targetId,
        onSubmit:
            ({
              required targetType,
              required targetId,
              required reason,
              description,
            }) async {
              try {
                await repository.submitReport(
                  targetType: targetType,
                  targetId: targetId,
                  reason: reason,
                  description: description,
                );
              } catch (error) {
                throw Exception(SafetyRepository.errorMessage(error));
              }
            },
      ),
    );

    if (submitted == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Report submitted. Thank you for helping keep TreeKo safe.',
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  static Future<bool> block(
    BuildContext context, {
    required String userId,
    required String displayName,
    VoidCallback? onBlocked,
  }) async {
    final currentUserId = LocalStorage.instance.getUserId();
    if (userId.isEmpty || userId == currentUserId) return false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Block this account?'),
        content: Text(
          '$displayName will no longer be able to interact with you, and their content will be hidden.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Block'),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;

    try {
      await sl<SafetyRepository>().blockUser(userId);
      if (!context.mounted) return true;
      final feed = context.read<HomeFeedProvider>();
      final stories = context.read<StoriesProvider>();
      final explore = context.read<ExploreProvider>();
      final messages = context.read<MessagesProvider>();
      feed.removePostsByCreator(userId);
      stories.removeUserStories(userId);
      explore.removeUser(userId);
      messages.removeChatsForParticipant(userId);
      unawaited(feed.refreshFeed());
      unawaited(feed.fetchVideos(isRefresh: true));
      unawaited(stories.fetchStories(silent: true));
      unawaited(explore.fetchExploreUsers());
      unawaited(messages.fetchChats(silent: true));
      onBlocked?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$displayName has been blocked.'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return true;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(SafetyRepository.errorMessage(error)),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return false;
    }
  }
}
