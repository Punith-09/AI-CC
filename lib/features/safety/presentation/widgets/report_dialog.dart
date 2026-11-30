import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/safety_models.dart';

class ReportDialog extends StatefulWidget {
  final ReportTargetType targetType;
  final String targetId;
  final Future<void> Function({
    required ReportTargetType targetType,
    required String targetId,
    required ReportReason reason,
    String? description,
  })
  onSubmit;

  const ReportDialog({
    super.key,
    required this.targetType,
    required this.targetId,
    required this.onSubmit,
  });

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  final _descriptionController = TextEditingController();
  ReportReason? _reason;
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _reason;
    if (reason == null || _isSubmitting) {
      setState(() => _error = 'Choose a reason for your report.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      await widget.onSubmit(
        targetType: widget.targetType,
        targetId: widget.targetId,
        reason: reason,
        description: _descriptionController.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString().replaceFirst('Exception: ', '');
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    return AlertDialog(
      title: Text('Report content', style: TextStyle(color: textColor)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Why are you reporting this?',
              style: TextStyle(color: textColor),
            ),
            const SizedBox(height: 8),
            RadioGroup<ReportReason>(
              groupValue: _reason,
              onChanged: (value) {
                if (_isSubmitting) return;
                setState(() {
                  _reason = value;
                  _error = null;
                });
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: ReportReason.values
                    .map(
                      (reason) => RadioListTile<ReportReason>(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(
                          reason.label,
                          style: TextStyle(color: textColor),
                        ),
                        value: reason,
                      ),
                    )
                    .toList(),
              ),
            ),
            TextField(
              controller: _descriptionController,
              enabled: !_isSubmitting,
              maxLength: 500,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Additional details (optional)',
                alignLabelWithHint: true,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: AppColors.danger)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Submit report'),
        ),
      ],
    );
  }
}
