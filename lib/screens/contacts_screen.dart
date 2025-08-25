// lib/screens/contacts_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import '../services/temp_contact_store.dart';
import '../services/whatsapp_service.dart';
import '../widgets/utils.dart';



class _NeumorphicField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  const _NeumorphicField({
    required this.label,
    required this.icon,
    required this.controller,
    this.keyboardType,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8FC),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x15FFFFFF),
            offset: Offset(-2, -2),
            blurRadius: 6,
          ),
          BoxShadow(
            color: Color(0x14000000),
            offset: Offset(3, 3),
            blurRadius: 8,
          ),
        ],
        border: Border.all(color: const Color(0xFFE9E9F1)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Icon(icon, color: const Color(0xFF6B7280)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: label,
                border: InputBorder.none,
                isCollapsed: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
  }
}

class _NeumorphicChip extends StatelessWidget {
  final bool selected;
  final String label;
  final VoidCallback onTap;

  const _NeumorphicChip({
    required this.selected,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFF9B8CFF) : const Color(0xFFF5F5FB);
    final fg = selected ? Colors.white : const Color(0xFF4B5563);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          boxShadow: selected
              ? const [
            BoxShadow(
              color: Color(0x339B8CFF),
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ]
              : const [
            BoxShadow(
              color: Color(0x12FFFFFF),
              offset: Offset(-2, -2),
              blurRadius: 6,
            ),
            BoxShadow(
              color: Color(0x11000000),
              offset: Offset(2, 2),
              blurRadius: 8,
            ),
          ],
          border: Border.all(
            color: selected ? const Color(0xFF6F63FF) : const Color(0xFFE9E9F1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w700,
            letterSpacing: .2,
          ),
        ),
      ),
    );
  }
}

class _SoftButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _SoftButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        foregroundColor: const Color(0xFF4B5563),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: const Color(0xFFF4F4FA),
      ),
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _Primary3DButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _Primary3DButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  State<_Primary3DButton> createState() => _Primary3DButtonState();
}

class _Primary3DButtonState extends State<_Primary3DButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF9B8CFF), Color(0xFF6F63FF)],
          ),
          boxShadow: _down
              ? const [
            BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 3)),
          ]
              : const [
            BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 10)),
            BoxShadow(color: Color(0x229B8CFF), blurRadius: 20, offset: Offset(0, 8)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              widget.label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: .2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});
  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

/// Palette
class _Palette {
  static const lavender = Color(0xFF9B8CFF);
  static const deepLavender = Color(0xFF6F63FF);
  static const mint = Color(0xFFEFFCF8);
  static const mintEdge = Color(0xFFDDF6F0);
  static const onLavender = Colors.white;
  static const textPrimary = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF6B7280);
  static const cardBorder = Color(0xFFEAEAEA);




}

class _ContactsScreenState extends State<ContactsScreen> {
  List<Contact> _deviceContacts = [];
  List<TempContact> _tempContacts = [];



  // search state
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _searchOpen = false;

  @override
  void initState() {
    super.initState();
    _loadContacts();
    _reloadTempContacts();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _reloadTempContacts() async {
    await TempContactStore.purgeExpired();
    if (!mounted) return;
    setState(() => _tempContacts = TempContactStore.all());
  }

  Future<void> _loadContacts() async {
    if (await FlutterContacts.requestPermission()) {
      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withThumbnail: true,
      );
      if (!mounted) return;
      setState(() => _deviceContacts = contacts);
    }
  }

  Future<void> _openWA(String number) async {
    final ok = await WhatsAppService.openChat(number);
    if (!ok && mounted) showSnack(context, "WhatsApp open nahi hua");
  }

