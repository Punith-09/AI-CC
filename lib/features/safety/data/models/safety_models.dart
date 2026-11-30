enum ReportTargetType {
  post('post'),
  comment('comment'),
  story('story'),
  profile('profile'),
  message('message');

  const ReportTargetType(this.apiValue);
  final String apiValue;
}

enum ReportReason {
  harassment('HARASSMENT_BULLYING', 'Harassment or bullying'),
  hateSpeech('HATE_SPEECH', 'Hate speech'),
  sexualContent('SEXUAL_CONTENT', 'Nudity or sexual content'),
  violence('VIOLENCE', 'Violence'),
  spam('SPAM', 'Spam'),
  impersonation('IMPERSONATION', 'Impersonation'),
  other('OTHER', 'Other');

  const ReportReason(this.apiValue, this.label);
  final String apiValue;
  final String label;
}

class BlockedUserModel {
  final String id;
  final String username;
  final String displayName;
  final String? profilePicture;

  const BlockedUserModel({
    required this.id,
    required this.username,
    required this.displayName,
    this.profilePicture,
  });

  factory BlockedUserModel.fromJson(Map<String, dynamic> json) {
    final userValue = json['user'] ?? json['blockedUser'] ?? json['blocked'];
    final user = userValue is Map ? Map<String, dynamic>.from(userValue) : json;
    final id = (user['id'] ?? user['_id'] ?? user['userId'] ?? '').toString();
    final username = (user['username'] ?? user['handle'] ?? '').toString();
    final displayName =
        (user['fullName'] ?? user['displayName'] ?? user['name'] ?? username)
            .toString();
    final picture =
        (user['profilePhoto'] ??
                user['profileImage'] ??
                user['profile_photo'] ??
                user['avatar'])
            ?.toString();

    return BlockedUserModel(
      id: id,
      username: username,
      displayName: displayName,
      profilePicture: picture,
    );
  }
}

abstract final class SafetyTerms {
  static const String version = '1.0';
}
