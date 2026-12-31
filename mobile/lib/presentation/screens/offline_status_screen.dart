import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization.dart';
import '../state/app_state.dart';

class OfflineStatusScreen extends ConsumerStatefulWidget {
  const OfflineStatusScreen({super.key});

  @override
  ConsumerState<OfflineStatusScreen> createState() => _OfflineStatusScreenState();
}

class _OfflineStatusScreenState extends ConsumerState<OfflineStatusScreen> {
  String? _statusNote;

  Future<void> _triggerSync() async {
    setState(() => _statusNote = null);
    try {
      final result = await ref.read(appSessionProvider.notifier).syncNow();
      if (!mounted) return;
      setState(() {
        _statusNote = result.offlineFallbackUsed
            ? 'Offline fallback active (using cached v${result.versionNumber})'
            : 'Synced v${result.versionNumber}: +${result.downloadedQuestions} questions, -${result.deletedQuestions} removed.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusNote = 'Sync failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionProvider);
    final strings = AppStrings(session.languageCode);

    return Scaffold(
      appBar: AppBar(title: Text(strings.offlineStatus)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Release Version: v${session.lastSyncVersion}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Cached Offline Questions: ${session.offlineQuestionCount}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Class ${session.selectedClassId} • Language: ${session.languageCode.toUpperCase()}',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (session.isSyncing) ...[
              LinearProgressIndicator(value: session.syncProgress, minHeight: 10),
              const SizedBox(height: 8),
              Text(session.syncMessage, textAlign: TextAlign.center),
              const SizedBox(height: 16),
            ],
            if (_statusNote != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  _statusNote!,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF4F46E5)),
                ),
              ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: session.isSyncing ? null : _triggerSync,
              icon: const Icon(Icons.sync),
              label: Text(strings.syncNow, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}
