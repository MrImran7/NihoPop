import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'progress_backup.dart';

class ProgressBackupPage extends StatefulWidget {
  final ProgressBackup backup;
  const ProgressBackupPage({super.key, required this.backup});

  @override
  State<ProgressBackupPage> createState() => _ProgressBackupPageState();
}

class _ProgressBackupPageState extends State<ProgressBackupPage> {
  final input = TextEditingController();
  String message = '';
  bool busy = false;
  String? undoBackup;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> run(bool restore) async {
    if (busy) return;
    setState(() { busy = true; message = ''; });
    try {
      if (restore) {
        final text = input.text.trim();
        final after = ProgressBackup.backupCounts(text);
        final before = widget.backup.currentCounts;
        final confirmed = await showDialog<bool>(context: context, builder: (ctx) =>
          AlertDialog(title: const Text('Replace current progress?'),
            scrollable: true,
            content: Column(mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('On this device → After restore'),
                const SizedBox(height: 8),
                for (final row in after.entries)
                  Text('${row.key}: ${before[row.key]} → ${row.value}'),
                const SizedBox(height: 12),
                Text(after.values.every((n) => n == 0)
                    ? 'This backup contains no study progress. Restoring it clears your current progress.'
                    : 'The backup replaces your current progress, even where the counts match.'),
              ]),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Replace progress')),
            ],
          ));
        if (confirmed != true || !mounted) return;
        final previous = widget.backup.exportText();
        await widget.backup.restore(text);
        undoBackup = previous;
        if (mounted) input.clear();
        message = 'Progress restored.';
      } else {
        await Clipboard.setData(ClipboardData(text: widget.backup.exportText()));
        message = 'Backup copied. Paste it somewhere safe to keep it.';
      }
    } on FormatException {
      message = 'Invalid or unsupported NihoPop backup. No progress was changed.';
    } catch (_) {
      message = restore ? 'Could not finish restoring progress. Keep your backup and try again.'
          : 'Could not copy the backup. Try again.';
    } finally {
      if (mounted) setState(() { busy = false; });
    }
  }

  Future<void> undoRestore() async {
    final previous = undoBackup;
    if (busy || previous == null) return;
    setState(() { busy = true; });
    try {
      await widget.backup.restore(previous);
      undoBackup = null;
      message = 'Previous progress restored.';
    } catch (_) {
      message = 'Could not undo the restore. Try again before leaving this screen.';
    } finally {
      if (mounted) setState(() { busy = false; });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(canPop: !busy, child: Scaffold(
    appBar: AppBar(title: const Text('Progress backup')),
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
      const Text('Copy your progress and save the text outside NihoPop. Paste it below to restore on this or another device.'),
      OutlinedButton(onPressed: busy ? null : () => run(false), child: const Text('Copy backup')),
      const SizedBox(height: 24),
      TextField(controller: input, enabled: !busy, minLines: 2, maxLines: 4,
        autocorrect: false, enableSuggestions: false,
        decoration: const InputDecoration(labelText: 'Backup text', border: OutlineInputBorder())),
      FilledButton(onPressed: busy ? null : () => run(true), child: const Text('Restore backup')),
      Semantics(liveRegion: true, child: Text(message)),
      if (undoBackup != null) ...[
        OutlinedButton(onPressed: busy ? null : undoRestore, child: const Text('Undo last restore')),
        const Text('Undo is available until you leave this screen.'),
      ],
    ])),
  ));
}
