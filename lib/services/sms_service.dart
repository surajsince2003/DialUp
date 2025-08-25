import 'package:url_launcher/url_launcher.dart';

import '../widgets/utils.dart';


class SmsService {
  static Future<bool> send(String phone, {String? message}) async {
    final number = normalizePhone(phone);
    final hasMsg = message != null && message.isNotEmpty;
    final uri = Uri.parse('sms:$number${hasMsg ? '?body=${Uri.encodeComponent(message!)}' : ''}');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
