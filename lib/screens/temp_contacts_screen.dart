import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../services/temp_contact_store.dart';
import '../services/whatsapp_service.dart';
import '../widgets/utils.dart';

enum TempFilter { all, active, expiringSoon, hour1, hour8, day1, day2, week1 }

class TempContactsScreen extends StatefulWidget {
  const TempContactsScreen({super.key});

  @override
  State<TempContactsScreen> createState() => _TempContactsScreenState();
}

class _TempContactsScreenState extends State<TempContactsScreen> {
  TempFilter _filter = TempFilter.active;
  final _fmt = DateFormat('MMM d, h:mm a');

  List<TempContact> _applyFilter(List<TempContact> list) {
    final now = DateTime.now();
    switch (_filter) {
      case TempFilter.all:
        return TempContactStore.all(includeExpired: true);
      case TempFilter.active:
        return list;
      case TempFilter.expiringSoon:
        return list.where((e) => e.timeLeft.inHours <= 6).toList();
      case TempFilter.hour1:
        return list.where((e) => e.expiresAt.isBefore(now.add(const Duration(hours: 1)))).toList();
      case TempFilter.hour8:
        return list.where((e) => e.expiresAt.isBefore(now.add(const Duration(hours: 8)))).toList();
      case TempFilter.day1:
        return list.where((e) => e.expiresAt.isBefore(now.add(const Duration(days: 1)))).toList();
      case TempFilter.day2:
        return list.where((e) => e.expiresAt.isBefore(now.add(const Duration(days: 2)))).toList();
      case TempFilter.week1:
        return list.where((e) => e.expiresAt.isBefore(now.add(const Duration(days: 7)))).toList();
    }
  }

  Future<void> _purge() async {
    await TempContactStore.purgeExpired();
    setState(() {});
  }

  Future<void> _extend(String number, Duration extra) async {
    await TempContactStore.extend(number, extra);
    setState(() {});
  }

  Future<void> _delete(String number) async {
    await TempContactStore.remove(number);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final allActive = TempContactStore.all();
    final list = _applyFilter(allActive);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Temporary Contacts'),
        actions: [
          IconButton(
            tooltip: 'Purge expired',
            onPressed: _purge,
            icon: const Icon(Icons.cleaning_services_outlined),
          ),
        ],
      ),
      body: list.isEmpty
          ? const Center(child: Text('No temporary contacts found'))
          : ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Wrap(
            spacing: 8,
            children: [
              _chip('Active', TempFilter.active),
              _chip('All', TempFilter.all),
              _chip('Soon (≤6h)', TempFilter.expiringSoon),
              _chip('≤1h', TempFilter.hour1),
              _chip('≤8h', TempFilter.hour8),
              _chip('≤1d', TempFilter.day1),
              _chip('≤2d', TempFilter.day2),
              _chip('≤1w', TempFilter.week1),
            ],
          ),
          const SizedBox(height: 8),
          ...list.map((e) => Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.teal.shade100,
                child: Text(
                  (e.name.isNotEmpty ? e.name[0] : '#').toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(e.name),
              subtitle: Text(
                '${e.number}\nExpires: ${_fmt.format(e.expiresAt)}  (in ${_humanize(e.timeLeft)})',
              ),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  switch (v) {
                    case 'wa':
                      final ok = await WhatsAppService.openChat(e.number);
                      if (!ok && mounted) showSnack(context, 'WhatsApp open nahi hua');
                      break;
                    case 'copy':
                      await Clipboard.setData(ClipboardData(text: e.number));
                      if (!mounted) return;
                      showSnack(context, 'Number copied');
                      break;
                    case 'ext8h':
                      await _extend(e.number, const Duration(hours: 8));
                      break;
                    case 'ext1d':
                      await _extend(e.number, const Duration(days: 1));
                      break;
                    case 'ext1w':
                      await _extend(e.number, const Duration(days: 7));
                      break;
                    case 'delete':
                      await _delete(e.number);
                      break;
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'wa', child: Text('Open in WhatsApp')),
                  PopupMenuItem(value: 'copy', child: Text('Copy number')),
                  PopupMenuDivider(),
                  PopupMenuItem(value: 'ext8h', child: Text('Extend +8h')),
                  PopupMenuItem(value: 'ext1d', child: Text('Extend +1d')),
                  PopupMenuItem(value: 'ext1w', child: Text('Extend +1w')),
                  PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
          )),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add'),
        onPressed: () async {
          String name = '';
          String number = '';
          int ttlHrs = 8;
          await showDialog(
            context: context,
            builder: (ctx) => StatefulBuilder(
              builder: (ctx, setLocal) => AlertDialog(
                title: const Text('Add Temporary Contact'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(decoration: const InputDecoration(labelText: 'Name'), onChanged: (v) => name = v),
                    TextField(
                      decoration: const InputDecoration(labelText: 'Number'),
                      keyboardType: TextInputType.phone,
                      onChanged: (v) => number = v,
                    ),
                    const SizedBox(height: 8),
                    DropdownButton<int>(
                      value: ttlHrs,
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('1 Hour')),
                        DropdownMenuItem(value: 8, child: Text('8 Hours')),
                        DropdownMenuItem(value: 24, child: Text('1 Day')),
                        DropdownMenuItem(value: 48, child: Text('2 Days')),
                        DropdownMenuItem(value: 168, child: Text('1 Week')),
                      ],
                      onChanged: (v) => setLocal(() => ttlHrs = v ?? ttlHrs),
                    ),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                  ElevatedButton(
                    onPressed: () async {
                      if (number.trim().isEmpty) return;
                      await TempContactStore.add(name: name, number: number, ttl: Duration(hours: ttlHrs));
                      if (mounted) setState(() {});
                      if (mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _humanize(Duration d) {
    if (d.isNegative) return 'expired';
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}h';
    return '${d.inDays}d';
  }

  Widget _chip(String label, TempFilter f) {
    final selected = _filter == f;
    return ChoiceChip(
      selected: selected,
      label: Text(label),
      onSelected: (_) => setState(() => _filter = f),
    );
  }
}
