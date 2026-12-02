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
  confirmPending,
  cancelPending,
  callDaughter,
  callPrimaryNeighbour,
}

class VoiceChatTurn {
  const VoiceChatTurn({
    required this.isUser,
    required this.text,
    this.usedGemini = false,
  });

  final bool isUser;
  final String text;
  final bool usedGemini;
}

class VoiceElderContext {
  const VoiceElderContext({
    this.seniorName = 'Narayanan',
    this.dueMedicinesCount = 1,
    this.nextMedicineName = 'Morning BP Tablet (Amlodipine)',
    this.checkedInToday = false,
    this.localeCode = 'en',
    this.viewMode = SeniorViewMode.simple,
    this.hasPendingConfirmation = false,
    this.pendingConfirmationSummary,
  });

  final String seniorName;
  final int dueMedicinesCount;
  final String nextMedicineName;
  final bool checkedInToday;
  final String localeCode;
  final SeniorViewMode viewMode;
  final bool hasPendingConfirmation;
  final String? pendingConfirmationSummary;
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

/// Hybrid Agentic Voice Mitr intent & conversational friend router.
///
/// Uses Gemini Free Tier (`gemini-2.5-flash`) with multi-turn memory and live
/// elder context when an API key is set (via `--dart-define=GEMINI_API_KEY=...`
/// or saved in Child Settings), and falls back seamlessly to a warm,
/// context-aware offline companion so demos never fail without internet.
class VoiceIntentService {
  VoiceIntentService({
    http.Client? httpClient,
    String? apiKey,
  })  : _httpClient = httpClient ?? http.Client(),
        _apiKey = apiKey ?? const String.fromEnvironment('GEMINI_API_KEY');

  final http.Client _httpClient;
  String _apiKey;
  final List<VoiceChatTurn> _history = <VoiceChatTurn>[];

  String get apiKey => _apiKey;
  bool get hasGeminiKey => _apiKey.trim().isNotEmpty;
  List<VoiceChatTurn> get history => List.unmodifiable(_history);

  void setApiKey(String key) {
    _apiKey = key.trim();
  }

  void clearHistory() {
    _history.clear();
  }

  void _recordTurn(bool isUser, String text, {bool usedGemini = false}) {
    _history.add(VoiceChatTurn(isUser: isUser, text: text, usedGemini: usedGemini));
    if (_history.length > 10) {
      _history.removeRange(0, _history.length - 10);
    }
  }

  Future<VoiceIntentPlan> resolveIntent(
    String transcript, {
    VoiceElderContext context = const VoiceElderContext(),
  }) async {
    final cleaned = transcript.trim();
    if (cleaned.isEmpty) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.none,
        spokenReply:
            'I am right here with you, ${context.seniorName}. Just speak naturally—tell me about your medicines, a leaking tap, a suspicious message, or just talk to me.',
        requiresConfirmation: false,
      );
    }

    _recordTurn(true, cleaned);

    // Handle verbal Yes/No confirmation immediately when an action is waiting.
    if (context.hasPendingConfirmation) {
      final verbalDecision = _checkPendingVerbalConfirmation(cleaned);
      if (verbalDecision != null) {
        _recordTurn(false, verbalDecision.spokenReply);
        return verbalDecision;
      }
    }

    if (hasGeminiKey) {
      try {
        final remote = await _queryGemini(cleaned, context);
        if (remote != null) {
          _recordTurn(false, remote.spokenReply, usedGemini: true);
          return remote;
        }
      } catch (_) {
        // Silent fallback if offline, timeout, or quota reached.
      }
    }

