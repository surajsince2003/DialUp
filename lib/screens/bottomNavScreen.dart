// lib/screens/bottomNavScreen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'contacts_screen.dart';
import 'dialer_screen.dart';
import 'home_screen.dart';

class Bottomnavscreen extends StatefulWidget {
  const Bottomnavscreen({super.key});

  @override
  State<Bottomnavscreen> createState() => _BottomnavscreenState();
}

class _BottomnavscreenState extends State<Bottomnavscreen> {
  int _index = 0;

  final _pages = const [
    DialerScreen(),
    RecentCalls(),
    ContactsScreen(),
  ];

  int _pressing = -1;

  void _goTo(int i) {
    if (i == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    // responsive sizes
    final barH = w < 360 ? 60.0 : (w < 420 ? 66.0 : 72.0);
    final iconSize = w < 360 ? 22.0 : 24.0;
    final labelMaxW = w < 360 ? 64.0 : 84.0;

    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),

      bottomNavigationBar: _LavenderBumpNavBar(
        height: barH,
        iconSize: iconSize,
        labelMaxWidth: labelMaxW,
        index: _index,
        pressing: _pressing,
        onChanged: _goTo,
        onPress: (i, down) => setState(() => _pressing = down ? i : -1),
        items: const [
          _NavItem(icon: Icons.dialpad_rounded, label: 'Dialer'),
          _NavItem(icon: Icons.history_rounded, label: 'Recents'),
          _NavItem(icon: Icons.contacts_rounded, label: 'Contacts'),
        ],
      ),
    );
  }
}

/* ---------- Palette ---------- */
class _Lav {
  static const white = Colors.white;
  static const border = Color(0xFFE6E2FF);
  static const shadow = Color(0x15000000);

  static const lavender = Color(0xFF9B8CFF);
  static const deepLavender = Color(0xFF6F63FF);

  static const pill = Color(0xFFF2EDFF);
  static const icon = Color(0xFF232323);
  static const active = deepLavender;
}

/* ---------- Model ---------- */
class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

/* ---------- Bar with top bar indicators ---------- */
class _LavenderBumpNavBar extends StatelessWidget {
  final List<_NavItem> items;
  final int index;
  final double height;
  final double iconSize;
  final double labelMaxWidth;
  final int pressing;

  final ValueChanged<int> onChanged;
  final void Function(int i, bool down) onPress;

  const _LavenderBumpNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    required this.onPress,
    required this.height,
    required this.iconSize,
    required this.labelMaxWidth,
    required this.pressing,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: bottomPad == 0 ? 10 : 0),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(0),
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: _Lav.white,

              borderRadius: BorderRadius.circular(0),
              border: Border.all(color: _Lav.border),
              boxShadow: const [
                BoxShadow(color: _Lav.shadow, blurRadius: 18, offset: Offset(0, 8)),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, c) {
                final slotW = c.maxWidth / items.length;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Top bar line indicators
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 360),
                      alignment: Alignment.topCenter,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(items.length, (i) {
                          final active = i == index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            width: slotW * 0.8,
                            height: 3,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              color: active
                                  ? _Lav.deepLavender
                                  : _Lav.lavender.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),

                    ),

                    // items row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(items.length, (i) {
                        final selected = i == index;
                        final down = i == pressing;

                        return _BumpItem(
                          width: slotW,
                          height: height,
                          item: items[i],
                          selected: selected,
                          down: down,
                          iconSize: iconSize,
                          labelMaxWidth: labelMaxWidth,
                          onTapDown: () => onPress(i, true),
                          onTapCancel: () => onPress(i, false),
                          onTapUp: () => onPress(i, false),
                          onTap: () => onChanged(i),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
          ),
        ),

    );
  }
}

/* ---------- Single item ---------- */
class _BumpItem extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  final bool down;
  final double width, height, iconSize, labelMaxWidth;
  final VoidCallback onTap, onTapDown, onTapUp, onTapCancel;

  const _BumpItem({
    super.key,
    required this.item,
    required this.selected,
    required this.down,
    required this.width,
    required this.height,
    required this.iconSize,
    required this.labelMaxWidth,
    required this.onTap,
    required this.onTapDown,
    required this.onTapUp,
    required this.onTapCancel,
  });

  @override
  Widget build(BuildContext context) {
    final scale = down ? .92 : 1.0;

    return SizedBox(
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => onTapDown(),
        onTapCancel: onTapCancel,
        onTapUp: (_) => onTapUp(),
        onTap: onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 120),
          scale: scale,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                size: iconSize,
                color: selected ? _Lav.active : _Lav.icon,
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: ConstrainedBox(
                  constraints:
                  BoxConstraints(maxWidth: selected ? labelMaxWidth : 0),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: selected ? 1 : 0,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Text(
                        item.label,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: const TextStyle(
                          color: _Lav.active,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
