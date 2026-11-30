import 'package:flutter/material.dart';

import '../../../../common/widgets/user_avatar.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../data/models/safety_models.dart';
import '../../data/repository/safety_repository.dart';

class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  List<BlockedUserModel> _users = const [];
  final Set<String> _unblocking = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final users = await sl<SafetyRepository>().getBlockedUsers();
      if (mounted) setState(() => _users = users);
    } catch (error) {
      if (mounted) {
        setState(() => _error = SafetyRepository.errorMessage(error));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _unblock(BlockedUserModel user) async {
    if (_unblocking.contains(user.id)) return;
    setState(() => _unblocking.add(user.id));
    try {
      await sl<SafetyRepository>().unblockUser(user.id);
      if (mounted) {
        await _loadUsers();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${user.displayName} has been unblocked.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(SafetyRepository.errorMessage(error)),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _unblocking.remove(user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.darkScaffold : Colors.white;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Blocked users'),
        backgroundColor: background,
        foregroundColor: textColor,
      ),
      body: RefreshIndicator(
        onRefresh: _loadUsers,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? ListView(
                children: [
                  const SizedBox(height: 140),
                  Center(
                    child: Column(
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        TextButton(
                          onPressed: _loadUsers,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : _users.isEmpty
            ? ListView(
                children: [
                  const SizedBox(height: 160),
                  Icon(
                    Icons.block_outlined,
                    size: 44,
                    color: textColor.withValues(alpha: 0.45),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'You have not blocked anyone.',
                      style: TextStyle(color: textColor),
                    ),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: _users.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, indent: 72),
                itemBuilder: (context, index) {
                  final user = _users[index];
                  return ListTile(
                    leading: UserAvatar(
                      imageUrl: user.profilePicture,
                      name: user.displayName,
                      radius: 22,
                    ),
                    title: Text(
                      user.displayName,
                      style: TextStyle(color: textColor),
                    ),
                    subtitle: user.username.isEmpty
                        ? null
                        : Text('@${user.username}'),
                    trailing: OutlinedButton(
                      onPressed: _unblocking.contains(user.id)
                          ? null
                          : () => _unblock(user),
                      child: _unblocking.contains(user.id)
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Unblock'),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
