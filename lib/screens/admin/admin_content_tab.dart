import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';

class _AdminTableConfig {
  final String table;
  final String label;
  final String titleEnKey;
  final String titleHiKey;
  final String bodyEnKey;
  final String bodyHiKey;
  final String? mediaKey;
  final String? mediaLabel;

  const _AdminTableConfig({
    required this.table,
    required this.label,
    required this.titleEnKey,
    required this.titleHiKey,
    required this.bodyEnKey,
    required this.bodyHiKey,
    this.mediaKey,
    this.mediaLabel,
  });
}

const _adminTables = [
  _AdminTableConfig(
    table: 'festivals',
    label: 'Festivals',
    titleEnKey: 'name_en',
    titleHiKey: 'name_hi',
    bodyEnKey: 'significance_en',
    bodyHiKey: 'significance_hi',
  ),
  _AdminTableConfig(
    table: 'devotional_items',
    label: 'Mantras & Aarti',
    titleEnKey: 'title_en',
    titleHiKey: 'title_hi',
    bodyEnKey: 'meaning_en',
    bodyHiKey: 'lyrics_hi',
    mediaKey: 'audio_url',
    mediaLabel: 'Audio URL (optional)',
  ),
  _AdminTableConfig(
    table: 'status_quotes',
    label: 'Status Quotes',
    titleEnKey: 'tag_en',
    titleHiKey: 'tag_hi',
    bodyEnKey: 'quote_en',
    bodyHiKey: 'quote_hi',
  ),
  _AdminTableConfig(
    table: 'wallpapers',
    label: 'Wallpapers',
    titleEnKey: 'title_en',
    titleHiKey: 'title_hi',
    bodyEnKey: 'symbol',
    bodyHiKey: 'symbol',
    mediaKey: 'image_url',
    mediaLabel: 'Image URL',
  ),
  _AdminTableConfig(
    table: 'ringtones',
    label: 'Ringtones',
    titleEnKey: 'title_en',
    titleHiKey: 'title_hi',
    bodyEnKey: 'tag',
    bodyHiKey: 'duration',
    mediaKey: 'audio_url',
    mediaLabel: 'Audio MP3 URL',
  ),
  _AdminTableConfig(
    table: 'reels',
    label: 'Reels',
    titleEnKey: 'title_en',
    titleHiKey: 'title_hi',
    bodyEnKey: 'caption',
    bodyHiKey: 'caption',
    mediaKey: 'video_url',
    mediaLabel: 'Video URL (MP4)',
  ),
];

class AdminContentTab extends ConsumerStatefulWidget {
  const AdminContentTab({super.key});

  @override
  ConsumerState<AdminContentTab> createState() => _AdminContentTabState();
}

