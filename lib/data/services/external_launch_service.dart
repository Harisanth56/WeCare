import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class DeviceContactMatch {
  const DeviceContactMatch({
    required this.name,
    required this.phone,
  });

  final String name;
  final String phone;
}

/// Launches native/direct SIM calls (`ACTION_CALL` / `tel:`), searches Android
/// phone contacts, and opens pre-filled WhatsApp messages (`wa.me`).
class ExternalLaunchService {
  const ExternalLaunchService({bool enableLaunch = true})
      : _enableLaunch = enableLaunch;

  final bool _enableLaunch;

  static const MethodChannel _assistantChannel =
      MethodChannel('com.example.wecare/assistant');

  /// Places a call. On Android, attempts direct calling via `Intent.ACTION_CALL`
  /// (no dialer tap needed once granted) and falls back cleanly to `tel:`.
  Future<bool> callPhone(String phoneNumber) async {
    final sanitized = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    if (sanitized.isEmpty) return false;
    if (!_enableLaunch) return true;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final ok = await _assistantChannel.invokeMethod<bool>(
          'directCall',
          {'phoneNumber': sanitized},
        );
        if (ok == true) return true;
      } catch (_) {
        // Fall through to url_launcher `tel:` fallback.
      }
    }

    final uri = Uri(scheme: 'tel', path: sanitized);
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }

  /// Searches the device's address book on Android for contacts matching [query].
  Future<List<DeviceContactMatch>> searchContacts(String query) async {
    if (!_enableLaunch) return const <DeviceContactMatch>[];
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const <DeviceContactMatch>[];
    }
    try {
      final raw = await _assistantChannel.invokeMethod<List<dynamic>>(
        'searchContacts',
        {'query': query.trim()},
      );
      if (raw == null) return const <DeviceContactMatch>[];
      return raw
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (m) => DeviceContactMatch(
              name: (m['name'] ?? '').toString().trim(),
              phone: (m['phone'] ?? '').toString().trim(),
            ),
          )
          .where((c) => c.name.isNotEmpty && c.phone.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const <DeviceContactMatch>[];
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
