import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/whatsapp_service.dart';
import '../services/temp_contact_store.dart';
import '../widgets/dialpad.dart';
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



class DialerScreen extends StatefulWidget {
  const DialerScreen({super.key});

  @override
  State<DialerScreen> createState() => _DialerScreenState();
}

class _DialerScreenState extends State<DialerScreen> {
  String _phone = "";
  final box = GetStorage();

  // Quick message chips
  final List<String> _suggestions = const [
    "Hello 👋",
    "Hello, who is this? I just got a call from this number 📞",
    "Where is your location? 📍",
    "Please call me when you are free 📞",
    "Can you send the quotation? 💰",
    "I want to place an order ✅",
    "I’ll call you later 📞",
    "Where are you? ❓",
  ];

  // Actions
  void _onKeyTap(String val) => setState(() => _phone += val);

  void _onBackspace() {
    if (_phone.isNotEmpty) {
      setState(() => _phone = _phone.substring(0, _phone.length - 1));
    }
  }

  void _onClearAll() {
    setState(() => _phone = "");
    showSnack(context, "Number cleared");
  }

  Future<void> _copyNumber() async {
    if (_phone.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _phone));
    HapticFeedback.selectionClick();
    showSnack(context, "Number copied");
  }

  Future<void> _pasteNumber() async {
    final data = await Clipboard.getData("text/plain");
    final txt = data?.text ?? "";
    if (txt.isEmpty) return;
    setState(() => _phone += txt);
    HapticFeedback.lightImpact();
    showSnack(context, "Number pasted");
  }

  Future<void> _saveTemporaryContact() async {
    if (_phone.isEmpty) {
      showSnack(context, "Enter a number first");
      return;
    }

    String name = '';
    int expiryHours = 8; // default 8 hours

    final nameCtrl = TextEditingController(text: name);
    final numCtrl  = TextEditingController(text: _phone);

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            final expiry = DateTime.now().add(Duration(hours: expiryHours));
            final expiryStr =
                "${expiry.year.toString().padLeft(4, '0')}-"
                "${expiry.month.toString().padLeft(2, '0')}-"
                "${expiry.day.toString().padLeft(2, '0')}  "
                "${expiry.hour.toString().padLeft(2, '0')}:"
                "${expiry.minute.toString().padLeft(2, '0')}";

            return Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              backgroundColor: Colors.transparent,
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                tween: Tween(begin: 0.96, end: 1),
                builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 3D card
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(color: Color(0x1F000000), blurRadius: 24, offset: Offset(0, 16)),
                          BoxShadow(color: Color(0x10FFFFFF), blurRadius: 12, offset: Offset(-4, -4), spreadRadius: 1),
                        ],
                        border: Border.all(color: const Color(0xFFEFEFF4)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Fields
                          const SizedBox(height: 8),
                          _NeumorphicField(
                            label: 'Name',
                            icon: Icons.person_outline_rounded,
                            controller: nameCtrl,
                            onChanged: (v) => name = v,
                          ),
                          const SizedBox(height: 12),
                          _NeumorphicField(
                            label: 'Number',
                            icon: Icons.call_outlined,
                            controller: numCtrl,
                            keyboardType: TextInputType.phone,
                            onChanged: (v) {/* keep local, we’ll read controller on save */},
                          ),
                          const SizedBox(height: 16),

                          // TTL chips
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
                                  selected: expiryHours == h,
                                  label: h == 1 ? '1h' : (h == 8 ? '8h' : (h == 24 ? '1d' : (h == 48 ? '2d' : '1w'))),
                                  onTap: () => setLocal(() => expiryHours = h),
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

                          // actions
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
                                    final finalName = nameCtrl.text.trim().isEmpty ? 'Unknown' : nameCtrl.text.trim();
                                    final finalNumber = numCtrl.text.trim();
                                    if (finalNumber.isEmpty) return;

                                    await TempContactStore.add(
                                      name: finalName,
                                      number: finalNumber,
                                      ttl: Duration(hours: expiryHours),
                                    );
                                    if (mounted) showSnack(context, "Contact saved temporarily");
                                    if (mounted) Navigator.pop(ctx);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // glassy header band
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
                            colors: [Color(0x889B8CFF), Color(0x556F63FF)],
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 8)),
                          ],
                          border: Border.all(color: const Color(0x449B8CFF)),
                        ),
                        child: const Center(
                          child: Text(
                            'Save Temporary Contact',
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
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final textTheme = GoogleFonts.interTextTheme(Theme.of(context).textTheme);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header (aligned with other screens)
            _HeaderBar(
              title: 'Dialer',
              textTheme: textTheme,
              onSave: _saveTemporaryContact,
            ),

            // Quick message chips (fixed height; NO Expanded → fixes alignment)
            if (_phone.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: _suggestions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final msg = _suggestions[index];
                    return ActionChip(
                      label: Text(msg),
                      backgroundColor: Colors.blue.shade50,
                      onPressed: () async {
                        HapticFeedback.selectionClick();
                        final ok = await WhatsAppService.openChat(_phone, message: msg);
                        if (!ok && mounted) showSnack(context, "WhatsApp open nahi hua");
                      },
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Number display row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _copyNumber,
                      onLongPress: _pasteNumber,
                      child: Text(
                        _phone.isEmpty ? "Enter number" : _phone,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isTablet ? 48 : 32,
                          fontWeight: FontWeight.bold,
                          color: _phone.isEmpty ? Colors.grey : Colors.black,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      _onBackspace();
                    },
                    onLongPress: () {
                      HapticFeedback.heavyImpact();
                      _onClearAll();
                    },
                    icon: const Icon(Icons.backspace),
                    color: Colors.grey.shade900,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Dial pad fills remaining space
            Expanded(
              child: DialPad(
                onKeyTap: _onKeyTap,
                onBackspace: _onBackspace,
              ),
            ),

            // Bottom actions (consistent spacing)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
              child: isTablet
                  ? GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.3,
                children: _buildActionButtons(context, isTablet: isTablet),
              )
                  : Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _buildActionButtons(context, isTablet: isTablet),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActionButtons(BuildContext context, {required bool isTablet}) {
    final double btnSize = isTablet ? 90 : 70;

    return [
      SizedBox(
        width: btnSize,
        height: btnSize,
        child: IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: Colors.green,
            shape: const CircleBorder(),
          ),
          onPressed: () async {
            HapticFeedback.selectionClick();
            final ok = await WhatsAppService.openChat(_phone);
            if (!ok && mounted) showSnack(context, "WhatsApp chat open nahi hua");
          },
          icon: const Icon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 26),
          tooltip: "WhatsApp Chat",
        ),
      ),
      // You can add more actions here later (e.g., phone call)
    ];
  }
}

/// Header identical style to your other screens (white, bold title, trailing action)
class _HeaderBar extends StatelessWidget {
  final String title;
  final TextTheme textTheme;
  final VoidCallback onSave;

  const _HeaderBar({
    required this.title,
    required this.textTheme,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 6),
      child: Row(
        children: [
          Text(
            title,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const Spacer(),
          Tooltip(
            message: 'Save Temporary Contact',
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onSave,
              child: Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(child: FaIcon(FontAwesomeIcons.add,size: 19,color:Color(0xFF9B8CFF),)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
