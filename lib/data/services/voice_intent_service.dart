import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wecare/domain/models/wecare_models.dart';

enum VoiceActionType {
  none,
  openMedicalCard,
  openScamShield,
  openSilverWisdom,
  openServices,
  markMorningMedicineTaken,
  logWellnessGood,
  switchLanguage,
  switchMode,
  requestPlumberConfirm,
  triggerSos,
}

class VoiceIntentPlan {
  const VoiceIntentPlan({
    required this.actionType,
    required this.spokenReply,
    required this.requiresConfirmation,
    this.confirmLabel,
    this.targetLocaleCode,
    this.targetViewMode,
    this.usedGemini = false,
  });

  final VoiceActionType actionType;
  final String spokenReply;
  final bool requiresConfirmation;
  final String? confirmLabel;
  final String? targetLocaleCode;
  final SeniorViewMode? targetViewMode;
  final bool usedGemini;
}

/// Hybrid Agentic Voice Mitr intent router.
///
/// Uses Gemini Free Tier when an optional API key is supplied via
/// `--dart-define=GEMINI_API_KEY=...` (or settings), and falls back instantly
/// to deterministic offline intent matching so demos never fail offline.
class VoiceIntentService {
  VoiceIntentService({
    http.Client? httpClient,
    String? apiKey,
  })  : _httpClient = httpClient ?? http.Client(),
        _apiKey =
            apiKey ?? const String.fromEnvironment('GEMINI_API_KEY');

  final http.Client _httpClient;
  final String _apiKey;

  bool get hasGeminiKey => _apiKey.trim().isNotEmpty;

