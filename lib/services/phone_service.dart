import 'package:url_launcher/url_launcher.dart';

import '../widgets/utils.dart';

class PhoneService {
  static Future<bool> dial(String phone) async {
    final number = normalizePhone(phone);
    final uri = Uri.parse('tel:$number');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
