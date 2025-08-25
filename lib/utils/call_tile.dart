import 'package:flutter/material.dart';

class CallTile extends StatelessWidget {
  final String number;
  final String? name;

  final VoidCallback onWhatsApp;


  const CallTile({
    super.key,
    required this.number,
    this.name,

    required this.onWhatsApp,

  });

  @override
  Widget build(BuildContext context) {
    final title = (name != null && name!.isNotEmpty) ? name! : number;
    final subtitle = (name != null && name!.isNotEmpty) ? number : null;

    return ListTile(

        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: IconButton(tooltip: 'WA', onPressed: onWhatsApp, icon: const Icon(Icons.chat)),
        // trailing: Wrap(
        //   spacing: 4,
        //   children: [
        //     IconButton(tooltip: 'Fill', onPressed: onFill, icon: const Icon(Icons.input)),
        //
        //     IconButton(tooltip: 'WA Call', onPressed: onWhatsAppCall, icon: const Icon(Icons.call)),
        //     IconButton(tooltip: 'SMS', onPressed: onSMS, icon: const Icon(Icons.sms)),
        //     IconButton(tooltip: 'Call', onPressed: onCall, icon: const Icon(Icons.phone)),
        //   ],
        // ),

    );
  }
}
