import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/utils.dart';

class WhatsAppService {
  /// Open WhatsApp Chat
  static Future<bool> openChat(String phone, {String? message}) async {
    final number = normalizePhone(phone);
    final uri = Uri.parse(
        "https://wa.me/$number${message != null && message.isNotEmpty ? "?text=${Uri.encodeComponent(message)}" : ""}"
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Try WhatsApp Voice Call (fallback to chat if call not supported)
  static Future<bool> call(String phone) async {
    final number = normalizePhone(phone);
    final uri = Uri.parse("whatsapp://send?phone=$number&call");
    final success = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!success) {
      return openChat(number); // fallback
    }
    return success;
  }

  /// With Snackbar feedback if call fails
  static Future<bool> callWithFeedback(BuildContext context, String phone) async {
    final number = normalizePhone(phone);
    final uri = Uri.parse("whatsapp://send?phone=$number&call");
    final success = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("WhatsApp call not supported, opening chat instead...")),
      );
      return openChat(number);
    }
    return success;
  }
}