  Future<void> _confirmAndDeleteTemp(TempContact c) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete temporary contact?'),
        content: Text('“${c.name} – ${c.number}” will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await TempContactStore.remove(c.number);
      if (!mounted) return;
      setState(() => _tempContacts = TempContactStore.all());
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Temporary contact deleted')),
        );
      });
    }
  }

  // helpers
  Widget _avatarFromContact(Contact c) {
    if (c.thumbnail != null && c.thumbnail!.isNotEmpty) {
      return CircleAvatar(backgroundImage: MemoryImage(c.thumbnail!));
    }
    final name = (c.displayName.isNotEmpty ? c.displayName : "No Name").trim();
    final ch = name.isEmpty ? "?" : name.characters.first.toUpperCase();
    final bg = _pastelFor(name);
    return CircleAvatar(
      backgroundColor: bg,
      child: Text(ch, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }

  Color _pastelFor(String seed) {
    final h = seed.hashCode;
    final hue = (h % 360).toDouble();
    final hsv = HSVColor.fromAHSV(1, hue, 0.35, 0.85);
    return hsv.toColor();
  }

  String _left(Duration d) {
    if (d.isNegative) return 'expired';
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}h';
    return '${d.inDays}d';
  }

  List<Contact> _filteredContacts() {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _deviceContacts;
    return _deviceContacts.where((c) {
      final name = c.displayName.toLowerCase();
      final num = c.phones.isNotEmpty ? c.phones.first.number.toLowerCase() : '';
      return name.contains(q) || num.contains(q);
    }).toList();
  }

  void _toggleSearch() {
    setState(() => _searchOpen = !_searchOpen);
    if (_searchOpen) {
      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) _searchFocus.requestFocus();
      });
    } else {
      _searchCtrl.clear();
      _searchFocus.unfocus();
      setState(() {}); // refresh filter
    }
  }


  Future<void> _showSaveTempDialog({
    String initialName = 'Unknown',
    String initialNumber = '',
    int initialTtlHours = 8,
  }) async {
    String name = (initialName.trim().isEmpty) ? 'Unknown' : initialName.trim();
    String number = initialNumber;
    int ttlHrs = initialTtlHours;

    final nameCtrl = TextEditingController(text: name);
    final numCtrl  = TextEditingController(text: number);

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          // live preview of expiry timestamp
          final expiry = DateTime.now().add(Duration(hours: ttlHrs));
          final expiryStr =
              "${expiry.year.toString().padLeft(4, '0')}-"
              "${expiry.month.toString().padLeft(2, '0')}-"
              "${expiry.day.toString().padLeft(2, '0')}  "
              "${expiry.hour.toString().padLeft(2, '0')}:"
              "${expiry.minute.toString().padLeft(2, '0')}";

          return Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            backgroundColor: Colors.transparent, // glass header + 3D card
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              tween: Tween(begin: 0.96, end: 1),
              builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // 3D card base
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        // soft neumorphic shadows
                        BoxShadow(
                          color: Color(0x1F000000),
                          blurRadius: 24,
                          offset: Offset(0, 16),
                        ),
                        BoxShadow(
                          color: Color(0x10FFFFFF),
                          blurRadius: 12,
                          offset: Offset(-4, -4),
                          spreadRadius: 1,
                        ),
                      ],
                      border: Border.all(color: const Color(0xFFEFEFF4)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // fields
                        const SizedBox(height: 8),
                        _NeumorphicField(
                          label: 'Name',
                          icon: Icons.person_outline_rounded,
                          controller: nameCtrl,
                          onChanged: (v) => name = (v.trim().isEmpty) ? 'Unknown' : v.trim(),
                        ),
                        const SizedBox(height: 12),
                        _NeumorphicField(
                          label: 'Number',
                          icon: Icons.call_outlined,
                          controller: numCtrl,
                          keyboardType: TextInputType.phone,
                          onChanged: (v) => number = v,
                        ),
                        const SizedBox(height: 16),

                        // TTL picker (chips) + subtle 3D
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Expires in',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: const Color(0xFF6B7280),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final h in const [1, 8, 24, 48, 168])
                              _NeumorphicChip(
                                selected: ttlHrs == h,
                                label: h == 1
                                    ? '1h'
                                    : (h == 8
                                    ? '8h'
                                    : (h == 24
                                    ? '1d'
                                    : (h == 48 ? '2d' : '1w'))),
                                onTap: () => setLocal(() => ttlHrs = h),
                              ),
                          ],
                        ),

                        // expiry preview
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F7FB),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE9E9F1)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.hourglass_bottom_rounded, size: 18, color: Color(0xFF6F63FF)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Expires on  $expiryStr',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFF4B5563),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // actions (3D buttons)
                        Row(
                          children: [
                            Expanded(
                              child: _SoftButton(
                                label: 'Cancel',
                                onPressed: () => Navigator.pop(ctx),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _Primary3DButton(
                                icon: Icons.save_rounded,
                                label: 'Save',
                                onPressed: () async {
                                  if (number.trim().isEmpty) return;
                                  await TempContactStore.add(
                                    name: (name.trim().isEmpty) ? 'Unknown' : name.trim(),
                                    number: number,
                                    ttl: Duration(hours: ttlHrs),
                                  );
                                  if (mounted) showSnack(context, 'Temporary contact saved');
                                  if (mounted) Navigator.pop(ctx);
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Glassy header badge (floating)
                  Positioned(
                    left: 20,
                    right: 20,
                    top: -20,
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0x889B8CFF), // lavender (translucent)
                            Color(0x556F63FF),
                          ],
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 16,
                            offset: Offset(0, 8),
                          ),
                        ],
                        border: Border.all(color: const Color(0x449B8CFF)),
                      ),
                      child: const Center(
                        child: Text(
                          'Save as Temporary Contact',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: .3,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }





  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = GoogleFonts.interTextTheme(theme.textTheme);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white,Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ---------- HEADER: cross-fade between title row and FULL-WIDTH search ----------
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _searchOpen
                    ? _FullWidthSearchBar(
                  key: const ValueKey('search-open'),
                  controller: _searchCtrl,
                  focusNode: _searchFocus,
                  onChanged: (_) => setState(() {}),
                  onClose: _toggleSearch,
                )
                    : _TitleBar(
                  key: const ValueKey('title-bar'),
                  textTheme: textTheme,
                  onTapSearch: _toggleSearch,
                ),
              ),

              // ---------- LIST with LiquidPullToRefresh ----------
              Expanded(
                child: LiquidPullToRefresh(
                  animSpeedFactor: 1.0,
                  color: _Palette.lavender,
                  backgroundColor: Colors.white,
                  showChildOpacityTransition: false,
                  onRefresh: () async {
                    await _reloadTempContacts();
                    await _loadContacts();
                  },
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      // Temporary contacts
                      if (_tempContacts.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                          child: Text(
                            'Temporary Saved Numbers',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: _Palette.textPrimary,
                            ),
                          ),
                        ),
                        ..._tempContacts.map((c) {
                          return Dismissible(
                            key: ValueKey('temp-${c.number}-${c.expiresAt.toIso8601String()}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              color: Colors.red.shade400,
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            confirmDismiss: (_) async {
                              final yes = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Delete temporary contact?'),
                                  content: Text('“${c.name} – ${c.number}” will be removed.'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              return yes ?? false;
                            },
                            onDismissed: (_) async {
                              await TempContactStore.remove(c.number);
                              if (!mounted) return;
                              setState(() => _tempContacts = TempContactStore.all());
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Temporary contact deleted')),
                                );
                              });
                            },


                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Card(
                                  color: Colors.white,
                                  surfaceTintColor: Colors.white,
                                  elevation: 0,
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: const BorderSide(color: _Palette.cardBorder),
                                  ),

                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: _Palette.deepLavender.withOpacity(.12),
                                        child: Text(
                                          (c.name.isNotEmpty ? c.name[0].toUpperCase() : "?"),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: _Palette.deepLavender,
                                          ),
                                        ),
                                      ),
                                      title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      subtitle: Text(
                                        '${c.number}   •   expires in ${_left(c.timeLeft)}',
                                        style: const TextStyle(color: _Palette.textSecondary),
                                      ),
                                      trailing: Wrap(
                                        spacing: 8,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          // Container(
                                          //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          //   decoration: BoxDecoration(
                                          //     color: _Palette.lavender.withOpacity(.12),
                                          //     borderRadius: BorderRadius.circular(12),
                                          //   ),
                                          //   child: const Text(
                                          //     'Temp',
                                          //     style: TextStyle(
                                          //       color: _Palette.deepLavender,
                                          //       fontSize: 12,
                                          //       fontWeight: FontWeight.w700,
                                          //     ),
                                          //   ),
                                          // ),
                                          IconButton(
                                            tooltip: "WhatsApp",
                                            icon: const  FaIcon(FontAwesomeIcons.whatsapp, color: Colors.green),
                                            onPressed: () => _openWA(c.number),
                                          ),
                                          IconButton(
                                            tooltip: "Delete",
                                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                                            onPressed: () => _confirmAndDeleteTemp(c),
                                          ),
                                        ],
                                      ),
                                    ),

                                ),
                              ),


                          );
                        }),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Divider(height: 24),
                        ),
                      ],

                      // Device contacts header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                        child: Text(
                          'Phone Contacts',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: _Palette.textPrimary,
                          ),
                        ),
                      ),

                      // Device contacts (filtered). TRAILING = WhatsApp chat icon.
                      ..._filteredContacts().map((c) {
                        final number = c.phones.isNotEmpty ? c.phones.first.number : null;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Card(
                            color: Colors.white,
                            surfaceTintColor: Colors.white,
                            elevation: 0,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: const BorderSide(color: _Palette.cardBorder),
                            ),
                            child: ListTile(
                              leading: _avatarFromContact(c),
                              title: Text(
                                c.displayName.isNotEmpty ? c.displayName : "No Name",
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                number ?? "No number",
                                style: const TextStyle(color: _Palette.textSecondary),
                              ),
                              trailing: (number == null || number.isEmpty)
                                  ? null
                                  : IconButton(
                                tooltip: "WhatsApp",
                                icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.green),
                                onPressed: () => _openWA(number),
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),


      floatingActionButton: FloatingActionButton(
        shape: const StadiumBorder(),
        backgroundColor: _Palette.lavender,
        foregroundColor: _Palette.onLavender,
        onPressed: () => _showSaveTempDialog(
          initialName: 'Unknown',
          initialNumber: '',
          initialTtlHours: 8,
        ),
 child: Icon(Icons.person_add_alt_1_rounded),
      ),
    );
  }
}