class _AdminContentTabState extends ConsumerState<AdminContentTab> {
  _AdminTableConfig _active = _adminTables.first;
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRows();
  }

  Future<void> _loadRows() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await Supabase.instance.client
          .from(_active.table)
          .select()
          .limit(100);
      if (!mounted) return;
      setState(() {
        _rows = List<Map<String, dynamic>>.from(data as List);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  void _invalidateProviders() {
    if (_active.table == 'festivals') {
      ref.invalidate(festivalsProvider);
    } else if (_active.table == 'devotional_items') {
      ref.invalidate(devotionalItemsProvider);
    }
  }

  Future<void> _openForm({Map<String, dynamic>? existing}) async {
    final cfg = _active;
    final titleEnCtrl =
        TextEditingController(text: existing?[cfg.titleEnKey]?.toString() ?? '');
    final titleHiCtrl =
        TextEditingController(text: existing?[cfg.titleHiKey]?.toString() ?? '');
    final bodyEnCtrl =
        TextEditingController(text: existing?[cfg.bodyEnKey]?.toString() ?? '');
    final bodyHiCtrl =
        TextEditingController(text: existing?[cfg.bodyHiKey]?.toString() ?? '');
    final mediaCtrl = TextEditingController(
      text: cfg.mediaKey != null
          ? (existing?[cfg.mediaKey!]?.toString() ?? '')
          : '',
    );

    final isEdit = existing != null;
    bool uploading = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
        title: Text('${isEdit ? 'Edit' : 'Add'} ${cfg.label}'),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleEnCtrl,
                  decoration: InputDecoration(labelText: cfg.titleEnKey),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleHiCtrl,
                  decoration: InputDecoration(labelText: cfg.titleHiKey),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bodyEnCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: cfg.bodyEnKey),
                ),
                if (cfg.bodyHiKey != cfg.bodyEnKey) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: bodyHiCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: cfg.bodyHiKey),
                  ),
                ],
                if (cfg.mediaKey != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: mediaCtrl,
                          decoration: InputDecoration(
                            labelText: cfg.mediaLabel ?? cfg.mediaKey,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Upload file to Cloudflare R2',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.saffronColor(context),
                          foregroundColor: Colors.white,
                        ),
                        icon: uploading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.upload_file_rounded),
                        onPressed: uploading
                            ? null
                            : () async {
                          final isImage = cfg.table == 'wallpapers';
                          final isVideo = cfg.table == 'reels';
                          final files = await FilePicker.pickFiles(
                            type: isImage
                                ? FileType.image
                                : isVideo
                                    ? FileType.video
                                    : FileType.audio,
                          );
                          if (files.isEmpty) return;
                          final file = files.first;
                          final bytes = await file.readAsBytes();
                          setDialogState(() => uploading = true);
                          try {
                            final uri = Uri.parse(
                              '${SupabaseConfig.url}/functions/v1/upload-to-r2',
                            );
                            final req = http.MultipartRequest('POST', uri)
                              ..fields['folder'] = cfg.table
                              ..files.add(
                                http.MultipartFile.fromBytes(
                                  'file',
                                  bytes,
                                  filename: file.name,
                                ),
                              );
                            final streamed = await req.send();
                            final body = await streamed.stream.bytesToString();
                            final data = jsonDecode(body) as Map<String, dynamic>;
                            if (streamed.statusCode == 200 && data['ok'] == true) {
                              mediaCtrl.text = data['url']?.toString() ?? '';
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Uploaded to Cloudflare R2: ${file.name}'),
                                  ),
                                );
                              }
                            } else {
                              throw Exception(data['error'] ?? 'HTTP ${streamed.statusCode}');
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Upload failed: $e')),
                              );
                            }
                          } finally {
                            setDialogState(() => uploading = false);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.saffronColor(context),
              foregroundColor: Colors.white,
            ),
            onPressed: uploading
                ? null
                : () async {
              if (titleEnCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Title is required.')),
                );
                return;
              }
              if ((cfg.table == 'reels' || cfg.table == 'wallpapers') &&
                  mediaCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please upload or enter a media URL first.')),
                );
                return;
              }
              final payload = <String, dynamic>{
                cfg.titleEnKey: titleEnCtrl.text.trim(),
                cfg.titleHiKey: titleHiCtrl.text.trim(),
                cfg.bodyEnKey: bodyEnCtrl.text.trim(),
              };
              if (cfg.bodyHiKey != cfg.bodyEnKey) {
                payload[cfg.bodyHiKey] = bodyHiCtrl.text.trim();
              }
              if (cfg.mediaKey != null && mediaCtrl.text.trim().isNotEmpty) {
                payload[cfg.mediaKey!] = mediaCtrl.text.trim();
              }
              if (!isEdit && cfg.table == 'festivals') {
                payload['festival_date'] = DateTime.now()
                    .add(const Duration(days: 7))
                    .toIso8601String()
                    .split('T')
                    .first;
                payload['tithi'] = 'Shukla Paksha';
              }
              if (!isEdit && cfg.table == 'devotional_items') {
                payload['category'] = 'mantra';
                payload['deity'] = 'Sanatan Dharma';
                payload['lyrics_sa'] = bodyHiCtrl.text.trim();
              }

              try {
                final client = Supabase.instance.client;
                if (isEdit) {
                  await client
                      .from(cfg.table)
                      .update(payload)
                      .eq('id', existing['id']);
                } else {
                  await client.from(cfg.table).insert(payload);
                }
                _invalidateProviders();
                if (ctx.mounted) Navigator.of(ctx).pop();
                await _loadRows();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEdit ? 'Updated successfully.' : 'Created successfully.'),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Save failed: $e')),
                  );
                }
              }
            },
            child: Text(isEdit ? 'Save Changes' : 'Create'),
          ),
        ],
      ),
      ),
    );

    titleEnCtrl.dispose();
    titleHiCtrl.dispose();
    bodyEnCtrl.dispose();
    bodyHiCtrl.dispose();
    mediaCtrl.dispose();
  }

  Future<void> _deleteRow(Map<String, dynamic> row) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item?'),
        content: Text('Delete "${row[_active.titleEnKey] ?? row['id']}" permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    try {
      // Also delete linked media file from Cloudflare R2 if present
      final mediaUrl = _active.mediaKey != null
          ? row[_active.mediaKey!]?.toString()
          : null;
      if (mediaUrl != null &&
          mediaUrl.isNotEmpty &&
          StorageConfig.r2PublicBaseUrl.isNotEmpty &&
          mediaUrl.startsWith(StorageConfig.r2PublicBaseUrl)) {
        try {
          await http.delete(
            Uri.parse('${SupabaseConfig.url}/functions/v1/upload-to-r2'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'url': mediaUrl}),
          );
        } catch (_) {}
      }

      await Supabase.instance.client
          .from(_active.table)
          .delete()
          .eq('id', row['id']);
      _invalidateProviders();
      await _loadRows();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Deleted successfully.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top Admin Toolbar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _adminTables.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final cfg = _adminTables[idx];
                      final selected = cfg.table == _active.table;
                      return ChoiceChip(
                        label: Text(
                          cfg.label,
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppColors.textPrimary(context),
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        selectedColor: AppColors.saffronColor(context),
                        backgroundColor: AppColors.cardBg(context),
                        side: BorderSide(
                          color: selected
                              ? AppColors.saffronColor(context)
                              : AppColors.dividerColor(context),
                        ),
                        selected: selected,
                        onSelected: (_) {
                          if (!selected) {
                            setState(() => _active = cfg);
                            _loadRows();
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.saffronColor(context),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Data List
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text('Error: $_error'),
                      ),
                    )
                  : _rows.isEmpty
                      ? Center(
                          child: Text(
                            'No ${_active.label} found. Tap "+ Add" to create one.',
                            style: TextStyle(color: AppColors.textMuted(context)),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadRows,
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _rows.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (_, idx) {
                              final row = _rows[idx];
                              final title = row[_active.titleEnKey]?.toString() ?? 'Untitled';
                              final subtitle = row[_active.titleHiKey]?.toString() ??
                                  row[_active.bodyEnKey]?.toString() ??
                                  '';

                              return Container(
                                decoration: BoxDecoration(
                                  color: AppColors.cardBg(context),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.dividerColor(context),
                                  ),
                                ),
                                child: ListTile(
                                  title: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  subtitle: subtitle.isEmpty
                                      ? null
                                      : Text(
                                          subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: AppColors.textMuted(context),
                                            fontSize: 12.5,
                                          ),
                                        ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Edit',
                                        icon: const Icon(Icons.edit_outlined, size: 20),
                                        onPressed: () => _openForm(existing: row),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete',
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 20,
                                          color: Colors.red.shade400,
                                        ),
                                        onPressed: () => _deleteRow(row),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
        ),
      ],
    );
  }
}
