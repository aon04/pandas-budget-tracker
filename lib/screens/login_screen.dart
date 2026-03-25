import 'package:flutter/material.dart';
import 'package:panda_budget_tracker/screens/home_shell.dart';
import 'package:panda_budget_tracker/services/storage_service.dart';
import 'package:panda_budget_tracker/widgets/panda_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final existing = StorageService.instance.getUsername();
    if (existing != null && existing.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => HomeShell(username: existing)),
        );
      });
    }
  }

  Future<void> _continue() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await StorageService.instance.saveUsername(name);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => HomeShell(username: name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Center(child: PandaLogo(size: 128)),
              const SizedBox(height: 32),
              const Text(
                'Offline budget tracking, with panda focus.',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Local-first money management in a clean black and white interface.',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _nameController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _continue(),
                decoration: const InputDecoration(
                  labelText: 'Your name',
                  hintText: 'Enter a profile name',
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _continue,
                  child: const Text('Enter app'),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'No cloud. No account server. Just your device.',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
