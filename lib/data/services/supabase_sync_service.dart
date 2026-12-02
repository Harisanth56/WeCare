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

  static const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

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
  Future<void> upsertSeniorStatus({
    required String seniorId,
    required Map<String, dynamic> fields,
  }) async {
    final c = client;
    if (c == null) return;
    try {
      await c.from('seniors').upsert({
        'id': seniorId,
        ...fields,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Supabase senior sync queued locally: $e');
    }
  }

  Future<void> upsertMedicine({
    required String seniorId,
    required Map<String, dynamic> fields,
  }) async {
    final c = client;
    if (c == null) return;
    try {
      await c.from('medicines').upsert({
        'senior_id': seniorId,
        ...fields,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Supabase medicine sync queued locally: $e');
    }
  }

  Future<void> upsertSosEvent({
    required String seniorId,
    required String phase,
    required bool sirenMuted,
    required bool whatsappDispatched,
  }) async {
    final c = client;
    if (c == null) return;
    try {
      await c.from('sos_events').upsert({
        'id': 'sos_active_$seniorId',
        'senior_id': seniorId,
        'phase': phase,
        'siren_muted': sirenMuted,
        'whatsapp_dispatched': whatsappDispatched,
      });
    } catch (e) {
      debugPrint('Supabase SOS sync error: $e');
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
