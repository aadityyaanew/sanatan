import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ota_update/ota_update.dart';

import '../services/app_update_service.dart';

class AppUpdateDialog extends StatefulWidget {
  const AppUpdateDialog({super.key, required this.update});

  final AppUpdateInfo update;

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog> {
  StreamSubscription<OtaEvent>? _subscription;
  bool _isDownloading = false;
  double? _progress;
  String? _errorMessage;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _startDownload() {
    setState(() {
      _isDownloading = true;
      _progress = 0;
      _errorMessage = null;
    });

    _subscription = AppUpdateService.instance
        .startOtaUpdate(widget.update.apkUrl)
        .listen(
      (event) {
        if (!mounted) return;
        switch (event.status) {
          case OtaStatus.DOWNLOADING:
            final pct = double.tryParse(event.value ?? '');
            setState(() {
              _progress = pct != null ? (pct / 100).clamp(0.0, 1.0) : null;
            });
          case OtaStatus.INSTALLING:
          case OtaStatus.INSTALLATION_DONE:
            Navigator.of(context).pop();
          case OtaStatus.ALREADY_RUNNING_ERROR:
          case OtaStatus.PERMISSION_NOT_GRANTED_ERROR:
          case OtaStatus.INTERNAL_ERROR:
          case OtaStatus.DOWNLOAD_ERROR:
          case OtaStatus.CHECKSUM_ERROR:
          case OtaStatus.INSTALLATION_ERROR:
            setState(() {
              _isDownloading = false;
              _errorMessage = 'Update failed (${event.status.name}). Please try again.';
            });
          case OtaStatus.CANCELED:
            setState(() {
              _isDownloading = false;
            });
        }
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _isDownloading = false;
          _errorMessage = 'Download error: $error';
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final update = widget.update;

    return PopScope(
      canPop: !update.forceUpdate && !_isDownloading,
      child: AlertDialog(
        title: Text('Update Available (v${update.versionName})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (update.releaseNotes.isNotEmpty) ...[
              Text(update.releaseNotes),
              const SizedBox(height: 16),
            ],
            if (_isDownloading) ...[
              LinearProgressIndicator(value: _progress),
              const SizedBox(height: 8),
              Text(
                _progress != null
                    ? 'Downloading... ${(_progress! * 100).toStringAsFixed(0)}%'
                    : 'Downloading...',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
        actions: [
          if (!update.forceUpdate && !_isDownloading)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Later'),
            ),
          FilledButton(
            onPressed: _isDownloading ? null : _startDownload,
            child: Text(_isDownloading ? 'Updating...' : 'Update Now'),
          ),
        ],
      ),
    );
  }
}