  Future<VoiceIntentPlan> resolveIntent(String transcript) async {
    final cleaned = transcript.trim();
    if (cleaned.isEmpty) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.none,
        spokenReply:
            'I am listening. You can say "I took my medicine", "My tap is leaking", or "Check an SMS".',
        requiresConfirmation: false,
      );
    }

    if (hasGeminiKey) {
      try {
        final remote = await _queryGemini(cleaned);
        if (remote != null) {
          return remote;
        }
      } catch (_) {
        // Silent deterministic fallback if offline or quota reached.
      }
    }

    return resolveOffline(cleaned);
  }

  /// Deterministic offline intent routing for zero-latency reliability & tests.
  VoiceIntentPlan resolveOffline(String transcript) {
    final lower = transcript.toLowerCase();

    // 1. Emergency / Fall
    if (lower.contains('help') && (lower.contains('fell') || lower.contains('fall')) ||
        lower.contains('emergency') ||
        lower.contains('sos') ||
        lower.contains('chest pain') ||
        lower.contains('ambulance')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.triggerSos,
        spokenReply:
            'Starting your 3-second emergency alert now. Tap the green button if you are safe.',
        requiresConfirmation: false,
      );
    }

    // 2. Plumbing / Leak / Repair -> 1-step confirm
    if (lower.contains('plumber') ||
        lower.contains('tap') ||
        lower.contains('leak') ||
        lower.contains('pipe') ||
        lower.contains('electrician') ||
        lower.contains('repair')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.requestPlumberConfirm,
        spokenReply:
            'I prepared an RWA-Verified Plumber request (₹150 fixed fee, Daughter Meera pays remotely). Should I send this to Ward 12 RWA & Neighbour Rajesh now?',
        requiresConfirmation: true,
        confirmLabel: 'Yes, Send Plumber',
      );
    }

    // 3. Morning medicine taken -> Direct action
    if ((lower.contains('took') ||
            lower.contains('taken') ||
            lower.contains('finished') ||
            lower.contains('had')) &&
        (lower.contains('medicine') ||
            lower.contains('pill') ||
            lower.contains('tablet'))) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.markMorningMedicineTaken,
        spokenReply:
            'Wonderful! I marked your morning BP tablet as taken and updated Daughter Meera.',
        requiresConfirmation: false,
      );
    }

    // 4. Medical Card / Did I take pill?
    if (lower.contains('medical card') ||
        lower.contains('blood group') ||
        lower.contains('pill') ||
        lower.contains('medicine')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.openMedicalCard,
        spokenReply:
            'Opening your Medicines and Medical Card now so you can check today’s pills.',
        requiresConfirmation: false,
      );
    }

    // 5. Doing good check-in -> Direct action
    if (lower.contains('doing good') ||
        lower.contains('i am good') ||
        lower.contains('am fine') ||
        lower.contains('tell my daughter')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.logWellnessGood,
        spokenReply:
            'Done! I logged "I am doing good today" and notified Daughter Meera.',
        requiresConfirmation: false,
      );
    }

    // 6. Language switches -> Direct action
    if (lower.contains('malayalam') || lower.contains('മലയാളം')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchLanguage,
        spokenReply: 'Switching WeCare to Malayalam now.',
        requiresConfirmation: false,
        targetLocaleCode: 'ml',
      );
    }
    if (lower.contains('hindi') || lower.contains('हिंदी')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchLanguage,
        spokenReply: 'Switching WeCare to Hindi now.',
        requiresConfirmation: false,
        targetLocaleCode: 'hi',
      );
    }
    if (lower.contains('tamil') || lower.contains('தமிழ்')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchLanguage,
        spokenReply: 'Switching WeCare to Tamil now.',
        requiresConfirmation: false,
        targetLocaleCode: 'ta',
      );
    }
    if (lower.contains('english')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchLanguage,
        spokenReply: 'Switching WeCare to English now.',
        requiresConfirmation: false,
        targetLocaleCode: 'en',
      );
    }

    // 7. Mode switches -> 1-step confirm
    if (lower.contains('simpler') || lower.contains('simple mode')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchMode,
        spokenReply:
            'Should I switch your screen to Simple Mode with 4 large buttons?',
        requiresConfirmation: true,
        confirmLabel: 'Yes, Switch to Simple',
        targetViewMode: SeniorViewMode.simple,
      );
    }
    if (lower.contains('intermediate') ||
        lower.contains('all options') ||
        lower.contains('full mode')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchMode,
        spokenReply:
            'Should I switch your screen to Intermediate Mode to show all 4 visual cards?',
        requiresConfirmation: true,
        confirmLabel: 'Yes, Show All Cards',
        targetViewMode: SeniorViewMode.intermediate,
      );
    }

    // 8. Scam check / Digital Arrest
    if (lower.contains('scam') ||
        lower.contains('sms') ||
        lower.contains('kyc') ||
        lower.contains('police') ||
        lower.contains('digital arrest') ||
        lower.contains('upi')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.openScamShield,
        spokenReply:
            'Opening Safe Digital Helper so we can check that message or phone call together.',
        requiresConfirmation: false,
      );
    }

    // 9. Silver Wisdom
    if (lower.contains('teach') ||
        lower.contains('wisdom') ||
        lower.contains('math') ||
        lower.contains('cooking') ||
        lower.contains('woodworking') ||
        lower.contains('volunteer')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.openSilverWisdom,
        spokenReply:
            'Opening Silver Wisdom Two-Way Exchange so you can share skills or book friendly tech help.',
        requiresConfirmation: false,
      );
    }

    // 10. Services / Groceries / Auto
    if (lower.contains('grocery') ||
        lower.contains('groceries') ||
        lower.contains('auto') ||
        lower.contains('ride') ||
        lower.contains('neighbour')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.openServices,
        spokenReply:
            'Opening Neighbour & RWA Verified Services for groceries, medicines, and rides.',
        requiresConfirmation: false,
      );
    }

    return const VoiceIntentPlan(
      actionType: VoiceActionType.none,
      spokenReply:
          'I heard you. Try saying "Mark morning medicine taken", "My kitchen tap is leaking", "Check an SMS", or "Make it simpler".',
      requiresConfirmation: false,
    );
  }

  Future<VoiceIntentPlan?> _queryGemini(String transcript) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent',
    );
    final response = await _httpClient
        .post(
          uri,
          headers: <String, String>{
            'Content-Type': 'application/json',
            'x-goog-api-key': _apiKey,
          },
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {
                    'text':
                        'You are Voice Mitr for WeCare elderly app. Classify the user request into JSON with keys: action (one of none, openMedicalCard, openScamShield, openSilverWisdom, openServices, markMorningMedicineTaken, logWellnessGood, switchLanguage, switchMode, requestPlumberConfirm, triggerSos), locale (en|hi|ml|ta|null), mode (simple|intermediate|null), reply (short calm 1-sentence elder-friendly reply). User said: "$transcript"',
                  },
                ],
              },
            ],
            'generationConfig': {
              'responseMimeType': 'application/json',
            },
          }),
        )
        .timeout(const Duration(seconds: 4));

    if (response.statusCode != 200) {
      return null;
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      return null;
    }
    final text = candidates.first['content']?['parts']?[0]?['text'] as String?;
    if (text == null || text.isEmpty) {
      return null;
    }
    final parsed = jsonDecode(text) as Map<String, dynamic>;
    final actionName = parsed['action'] as String? ?? 'none';
    final reply = parsed['reply'] as String? ?? '';
    final action = VoiceActionType.values.firstWhere(
      (e) => e.name == actionName,
      orElse: () => VoiceActionType.none,
    );

    if (action == VoiceActionType.none && reply.isEmpty) {
      return null;
    }

    return VoiceIntentPlan(
      actionType: action,
      spokenReply: reply.isEmpty ? resolveOffline(transcript).spokenReply : reply,
      requiresConfirmation: action == VoiceActionType.requestPlumberConfirm ||
          action == VoiceActionType.switchMode,
      confirmLabel: action == VoiceActionType.requestPlumberConfirm
          ? 'Yes, Send Plumber'
          : action == VoiceActionType.switchMode
              ? 'Yes, Switch View'
              : null,
      targetLocaleCode: parsed['locale'] as String?,
      targetViewMode: parsed['mode'] == 'simple'
          ? SeniorViewMode.simple
          : parsed['mode'] == 'intermediate'
              ? SeniorViewMode.intermediate
              : null,
      usedGemini: true,
    );
  }
}