    final offline = resolveOffline(cleaned, context: context);
    _recordTurn(false, offline.spokenReply);
    return offline;
  }

  VoiceIntentPlan? _checkPendingVerbalConfirmation(String transcript) {
    final lower = transcript.toLowerCase();
    if (lower.contains('yes') ||
        lower.contains('yeah') ||
        lower.contains('sure') ||
        lower.contains('okay') ||
        lower.contains('ok') ||
        lower.contains('send') ||
        lower.contains('confirm') ||
        lower.contains('go ahead') ||
        lower.contains('please do') ||
        lower.contains('haan') ||
        lower.contains('हाँ') ||
        lower.contains('sheri') ||
        lower.contains('ശരി') ||
        lower.contains('ആയിക്കോട്ടെ') ||
        lower.contains('aam') ||
        lower.contains('ஆம்')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.confirmPending,
        spokenReply: 'Done! I have sent that right away for you.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('no') ||
        lower.contains('cancel') ||
        lower.contains('stop') ||
        lower.contains('wait') ||
        lower.contains('leave it') ||
        lower.contains('nahi') ||
        lower.contains('नहीं') ||
        lower.contains('venda') ||
        lower.contains('വേണ്ട') ||
        lower.contains('வேண்டாம்')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.cancelPending,
        spokenReply: 'No problem at all—I cancelled it. Nothing was sent.',
        requiresConfirmation: false,
      );
    }
    return null;
  }

  /// Deterministic, warm offline intent routing for zero-latency reliability & tests.
  VoiceIntentPlan resolveOffline(
    String transcript, {
    VoiceElderContext context = const VoiceElderContext(),
  }) {
    final lower = transcript.toLowerCase();

    // 1. Emergency / Fall
    if (lower.contains('help') && (lower.contains('fell') || lower.contains('fall')) ||
        lower.contains('emergency') ||
        lower.contains('sos') ||
        lower.contains('chest pain') ||
        lower.contains('dizzy') ||
        lower.contains('ambulance')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.triggerSos,
        spokenReply:
            'Stay calm, I am right here. Starting your 3-second emergency alert now—tap the green button if you are safe.',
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
            'Oh, a leaking tap is frustrating! I have our RWA-Verified Plumber ready for ₹150 fixed fee, and Meera can pay from Bengaluru. Should I send him now? Just say yes or tap confirm.',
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
      return VoiceIntentPlan(
        actionType: VoiceActionType.markMorningMedicineTaken,
        spokenReply:
            'That is great, ${context.seniorName}! I marked your ${context.nextMedicineName} as taken and updated Meera so she knows you are doing well.',
        requiresConfirmation: false,
      );
    }

    // 4. Did I take my medicine? / Medical Card
    if (lower.contains('did i take') ||
        lower.contains('remaining') ||
        lower.contains('due') && lower.contains('medicine')) {
      final reply = context.dueMedicinesCount == 0
          ? 'You have already taken all your medicines today, ${context.seniorName}! Well done.'
          : 'You have ${context.dueMedicinesCount} medicine left today—next is ${context.nextMedicineName}. Opening your medicine list now.';
      return VoiceIntentPlan(
        actionType: VoiceActionType.openMedicalCard,
        spokenReply: reply,
        requiresConfirmation: false,
      );
    }

    if (lower.contains('medical card') ||
        lower.contains('blood group') ||
        lower.contains('pill') ||
        lower.contains('medicine')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.openMedicalCard,
        spokenReply:
            'Sure! Opening your Medicines and Medical Card now so we can check today’s schedule together.',
        requiresConfirmation: false,
      );
    }

    // 5. Direct Family / Neighbour Calls
    if (lower.contains('call') &&
        (lower.contains('daughter') || lower.contains('meera'))) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.callDaughter,
        spokenReply: 'Connecting you to Daughter Meera right now.',
        requiresConfirmation: false,
      );
    }
    if (lower.contains('call') &&
        (lower.contains('rajesh') || lower.contains('neighbour'))) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.callPrimaryNeighbour,
        spokenReply: 'Calling your next-door neighbour Rajesh now.',
        requiresConfirmation: false,
      );
    }

    // 6. Doing good check-in -> Direct action
    if (lower.contains('doing good') ||
        lower.contains('i am good') ||
        lower.contains('am fine') ||
        lower.contains('tell my daughter')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.logWellnessGood,
        spokenReply:
            'Lovely to hear that, ${context.seniorName}! I checked you in for today and sent a warm update to Meera.',
        requiresConfirmation: false,
      );
    }

    // 7. Language switches -> Direct action
    if (lower.contains('malayalam') || lower.contains('മലയാളം')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchLanguage,
        spokenReply: 'Of course! Switching WeCare to Malayalam for you now.',
        requiresConfirmation: false,
        targetLocaleCode: 'ml',
      );
    }
    if (lower.contains('hindi') || lower.contains('हिंदी')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchLanguage,
        spokenReply: 'Of course! Switching WeCare to Hindi for you now.',
        requiresConfirmation: false,
        targetLocaleCode: 'hi',
      );
    }
    if (lower.contains('tamil') || lower.contains('தமிழ்')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchLanguage,
        spokenReply: 'Of course! Switching WeCare to Tamil for you now.',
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

    // 8. Mode switches -> 1-step confirm
    if (lower.contains('simpler') || lower.contains('simple mode')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchMode,
        spokenReply:
            'Sure, let us make the screen calm and simple. Should I switch to Simple Mode with 4 big buttons?',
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
            'Happy to show everything! Should I switch to Intermediate Mode with all 4 cards?',
        requiresConfirmation: true,
        confirmLabel: 'Yes, Show All Cards',
        targetViewMode: SeniorViewMode.intermediate,
      );
    }

    // 9. Scam check / Digital Arrest
    if (lower.contains('scam') ||
        lower.contains('sms') ||
        lower.contains('kyc') ||
        lower.contains('police') ||
        lower.contains('digital arrest') ||
        lower.contains('otp') ||
        lower.contains('upi')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.openScamShield,
        spokenReply:
            'Do not worry at all—never share any OTP or UPI PIN on a call. Let me open Safe Digital Helper so we can check that message together.',
        requiresConfirmation: false,
      );
    }

    // 10. Loneliness & Social Warmth -> Silver Wisdom
    if (lower.contains('lonely') ||
        lower.contains('alone') ||
        lower.contains('bored') ||
        lower.contains('talk') ||
        lower.contains('teach') ||
        lower.contains('wisdom') ||
        lower.contains('math') ||
        lower.contains('cooking') ||
        lower.contains('woodworking') ||
        lower.contains('volunteer')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.openSilverWisdom,
        spokenReply:
            'I am always happy to chat with you, ${context.seniorName}. Let us also open Silver Wisdom so you can connect with neighbours or share a story today.',
        requiresConfirmation: false,
      );
    }

    // 11. Services / Groceries / Auto
    if (lower.contains('grocery') ||
        lower.contains('groceries') ||
        lower.contains('food') ||
        lower.contains('auto') ||
        lower.contains('ride') ||
        lower.contains('neighbour')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.openServices,
        spokenReply:
            'Opening Neighbour & Verified Services now so we can arrange groceries, medicines, or an auto ride safely.',
        requiresConfirmation: false,
      );
    }

    // 12. Casual greeting / friendly conversation
    if (lower.contains('hello') ||
        lower.contains('hi') ||
        lower.contains('good morning') ||
        lower.contains('good evening') ||
        lower.contains('how are you')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.none,
        spokenReply:
            'Hello ${context.seniorName}! I am doing great and happy to be here with you. How are you feeling today—need help with medicines, a neighbour errand, or just want to chat?',
        requiresConfirmation: false,
      );
    }

    return VoiceIntentPlan(
      actionType: VoiceActionType.none,
      spokenReply:
          'I am listening, ${context.seniorName}. You can talk to me like a friend—ask about your medicines, say your tap is leaking, check a suspicious message, or say "call Meera".',
      requiresConfirmation: false,
    );
  }

  Future<VoiceIntentPlan?> _queryGemini(
    String transcript,
    VoiceElderContext context,
  ) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent',
    );

    final recentConversation = _history
        .take(_history.length > 6 ? 6 : _history.length)
        .map((t) => '${t.isUser ? context.seniorName : "Voice Mitr"}: ${t.text}')
        .join('\n');

    final systemPrompt = '''
You are "Voice Mitr", a warm, patient, caring human-like voice friend inside the WeCare app for ${context.seniorName} (age 72, living alone).
Talk like a kind grandchild or close neighbour—warm, reassuring, natural spoken English (or respond in ${context.localeCode} / Hindi / Malayalam / Tamil if the user speaks in that language).
NEVER sound robotic, NEVER use bullet points, emojis, or markdown, and keep your spoken reply to 2-3 short, gentle sentences suitable for reading aloud.

LIVE APP CONTEXT:
- Medicines due today: ${context.dueMedicinesCount} (Next: ${context.nextMedicineName})
- Morning check-in done: ${context.checkedInToday}
- Active UI language: ${context.localeCode}
- Current screen mode: ${context.viewMode.name}
- Waiting for user Yes/No confirmation on pending action: ${context.hasPendingConfirmation} (${context.pendingConfirmationSummary ?? "none"})

RECENT CONVERSATION:
$recentConversation

Return ONLY valid JSON with these keys:
{
  "action": "one of: none, openMedicalCard, openScamShield, openSilverWisdom, openServices, markMorningMedicineTaken, logWellnessGood, switchLanguage, switchMode, requestPlumberConfirm, triggerSos, confirmPending, cancelPending, callDaughter, callPrimaryNeighbour",
  "locale": "en | hi | ml | ta | null",
  "mode": "simple | intermediate | null",
  "reply": "your warm, friend-like spoken response"
}
Latest user utterance: "$transcript"
''';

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
                  {'text': systemPrompt},
                ],
              },
            ],
            'generationConfig': {
              'responseMimeType': 'application/json',
              'temperature': 0.7,
            },
          }),
        )
        .timeout(const Duration(seconds: 6));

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
    final reply = (parsed['reply'] as String? ?? '').trim();
    final action = VoiceActionType.values.firstWhere(
      (e) => e.name == actionName,
      orElse: () => VoiceActionType.none,
    );

    if (action == VoiceActionType.none && reply.isEmpty) {
      return null;
    }

    return VoiceIntentPlan(
      actionType: action,
      spokenReply:
          reply.isEmpty ? resolveOffline(transcript, context: context).spokenReply : reply,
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
