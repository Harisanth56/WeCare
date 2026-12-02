import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Optional Supabase cloud backend connector ($0 Free Tier).
///
/// Activated automatically when `SUPABASE_URL` and `SUPABASE_ANON_KEY` are
/// passed via `--dart-define` / `--dart-define-from-file=dart_defines.json`.
/// When omitted, the app runs seamlessly in interactive local-sync mode.
class SupabaseSyncService {
  SupabaseSyncService();

  static const String _supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://rnsjfovbkrjosnujfsky.supabase.co',
  );
  static const String _supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_aQaf3qG3s9BbFCz3Tzk78w_-WYRm1HE',
  );

  bool _initialized = false;

  bool get isConfigured =>
      _supabaseUrl.trim().isNotEmpty && _supabaseAnonKey.trim().isNotEmpty;

  bool get isConnected => _initialized;

  SupabaseClient? get client =>
      _initialized ? Supabase.instance.client : null;

  String? get currentUserEmail => client?.auth.currentUser?.email;

  Future<void> initializeIfConfigured() async {
    if (!isConfigured || _initialized) return;
    try {
      await Supabase.initialize(
        url: _supabaseUrl.trim(),
        publishableKey: _supabaseAnonKey.trim(),
      );
      _initialized = true;
    } catch (e) {
      debugPrint('Supabase initialization skipped: $e');
      _initialized = false;
    }
  }

  Future<String?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final c = client;
    if (c == null) return null;
    try {
      await c.auth.signInWithPassword(email: email.trim(), password: password);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    final c = client;
    if (c == null) return null;
    try {
      final res = await c.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName, 'role': role},
      );
      final user = res.user;
      if (user != null) {
        await c.from('profiles').upsert({
          'id': user.id,
          'full_name': fullName,
          'role': role,
          'rwa_verified': role != 'volunteer',
        });
      }
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signInWithQrOrOtpDemo() async {
    final c = client;
    if (c == null) return null;
    try {
      await c.auth.signInAnonymously();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    try {
      await client?.auth.signOut();
    } catch (_) {}
  }

  /// Pushes senior status & preferences to Supabase when online.
  /// Returns `null` on success, or an error description on failure.
  Future<String?> upsertSeniorStatus({
    required String seniorId,
    required Map<String, dynamic> fields,
  }) async {
    final c = client;
    if (c == null) return 'Supabase not initialized';
    try {
      await c.from('seniors').upsert({
        'id': seniorId,
        ...fields,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
      return null;
    } catch (e) {
      debugPrint('Supabase senior sync queued locally: $e');
      return e.toString();
    }
  }

  Future<String?> upsertMedicine({
    required String seniorId,
    required Map<String, dynamic> fields,
  }) async {
    final c = client;
    if (c == null) return 'Supabase not initialized';
    final payload = <String, dynamic>{
      'senior_id': seniorId,
      ...fields,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    try {
      await c.from('medicines').upsert(payload);
      return null;
    } catch (e) {
      // Retry stripping optional alarm metadata columns if Supabase table
      // hasn't run the latest ALTER TABLE migration yet.
      final errLower = e.toString().toLowerCase();
      if (errLower.contains('frequency') ||
          errLower.contains('hour_24') ||
          errLower.contains('minute_60') ||
          errLower.contains('column')) {
        try {
          final fallback = Map<String, dynamic>.from(payload)
            ..remove('frequency')
            ..remove('hour_24')
            ..remove('minute_60');
          await c.from('medicines').upsert(fallback);
          return null;
        } catch (fallbackErr) {
          debugPrint('Supabase medicine sync fallback error: $fallbackErr');
          return fallbackErr.toString();
        }
      }
      debugPrint('Supabase medicine sync queued locally: $e');
      return e.toString();
    }
  }

  Future<String?> deleteMedicine(String medicineId) async {
    final c = client;
    if (c == null) return 'Supabase not initialized';
    try {
      await c.from('medicines').delete().eq('id', medicineId);
      return null;
    } catch (e) {
      debugPrint('Supabase medicine delete error: $e');
      return e.toString();
    }
  }

  Future<String?> upsertSosEvent({
    required String seniorId,
    required String phase,
    required bool sirenMuted,
    required bool whatsappDispatched,
  }) async {
    final c = client;
    if (c == null) return 'Supabase not initialized';
    try {
      await c.from('sos_events').upsert({
        'id': 'sos_active_$seniorId',
        'senior_id': seniorId,
        'phase': phase,
        'siren_muted': sirenMuted,
        'whatsapp_dispatched': whatsappDispatched,
      });
      return null;
    } catch (e) {
      debugPrint('Supabase SOS sync error: $e');
      return e.toString();
    }
  }

  Future<void> insertVolunteerKyc(Map<String, dynamic> fields) async {
    final c = client;
    if (c == null) return;
    try {
      await c.from('volunteer_kyc').upsert(fields);
    } catch (e) {
      debugPrint('Supabase KYC sync error: $e');
    }
  }

  Stream<List<Map<String, dynamic>>>? streamSeniorStatus(String seniorId) {
    final c = client;
    if (c == null) return null;
    return c.from('seniors').stream(primaryKey: ['id']).eq('id', seniorId);
  }

  Stream<List<Map<String, dynamic>>>? streamSeniorMedicines(String seniorId) {
    final c = client;
    if (c == null) return null;
    return c
        .from('medicines')
        .stream(primaryKey: ['id'])
        .eq('senior_id', seniorId);
  }

  Stream<List<Map<String, dynamic>>>? streamSeniorSos(String seniorId) {
    final c = client;
    if (c == null) return null;
    return c
        .from('sos_events')
        .stream(primaryKey: ['id'])
        .eq('senior_id', seniorId);
  }
}
