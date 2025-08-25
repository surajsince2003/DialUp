import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'screens/bottomNavScreen.dart';

import 'services/temp_contact_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TempContactStore.init(); // init storage + migrate + purge expired
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DialUp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
      ),
      // routes: {
      //   '/temp-contacts': (_) => const TempContactsScreen(),
      // },
      home: const PermissionGate(),
    );
  }
}
// --- PermissionGate (drop-in) ---
class PermissionGate extends StatefulWidget {
  const PermissionGate({super.key});

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends State<PermissionGate> with WidgetsBindingObserver {
  bool _allGranted = false;
  bool _dialogOpen = false;
  bool _initialized = false;

  // Track user denials and whether to show the blocked UI
  int _deniedCount = 0;
  bool _showBlockedUI = false;

  static const List<Permission> _requiredPerms = <Permission>[
    Permission.contacts,
    Permission.phone,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(_checkAndRequestPermissions);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Only re-check automatically if we're not on the blocked UI
      if (!_showBlockedUI) {
        _checkAndRequestPermissions();
      }
    }
  }

  Future<void> _checkAndRequestPermissions() async {
    // If user explicitly chose to block, don't auto-prompt
    if (_showBlockedUI) {
      setState(() {
        _initialized = true;
      });
      return;
    }

    // 1) Get current statuses
    final currentStatuses = await Future.wait(_requiredPerms.map((p) => p.status));

    // 2) Collect those we can still request (not granted, not permanently denied/restricted)
    final toRequest = <Permission>[];
    for (int i = 0; i < _requiredPerms.length; i++) {
      final st = currentStatuses[i];
      if (!st.isGranted && !st.isPermanentlyDenied && !st.isRestricted) {
        toRequest.add(_requiredPerms[i]);
      }
    }

    // 3) Request the remaining (if any)
    if (toRequest.isNotEmpty) {
      final results = await toRequest.request();
      // Count a denial as a “deny event”
      for (final p in toRequest) {
        final r = results[p];
        if (r != null && (r.isDenied || r.isRestricted)) {
          _deniedCount += 1;
        }
      }
    }

    // 4) Re-evaluate
    final statuses = await Future.wait(_requiredPerms.map((p) => p.status));
    final allGranted = statuses.every((s) => s.isGranted);
    final anyPermanentlyDenied = statuses.any((s) => s.isPermanentlyDenied);

    if (!mounted) return;

    _allGranted = allGranted;
    _initialized = true;

    // If we’re done (granted), just render the app
    if (allGranted) {
      setState(() {
        _showBlockedUI = false;
      });
      return;
    }

    // If not granted:
    // - If permanently denied OR denied >= 2 times: show Settings-only dialog
    // - Else: show Allow/Deny dialog 1st time
    if (!_dialogOpen) {
      final forceSettings = anyPermanentlyDenied || _deniedCount >= 2;
      _dialogOpen = true;
      await _showPermissionDialog(forceSettings: forceSettings);
      _dialogOpen = false;
    }

    // After dialog, if still not granted, land on blocked UI
    if (!allGranted) {
      setState(() {
        _showBlockedUI = true;
      });
    } else {
      setState(() {
        _showBlockedUI = false;
      });
    }
  }

  Future<void> _showPermissionDialog({required bool forceSettings}) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Permissions Required'),
        content: Text(
          forceSettings
              ? 'You have denied permissions multiple times or permanently. Please enable them in Settings to continue.'
              : 'This app needs Contacts and Phone permissions to work properly.',
        ),
        actions: [
          if (!forceSettings)
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                // Retry asking OS prompt again
                await _checkAndRequestPermissions();
              },
              child: const Text('Allow'),
            ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
          TextButton(
            onPressed: () {
              // User chose to stay without granting – show blocked UI
              Navigator.of(context).pop();
              setState(() {
                _showBlockedUI = true;
              });
            },
            child: const Text('Deny'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Still booting
    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Granted → go to app
    if (_allGranted) {
      return const Bottomnavscreen();
    }

    // Not granted → show a clean blocked screen (not a spinner)
    return _BlockedPermissionsScreen(
      onTryAgain: () async {
        setState(() {
          _showBlockedUI = false; // allow auto-check again
        });
        await _checkAndRequestPermissions();
      },
      onOpenSettings: () => openAppSettings(),
    );
  }
}

/// Simple static UI when the user denied.
/// Explains why, and gives two actions: Try Again / Open Settings.
class _BlockedPermissionsScreen extends StatelessWidget {
  final Future<void> Function() onTryAgain;
  final Future<void> Function() onOpenSettings;

  const _BlockedPermissionsScreen({
    required this.onTryAgain,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_person_rounded, size: 64, color: Color(0xFF6F63FF)),
                  const SizedBox(height: 16),
                  Text(
                    'Permissions Needed',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'DialUp needs Contacts and Phone access to show recent calls and start chats. You can enable them now or try again.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: onTryAgain,
                        child: const Text('Try Again'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: onOpenSettings,
                        child: const Text('Open Settings'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
