import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  const WhatsAppService._();

  static Future<void> sendInvite({
    required String phone,
    required String inviterName,
    required String inviteLink,
  }) async {
    final normalizedPhone = _normalizeWhatsAppPhone(phone);

    if (normalizedPhone.isEmpty) {
      throw const WhatsAppLaunchException('رقم الهاتف غير صحيح');
    }

    final message = _buildInviteMessage(
      inviterName: inviterName,
      inviteLink: inviteLink,
    );

    final uri = Uri.parse(
      'https://wa.me/$normalizedPhone?text=${Uri.encodeComponent(message)}',
    );

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched) {
      throw const WhatsAppLaunchException(
        'تعذر فتح تطبيق واتساب على الجهاز',
      );
    }
  }

  static String _normalizeWhatsAppPhone(String phone) {
    var cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');

    if (cleaned.startsWith('00')) {
      cleaned = cleaned.substring(2);
    }

    // السعودية
    if (cleaned.startsWith('966')) return cleaned;
    if (cleaned.startsWith('05') && cleaned.length == 10) {
      return '966${cleaned.substring(1)}';
    }
    if (cleaned.startsWith('5') && cleaned.length == 9) {
      return '966$cleaned';
    }

    // مصر
    if (cleaned.startsWith('20')) return cleaned;
    if (cleaned.startsWith('01') && cleaned.length == 11) {
      return '20${cleaned.substring(1)}';
    }

    return cleaned;
  }

  static String _buildInviteMessage({
    required String inviterName,
    required String inviteLink,
  }) {
    return '''
🚗✨ مرحباً

$inviterName يدعوك لتجربة خدمات
Hit Car Wash.

🎁 عند أول زيارة ستحصل على خصم 20%.

رابط الدعوة:
$inviteLink

نتطلع لخدمتك 🌹
''';
  }
}

class WhatsAppLaunchException implements Exception {
  const WhatsAppLaunchException(this.message);

  final String message;

  @override
  String toString() => message;
}