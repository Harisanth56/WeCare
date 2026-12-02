import 'package:url_launcher/url_launcher.dart';

/// Launches native SIM calls (`tel:`) and pre-filled WhatsApp messages (`wa.me`).
class ExternalLaunchService {
  const ExternalLaunchService({bool enableLaunch = true})
      : _enableLaunch = enableLaunch;

  final bool _enableLaunch;

  Future<bool> callPhone(String phoneNumber) async {
    final sanitized = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    if (sanitized.isEmpty) return false;
    if (!_enableLaunch) return true;
    final uri = Uri(scheme: 'tel', path: sanitized);
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }

  Future<bool> openWhatsApp({
    required String phoneNumber,
    required String message,
  }) async {
    final digits = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return false;
    if (!_enableLaunch) return true;
    final uri = Uri.https(
      'wa.me',
      '/$digits',
      {'text': message},
    );
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
