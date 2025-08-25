import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 👈 for haptic feedback

class DialPad extends StatelessWidget {
  final Function(String) onKeyTap;
  final VoidCallback onBackspace;
  final double keySize; // 👈 new property

  const DialPad({
    super.key,
    required this.onKeyTap,
    required this.onBackspace,
    this.keySize = 70, // 👈 default size
  });

  @override
  Widget build(BuildContext context) {
    final keys = [
      ['1', ''],
      ['2', 'ABC'],
      ['3', 'DEF'],
      ['4', 'GHI'],
      ['5', 'JKL'],
      ['6', 'MNO'],
      ['7', 'PQRS'],
      ['8', 'TUV'],
      ['9', 'WXYZ'],
      ['*', ''],
      ['0', '+'],
      ['#', ''],
    ];

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(28),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 25,
      ),
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index][0];
        final sub = keys[index][1];
        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact(); // 👈 Add haptic vibration
            onKeyTap(key);
          },
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade200,
            ),
            width: keySize,
            height: keySize,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  key,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                if (sub.isNotEmpty)
                  Text(
                    sub,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
