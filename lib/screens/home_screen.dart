import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'login_screen.dart';
import 'new_passport_screen.dart';
import 'passport_renewal_screen.dart';
import 'settings_screen.dart';
import 'track_request_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _email = '';

  @override
  void initState() {
    super.initState();
    ApiService.instance.currentSession().then((s) {
      if (mounted && s != null) setState(() => _email = s.email);
    });
  }

  void _open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Do you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ApiService.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _payment() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الدفع'),
        content: const Text(
          'Use the reference number of your request (see "متابعة طلبك") '
          'to pay the passport fees.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _open(const TrackRequestScreen());
            },
            child: const Text('Show my requests'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = <_HomeItem>[
      _HomeItem('تجديد جواز', Icons.autorenew,
          () => _open(const PassportRenewalScreen())),
      _HomeItem(
          'جواز جديد', Icons.person_add, () => _open(const NewPassportScreen())),
      _HomeItem('متابعة طلبك', Icons.track_changes,
          () => _open(const TrackRequestScreen())),
      _HomeItem('الدفع', Icons.payment, _payment),
      _HomeItem('الضبط', Icons.settings, () => _open(const SettingsScreen())),
      _HomeItem('خروج', Icons.exit_to_app, _logout),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('PASSPORT')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: const Text(
                'PASSPORT',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),
              accountEmail: Text(_email),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.person, size: 40),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                _open(const SettingsScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Log out'),
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
          ],
        ),
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(24),
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: [
          for (final item in items)
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: item.onTap,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.icon,
                          size: 64,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 8),
                      Text(item.title, style: const TextStyle(fontSize: 17)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HomeItem {
  const _HomeItem(this.title, this.icon, this.onTap);
  final String title;
  final IconData icon;
  final VoidCallback onTap;
}