/// Compact title row with a lavender search button
class _TitleBar extends StatelessWidget {
  final TextTheme textTheme;
  final VoidCallback onTapSearch;
  const _TitleBar({
    super.key,
    required this.textTheme,
    required this.onTapSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 6),
      child: Row(
        children: [
          Text(
            'Contacts',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: _Palette.textPrimary,
            ),
          ),
          const Spacer(),
          _SearchIconButton(onTap: onTapSearch),
        ],
      ),
    );
  }
}

/// Full width animated search bar (replaces title row)
class _FullWidthSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;

  const _FullWidthSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 6),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            const Icon(Icons.search, color: _Palette.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                focusNode: focusNode,
                controller: controller,
                onChanged: onChanged,
                decoration: const InputDecoration(
                  hintText: 'Search contacts',
                  border: InputBorder.none,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close_rounded, color: _Palette.textSecondary),
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}

/// animated lavender search button (icon only ➜ opens full-width bar)
class _SearchIconButton extends StatefulWidget {
  final VoidCallback onTap;
  const _SearchIconButton({required this.onTap, super.key});

  @override
  State<_SearchIconButton> createState() => _SearchIconButtonState();
}

class _SearchIconButtonState extends State<_SearchIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
  late final Animation<double> _twist =
  Tween(begin: 0.0, end: pi / 8).chain(CurveTween(curve: Curves.easeOut)).animate(_c);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _c
          ..forward(from: 0)
          ..reverse();
        widget.onTap();
      },
      child: AnimatedBuilder(
        animation: _twist,
        builder: (_, child) => Transform.rotate(angle: _twist.value, child: child),
        child: Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: _Palette.lavender,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: _Palette.lavender.withOpacity(.35),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.search_rounded, color: _Palette.onLavender),
        ),
      ),
    );
  }
}
