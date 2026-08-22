import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../app/widgets.dart';
import '../../data/data_management.dart';

/// A live system readout, not a policy page.
///
/// Every row reports the product's actual current state. The honest limits are
/// stated in full rather than softened — with this audience, naming what the
/// product cannot protect is what makes the rest of the claims credible.
class PrivacyScreen extends ConsumerStatefulWidget {
  const PrivacyScreen({super.key});

  @override
  ConsumerState<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends ConsumerState<PrivacyScreen> {
  int? _dbBytes;
  String? _status;

  @override
  void initState() {
    super.initState();
    Future.microtask(_refresh);
  }

  Future<void> _refresh() async {
    final bytes = await ref.read(dataManagementProvider).databaseSizeBytes();
    if (mounted) setState(() => _dbBytes = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    final paths = ref.watch(appPathsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Privacy', style: KsType.title.copyWith(color: c.textPrimary)),
        const SizedBox(height: KsSpace.xs),
        Text(
          'KeySense stores counters. It has no code that captures text, and no '
          'code that sends anything to a network.',
          style: KsType.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: KsSpace.xl),

        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _list(c, 'Stored', c.accent, const [
                  ('Key press counts', 'Per key, per day, per session'),
                  ('Modifier shortcuts', 'Counts only, e.g. Ctrl+C'),
                  ('Session times', 'Start, end, and active typing duration'),
                  ('Application names', 'Executable path of the foreground app'),
                  ('Aggregate timing', 'Per session and per day only'),
                ]),
              ),
              const SizedBox(width: KsSpace.gutter),
              Expanded(
                child: _list(c, 'Never stored', null, const [
                  ('Typed text', ''),
                  ('The order keys were pressed in', ''),
                  ('Individual keystroke timings', ''),
                  ('Window titles and document names', ''),
                  ('Clipboard contents', ''),
                  ('Screenshots', ''),
                ]),
              ),
            ],
          ),
        ),
        const SizedBox(height: KsSpace.gutter),

        KsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KsSectionHeader('System state'),
              _kv(c, 'Database', paths.databaseFile.path),
              _kv(c, 'Database size',
                  _dbBytes == null ? '—' : _formatBytes(_dbBytes!)),
              _kv(c, 'Network', 'No network code present'),
              _kv(c, 'Encryption at rest',
                  'Not enabled in this build — see the note below'),
            ],
          ),
        ),
        const SizedBox(height: KsSpace.gutter),

        KsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KsSectionHeader('Honest limits'),
              _limit(c,
                  'KeySense cannot see input to applications running as '
                  'administrator, or to the Windows secure desktop (UAC '
                  'prompts, the lock screen, Ctrl+Alt+Del). Counts from those '
                  'windows are missing, not hidden.'),
              _limit(c,
                  'Excluding an application reduces exposure but is not '
                  'complete protection: passwords are also typed into '
                  'browsers, sign-in prompts, and installers.'),
              _limit(c,
                  'The database is not encrypted in this build. Anything '
                  'running under your Windows account can read it, exactly as '
                  'KeySense does.'),
            ],
          ),
        ),
        const SizedBox(height: KsSpace.gutter),

        KsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KsSectionHeader('Your data'),
              Text(
                'Export writes every statistic KeySense holds as JSON. There '
                'is no typed text anywhere in the schema to leak.',
                style: KsType.body.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: KsSpace.lg),
              Row(
                children: [
                  KsButton(
                      label: 'Export all data (JSON)',
                      primary: false,
                      onTap: _export),
                  const SizedBox(width: KsSpace.md),
                  KsButton(
                      label: "Delete today's statistics",
                      primary: false,
                      onTap: () => _confirmDelete(DeleteScope.today)),
                  const SizedBox(width: KsSpace.md),
                  KsButton(
                      label: 'Delete everything',
                      danger: true,
                      onTap: () => _confirmDelete(DeleteScope.everything)),
                ],
              ),
              if (_status != null) ...[
                const SizedBox(height: KsSpace.lg),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(KsSpace.md),
                  decoration: BoxDecoration(
                    color: c.inset,
                    borderRadius: BorderRadius.circular(KsRadius.control),
                    border: Border.all(color: c.borderSubtle),
                  ),
                  child: Text(_status!,
                      style: KsType.small.copyWith(color: c.textPrimary)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _export() async {
    final paths = ref.read(appPathsProvider);
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final target = File(p.join(paths.dataDir.path, 'keysense-export-$stamp.json'));
    await ref.read(dataManagementProvider).exportJson(target);
    if (!mounted) return;
    setState(() => _status = 'Exported to ${target.path}');
  }

  Future<void> _confirmDelete(DeleteScope scope) async {
    final c = KsTheme.of(context);
    final everything = scope == DeleteScope.everything;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KsRadius.modal),
          side: BorderSide(color: c.borderStrong),
        ),
        title: Text(everything ? 'Delete everything?' : "Delete today's data?",
            style: KsType.section.copyWith(color: c.textPrimary)),
        content: Text(
          everything
              ? 'Every statistic KeySense holds will be removed and the '
                  'database file compacted. This cannot be undone.'
              : "Today's counters and sessions will be removed. Lifetime "
                  'totals will be recalculated from the remaining days.',
          style: KsType.body.copyWith(color: c.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel',
                style: KsType.body.copyWith(color: c.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Delete',
                style: KsType.body
                    .copyWith(color: c.danger, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // Flush first so in-flight counters are not written back after deletion.
    await ref.read(collectorProvider).flushNow();
    final result = await ref.read(dataManagementProvider).delete(scope);
    await _refresh();
    ref.read(refreshTickProvider.notifier).state++;

    if (!mounted) return;
    setState(() => _status = everything
        ? 'Deleted. Verified empty: ${result.tablesCleared.length} tables.'
        : 'Deleted today from ${result.tablesCleared.length} tables.');
  }

  Widget _list(KsColors c, String title, Color? dot,
          List<(String, String)> rows) =>
      KsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dot,
                    border: dot == null
                        ? Border.all(color: c.textTertiary)
                        : null,
                  ),
                ),
                const SizedBox(width: KsSpace.sm),
                Text(title.toUpperCase(),
                    style: KsType.label.copyWith(color: c.textSecondary)),
              ],
            ),
            const SizedBox(height: KsSpace.lg),
            for (final r in rows)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: KsSpace.md),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: c.borderSubtle)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.$1,
                        style: KsType.body.copyWith(
                            color: dot == null ? c.textSecondary : c.textPrimary)),
                    if (r.$2.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(r.$2,
                          style:
                              KsType.caption.copyWith(color: c.textTertiary)),
                    ],
                  ],
                ),
              ),
          ],
        ),
      );

  Widget _kv(KsColors c, String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: KsSpace.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 160,
              child: Text(k,
                  style: KsType.small.copyWith(color: c.textSecondary)),
            ),
            Expanded(
              child: SelectableText(v,
                  style: KsType.small.copyWith(color: c.textPrimary)),
            ),
          ],
        ),
      );

  Widget _limit(KsColors c, String text) => Padding(
        padding: const EdgeInsets.only(bottom: KsSpace.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 10,
              height: 1,
              margin: const EdgeInsets.only(top: 10),
              color: c.textTertiary,
            ),
            const SizedBox(width: KsSpace.md),
            Expanded(
              child: Text(text,
                  style: KsType.body
                      .copyWith(color: c.textSecondary, height: 1.5)),
            ),
          ],
        ),
      );

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
