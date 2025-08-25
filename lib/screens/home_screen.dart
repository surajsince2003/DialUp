// lib/screens/recent_calls.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';

import '../services/whatsapp_service.dart';
import '../services/call_log_service.dart';
import '../widgets/utils.dart';
import 'package:call_log/call_log.dart' as calllog;

/// Lavender-forward palette to match Contacts UI.
class _Palette {
  static const lavender = Color(0xFF9B8CFF);
  static const deepLavender = Color(0xFF6F63FF);
  static const onLavender = Colors.white;
  static const textPrimary = Color(0xFF111827);
  static const textSecondary = Color(0xFF6B7280);
  static const cardBorder = Color(0xFFEAEAEA);
}

/// Compact title row (matches your Contacts-style header)
class _TitleBar extends StatelessWidget {
  final TextTheme textTheme;
  const _TitleBar({super.key, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 6),
      child: Row(
        children: [
          Text(
            'Recent Calls',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: _Palette.textPrimary,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class RecentCalls extends StatefulWidget {
  const RecentCalls({super.key});
  @override
  State<RecentCalls> createState() => _RecentCallsState();
}

class _RecentCallsState extends State<RecentCalls> {
  List<calllog.CallLogEntry> _calls = [];
  bool _loadingCalls = false;

  @override
  void initState() {
    super.initState();
    _refreshCalls();
    _initContacts();
  }

  Future<void> _initContacts() async {
    final granted = await FlutterContacts.requestPermission();
    if (!granted && mounted) {
      showSnack(context, 'Permission for contacts not granted');
    }
  }

  Future<void> _refreshCalls() async {
    if (!isAndroid) return;
    setState(() => _loadingCalls = true);
    final list = await CallLogService.fetchRecent();
    if (!mounted) return;
    setState(() {
      _calls = list;
      _loadingCalls = false;
    });
  }

  Future<void> _openWA(String number) async {
    final ok = await WhatsAppService.openChat(number);
    if (!ok && mounted) showSnack(context, 'WhatsApp open nahi hua');
  }

  Future<void> _copyNumber(String number) async {
    if (number.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: number));
    HapticFeedback.selectionClick();
    if (mounted) showSnack(context, 'Number copied');
  }

  Future<void> _deleteCallLogEntry(calllog.CallLogEntry entry) async {
    bool ok = false;
    try {
      ok = await CallLogService.deleteEntry(entry);
    } catch (_) {
      ok = false;
    }

    if (ok) {
      setState(() {
        _calls.removeWhere((e) =>
        (e.timestamp == entry.timestamp) &&
            ((e.number ?? '') == (entry.number ?? '')));
      });
      if (mounted) showSnack(context, 'Call log deleted');
    } else {
      if (mounted) {
        showSnack(context, 'Delete failed (permission or API not supported)');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.interTextTheme(Theme.of(context).textTheme);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _TitleBar(key: const ValueKey('title-bar'), textTheme: textTheme),

            Expanded(
              child: LiquidPullToRefresh(
                color: _Palette.lavender,
                backgroundColor: Colors.white,
                showChildOpacityTransition: false,
                animSpeedFactor: 1.0,
                onRefresh: _refreshCalls,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    if (_loadingCalls)
                      const Padding(
                        padding: EdgeInsets.only(top: 32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_calls.isEmpty)
                      _EmptyState(onTry: _refreshCalls)
                    else
                      ..._calls.take(30).map(
                            (e) => _CallCard(
                          entry: e,
                          buildAvatar: () => _buildCallerIcon(e),
                          onWA: () => _openWA(e.number ?? ''),
                          onCopy: () => _copyNumber(e.number ?? ''),
                          onDelete: () => _deleteCallLogEntry(e),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Widget> _buildCallerIcon(calllog.CallLogEntry e) async {
    final number = e.number ?? '';
    final name =
    (e.name != null && e.name!.trim().isNotEmpty) ? e.name : 'Unknown';

    try {
      final granted = await FlutterContacts.requestPermission();
      if (!granted) return _fallbackIcon(name as String?, number);

      final contacts = await FlutterContacts.getContacts(
        withThumbnail: true,
        withProperties: true,
      );

      final sanitizedCallLogNumber = number.replaceAll(RegExp(r'[^0-9+]'), '');
      final match = contacts.firstWhere(
            (c) => c.phones.any((p) {
          final contactNumber =
          p.number.replaceAll(RegExp(r'[^0-9+]'), '');
          return sanitizedCallLogNumber.endsWith(contactNumber) ||
              contactNumber.endsWith(sanitizedCallLogNumber);
        }),
        orElse: () => Contact(),
      );

      if (match.id != null &&
          match.thumbnail != null &&
          match.thumbnail!.isNotEmpty) {
        return CircleAvatar(backgroundImage: MemoryImage(match.thumbnail!));
      }

      return _fallbackIcon(name as String?, number);
    } catch (_) {
      return _fallbackIcon(name as String?, number);
    }
  }

  Widget _fallbackIcon(String? name, String number) {
    final display =
    (name != null && name.trim().isNotEmpty) ? name : 'Unknown';
    return CircleAvatar(
      backgroundColor: _Palette.deepLavender.withOpacity(.25),
      child: Text(
        display[0].toUpperCase(),
        style: const TextStyle(
          color: _Palette.textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Single call row with WhatsApp quick action + popup menu (WA, Copy, Delete)
class _CallCard extends StatelessWidget {
  final calllog.CallLogEntry entry;
  final Future<Widget> Function() buildAvatar;
  final VoidCallback onWA;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  const _CallCard({
    required this.entry,
    required this.buildAvatar,
    required this.onWA,
    required this.onCopy,
    required this.onDelete,
  });

  String get _title {
    final n = entry.name;
    return (n != null && n.trim().isNotEmpty) ? n : 'Unknown';
  }

  String get _sub => entry.number ?? '';

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: _Palette.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: ListTile(
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          leading: FutureBuilder<Widget>(
            future: buildAvatar(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const CircleAvatar(
                  backgroundColor: Color(0xFFE5E7EB),
                  child: SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              if (snap.hasError || !snap.hasData) {
                return const CircleAvatar(
                  backgroundColor: Color(0xFFE5E7EB),
                  child: Icon(Icons.phone_rounded,
                      color: _Palette.textPrimary),
                );
              }
              return snap.data!;
            },
          ),
          title: Text(
            _title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: _Palette.textPrimary,
            ),
          ),
          subtitle: Text(
            _sub,
            style: const TextStyle(color: _Palette.textSecondary),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Quick WA action
              _IconChip(
                icon: FontAwesomeIcons.whatsapp,
                tooltip: 'WhatsApp',
                bg: const Color(0xFFE8F5E9),
                fg: const Color(0xFF2E7D32),
                onTap: onWA,
              ),
              const SizedBox(width: 4),
              // Popup menu (⋮) — WA, Copy, Delete
              PopupMenuButton<String>(
                tooltip: 'More',
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                onSelected: (v) {
                  switch (v) {
                    case 'wa':
                      onWA();
                      break;
                    case 'copy':
                      onCopy();
                      break;
                    case 'delete':
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'wa',
                    child: ListTile(
                      leading: FaIcon(FontAwesomeIcons.whatsapp),
                      title: Text('Open in WhatsApp'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'copy',
                    child: ListTile(
                      leading: Icon(Icons.copy_rounded),
                      title: Text('Copy number'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: const Icon(Icons.delete_outline_rounded,
                          color: Colors.red),
                      title: const Text(
                        'Delete from Call Log',
                        style: TextStyle(color: Colors.red),
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
                icon: const Icon(Icons.more_vert_rounded,
                    color: _Palette.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small rounded icon-only button used next to the menu
class _IconChip extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  const _IconChip({
    required this.icon,
    required this.tooltip,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: fg, size: 20),
        ),
      ),
    );
  }
}

/// Pleasant empty state.
class _EmptyState extends StatelessWidget {
  final Future<void> Function() onTry;
  const _EmptyState({required this.onTry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 48),
      alignment: Alignment.topCenter,
      child: Column(
        children: [
          const Icon(Icons.history_rounded, size: 48, color: _Palette.textSecondary),
          const SizedBox(height: 12),
          const Text(
            'No recent calls found',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: _Palette.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pull to refresh or try again.',
            style: TextStyle(color: _Palette.textSecondary),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onTry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _Palette.deepLavender,
              side: const BorderSide(color: _Palette.lavender),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
