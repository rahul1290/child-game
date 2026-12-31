import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization.dart';
import '../state/app_state.dart';

class ParentSetupScreen extends ConsumerStatefulWidget {
  const ParentSetupScreen({super.key});

  @override
  ConsumerState<ParentSetupScreen> createState() => _ParentSetupScreenState();
}

class _ParentSetupScreenState extends ConsumerState<ParentSetupScreen> {
  final _emailController = TextEditingController(text: 'parent@kidslearning.local');
  final _passwordController = TextEditingController(text: 'ChangeMeParent123!');
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _connectParent() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(appSessionProvider.notifier).loginParentAndSelectStudent(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      await ref.read(appSessionProvider.notifier).syncNow();
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionProvider);
    final strings = AppStrings(session.languageCode);

    return Scaffold(
      appBar: AppBar(title: Text(strings.parentSetupTitle)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'Parent-managed profile setup: No child email, phone number, or location is collected.',
                style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF3730A3)),
              ),
            ),
            const SizedBox(height: 18),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Parent Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Parent Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: _loading ? null : _connectParent,
              child: Text(_loading ? 'Connecting & Syncing...' : 'Sign In & Download Question Pack'),
            ),
          ],
        ),
      ),
    );
  }
}
