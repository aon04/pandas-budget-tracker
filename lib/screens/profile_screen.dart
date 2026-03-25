import 'package:flutter/material.dart';
import 'package:panda_budget_tracker/screens/login_screen.dart';
import 'package:panda_budget_tracker/services/storage_service.dart';
import 'package:panda_budget_tracker/widgets/panda_logo.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.username});

  final String username;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _budgetController;
  bool _darkMode = true;

  @override
  void initState() {
    super.initState();
    _budgetController = TextEditingController(
      text: StorageService.instance.getMonthlyBudget().toStringAsFixed(0),
    );
    _darkMode = StorageService.instance.getDarkMode();
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _saveBudget() async {
    final value = double.tryParse(_budgetController.text.trim());
    if (value == null) return;
    await StorageService.instance.saveMonthlyBudget(value);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Monthly budget saved locally.')),
    );
  }

  Future<void> _logout() async {
    await StorageService.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Center(child: PandaLogo(size: 86)),
            const SizedBox(height: 16),
            Center(
              child: Text(widget.username, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 4),
            const Center(
              child: Text('Local profile', style: TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _budgetController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Monthly budget',
                      hintText: '15000',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveBudget,
                      child: const Text('Save budget'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Monochrome mode'),
                    subtitle: const Text('Kept on for the black-and-white panda look.'),
                    value: _darkMode,
                    onChanged: (value) async {
                      setState(() => _darkMode = value);
                      await StorageService.instance.saveDarkMode(value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white24),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('About', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text('This app stores everything on-device using local preferences.'),
                  SizedBox(height: 8),
                  Text('No account sync, no backend, no internet required for core usage.'),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: _logout,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white24),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
