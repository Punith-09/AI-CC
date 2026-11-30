import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/safety_models.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    return Scaffold(
      appBar: AppBar(title: const Text('Terms of Use')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Community safety',
            style: TextStyle(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'By using TreeKo, you agree not to post or send harassment or bullying, hate speech, nudity or sexual content, violence, spam, or impersonating content. You are responsible for the content you share.',
            style: TextStyle(color: textColor, height: 1.55),
          ),
          const SizedBox(height: 16),
          Text(
            'Report inappropriate content or accounts in the app. Reports are reviewed by the moderation team. Content that violates these rules may be removed, and accounts may be warned, suspended, or banned.',
            style: TextStyle(color: textColor, height: 1.55),
          ),
          const SizedBox(height: 24),
          Text(
            'Terms version ${SafetyTerms.version}',
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
