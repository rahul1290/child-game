import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization.dart';
import '../state/app_state.dart';

class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final strings = AppStrings(session.languageCode);
    final students = session.availableStudents;

    return Scaffold(
      appBar: AppBar(title: Text(strings.studentProfilesTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (students.isEmpty && session.activeStudent != null)
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: ListTile(
                leading: const CircleAvatar(child: Text('🦉')),
                title: Text(session.activeStudent!.displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Class ${session.activeStudent!.classId} • ⭐ ${session.activeStudent!.starsTotal}'),
              ),
            ),
          ...students.map((st) => Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: ListTile(
                  leading: const CircleAvatar(child: Text('🎒')),
                  title: Text(st.displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Class ${st.classId} • ⭐ ${st.starsTotal}'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    await ref.read(appSessionProvider.notifier).selectStudentProfile(st);
                    if (context.mounted) Navigator.of(context).pop();
                  },
                ),
              )),
        ],
      ),
    );
  }
}
