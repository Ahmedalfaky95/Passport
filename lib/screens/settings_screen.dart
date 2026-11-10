import 'package:flutter/material.dart';

import '../config/app_config.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _offers = true;
  bool _accountActivity = false;

  void _comingSoon(String title) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: const Text('This option is not available yet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 4),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    const options = [
      'Change password',
      'Content settings',
      'Language',
      'Social',
      'Privacy and security',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _sectionTitle(Icons.person, 'Account'),
          const Divider(thickness: 2),
          for (final o in options)
            ListTile(
              title: Text(o),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _comingSoon(o),
            ),
          _sectionTitle(Icons.notifications, 'Notifications'),
          const Divider(thickness: 2),
          SwitchListTile(
            title: const Text('Notifications'),
            value: _notifications,
            onChanged: (v) => setState(() => _notifications = v),
          ),
          SwitchListTile(
            title: const Text('Offers'),
            value: _offers,
            onChanged: (v) => setState(() => _offers = v),
          ),
          SwitchListTile(
            title: const Text('Account activity'),
            value: _accountActivity,
            onChanged: (v) => setState(() => _accountActivity = v),
          ),
          _sectionTitle(Icons.info_outline, 'About'),
          const Divider(thickness: 2),
          ListTile(
            title: const Text('Backend'),
            subtitle: Text(AppConfig.useMockApi
                ? 'Demo mode (data stored on this device)'
                : AppConfig.apiBaseUrl),
          ),
        ],
      ),
    );
  }
}
