import 'package:flutter/material.dart';

import '../widgets/constants.dart';


class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool dark = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            value: dark,
            title: const Text('Dark Mode (UI only demo)'),
            subtitle: const Text('Implement theme persistence later'),
            onChanged: (v) {
              setState(() => dark = v);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Dark mode toggle: $v (demo)')),
              );
            },
          ),
          const ListTile(
            title: Text('Default Country Code'),
            subtitle: Text(Defaults.defaultCountryCode),
          ),
        ],
      ),
    );
  }
}
