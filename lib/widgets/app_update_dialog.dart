import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/app_update_service.dart';

class AppUpdateDialog extends StatefulWidget {
  const AppUpdateDialog({super.key, required this.update});

  final AppUpdateInfo update;

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog> {
  String? _errorMessage;

  Future<void> _openDownloadUrl() async {
    final uri = Uri.tryParse(widget.update.apkUrl);
    if (uri == null) {
      setState(() => _errorMessage = 'Invalid update URL.');
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;

    if (launched) {
      if (!widget.update.forceUpdate) {
        Navigator.of(context).pop();
      }
    } else {
      setState(() {
        _errorMessage = 'Could not open browser. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final update = widget.update;

    return PopScope(
      canPop: !update.forceUpdate,
      child: AlertDialog(
        title: Text('Update Available (v${update.versionName})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (update.releaseNotes.isNotEmpty) ...[
              Text(update.releaseNotes),
              const SizedBox(height: 12),
            ],
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
        actions: [
          if (!update.forceUpdate)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Later'),
            ),
          FilledButton(
            onPressed: _openDownloadUrl,
            child: const Text('Update Now'),
          ),
        ],
      ),
    );
  }
}
