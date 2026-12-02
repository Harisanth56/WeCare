import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wecare/domain/models/wecare_models.dart';

enum VoiceActionType {
  none,
  goHome,
  openMedicalCard,
  openScamShield,
  openUpiPractice,
  openSilverWisdom,
  openServices,
  readMedicineSchedule,
  markMorningMedicineTaken,
  markSpecificMedicineTaken,
  requestMedicineRefill,
  logWellnessGood,
  setMood,
  switchLanguage,
  switchMode,
  switchRole,
  requestPlumberConfirm,
  requestServiceConfirm,
  toggleRestingToday,
  toggleWisdomOffer,
  rsvpCommunityEvent,
  analyzeScamText,
  triggerSos,
  cancelSos,
  toggleSiren,
  confirmPending,
  cancelPending,
  callDaughter,
  callPrimaryNeighbour,
  callContact,
  whatsAppContact,
  sleepAssistant,
}

class WakeWordParseResult {
  const WakeWordParseResult({
    required this.detected,
    required this.commandText,
  });

  final bool detected;
  final String commandText;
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
    this.medicinesSummary = '',
    this.neighboursSummary = '',
    this.partnersSummary = '',
    this.checkedInToday = false,
    this.restingToday = false,
    this.sosActive = false,
    this.localeCode = 'en',
    this.viewMode = SeniorViewMode.simple,
    this.hasPendingConfirmation = false,
    this.pendingConfirmationSummary,
  });

  final String seniorName;
  final int dueMedicinesCount;
  final String nextMedicineName;
  final String medicinesSummary;
  final String neighboursSummary;
  final String partnersSummary;
  final bool checkedInToday;
  final bool restingToday;
  final bool sosActive;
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
    this.targetName,
    this.payloadText,
    this.targetBool,
    this.usedGemini = false,
  });

  final VoiceActionType actionType;
  final String spokenReply;
  final bool requiresConfirmation;
  final String? confirmLabel;
  final String? targetLocaleCode;
  final SeniorViewMode? targetViewMode;
  final String? targetName;
  final String? payloadText;
  final bool? targetBool;
  final bool usedGemini;
}

/// Hands-free Agentic AI Companion ("Jozz") intent & conversational router.
///
/// Supports wake-word activation ("Jozz" / "Hey Jozz"), continuous friend-like
/// conversation via Gemini Free Tier (`gemini-2.5-flash`) when an API key is
/// configured, and a warm deterministic offline companion covering every WeCare
/// feature, device contact calls, and medicine schedules at $0 cost.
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

  static final RegExp _wakePrefixRegex = RegExp(
    r'^(?:(?:hey|hi|hello|ok|okay|yo)\s+)?(?:jozz|joss|josh|jos|joz|jaws|jauz|joes|george)\b[\s,.:;!?-]*',
    caseSensitive: false,
  );

  static final RegExp _wakeAnywhereRegex = RegExp(
    r'\b(?:hey\s+jozz|hi\s+jozz|ok\s+jozz|okay\s+jozz|hey\s+joss|hey\s+josh|hey\s+jos|hey\s+jaws|jozz|joss|joz)\b',
    caseSensitive: false,
  );

  /// Checks whether [transcript] invokes the "Jozz" / "Hey Jozz" wake word
  /// and extracts any trailing command spoken in the same breath.
  static WakeWordParseResult parseWakePhrase(String transcript) {
    final cleaned = transcript.trim();
    if (cleaned.isEmpty) {
      return const WakeWordParseResult(detected: false, commandText: '');
    }

    final prefixMatch = _wakePrefixRegex.firstMatch(cleaned);
    if (prefixMatch != null) {
      final remainder = cleaned.substring(prefixMatch.end).trim();
      return WakeWordParseResult(detected: true, commandText: remainder);
    }

    final anywhereMatch = _wakeAnywhereRegex.firstMatch(cleaned);
    if (anywhereMatch != null) {
      final before = cleaned.substring(0, anywhereMatch.start).trim();
      final after = cleaned.substring(anywhereMatch.end).trim();
      final combined = [before, after]
          .where((part) => part.isNotEmpty)
          .join(' ')
          .replaceFirst(RegExp(r'^[,.:;!?-\s]+'), '')
          .trim();
      return WakeWordParseResult(detected: true, commandText: combined);
    }

    return const WakeWordParseResult(detected: false, commandText: '');
  }

  /// Checks whether the user wants Jozz to return to standby wake-word mode.
  static bool isSleepCommand(String transcript) {
    final lower = transcript.toLowerCase().trim();
    return lower == 'bye' ||
        lower == 'goodbye' ||
        lower.contains('bye jozz') ||
        lower.contains('bye joss') ||
        lower.contains('goodbye jozz') ||
        lower.contains('good night jozz') ||
        lower.contains('go to sleep') ||
        lower.contains('stop listening') ||
        lower.contains('sleep mode') ||
        lower.contains("that's all") ||
        lower.contains('thats all') ||
        lower.contains('nothing else');
  }

  static String buildWakeGreeting(String seniorName) {
    final name = seniorName.trim().isEmpty ? 'friend' : seniorName.trim();
    return "Hi $name! I'm Jozz, right here with you. How are you feeling today, or what can I help you with?";
  }

  void setApiKey(String key) {
    _apiKey = key.trim();
  }

  void clearHistory() {
    _history.clear();
  }

  void _recordTurn(bool isUser, String text, {bool usedGemini = false}) {
    _history.add(VoiceChatTurn(isUser: isUser, text: text, usedGemini: usedGemini));
    if (_history.length > 12) {
      _history.removeRange(0, _history.length - 12);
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
            'Hi ${context.seniorName}! I am right here with you. Just talk naturally—ask me to call someone, check your medicine schedule, book help, check a scam message, or just chat.',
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

    // Immediate local safety & sleep shortcuts for zero-latency reliability.
    if (context.sosActive && _looksLikeCancelSos(cleaned)) {
      const plan = VoiceIntentPlan(
        actionType: VoiceActionType.cancelSos,
        spokenReply:
            'I am so glad you are safe. Cancelling the emergency alert right now.',
        requiresConfirmation: false,
      );
      _recordTurn(false, plan.spokenReply);
      return plan;
    }

    if (isSleepCommand(cleaned)) {
      final plan = VoiceIntentPlan(
        actionType: VoiceActionType.sleepAssistant,
        spokenReply:
            'Anytime, ${context.seniorName}! Just say "Hey Jozz" whenever you need me.',
        requiresConfirmation: false,
      );
      _recordTurn(false, plan.spokenReply);
      return plan;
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

  bool _looksLikeCancelSos(String transcript) {
    final lower = transcript.toLowerCase();
    return lower.contains('i am safe') ||
        lower.contains("i'm safe") ||
        lower.contains('im safe') ||
        lower.contains('cancel sos') ||
        lower.contains('cancel alert') ||
        lower.contains('cancel emergency') ||
        lower.contains('false alarm') ||
        lower.contains('stop sos') ||
        lower.contains('mark safe');
  }

  VoiceIntentPlan? _checkPendingVerbalConfirmation(String transcript) {
    final lower = transcript.toLowerCase();
    if (lower.contains('yes') ||
        lower.contains('yeah') ||
        lower.contains('sure') ||
        lower.contains('okay') ||
        lower.contains('ok') ||
        lower.contains('send') ||
        lower.contains('book') ||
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
        spokenReply: 'Done! I have taken care of that right away for you.',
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

  String? _extractCallTarget(String lower) {
    final match = RegExp(
      r'\b(?:call|phone|dial|ring)\s+(?:to\s+)?(?:my\s+)?([a-z0-9\s.+_-]+)$',
      caseSensitive: false,
    ).firstMatch(lower);
    if (match == null) return null;
    var target = (match.group(1) ?? '').trim();
    target = target
        .replaceAll(RegExp(r'\b(please|now|right now|for me|on phone)\b'), '')
        .replaceAll(RegExp(r'[?.!]+$'), '')
        .trim();
    return target.isEmpty ? null : target;
  }

  String? _extractWhatsAppTarget(String lower) {
    final match = RegExp(
      r'\b(?:whatsapp|message|text)\s+(?:to\s+)?(?:my\s+)?([a-z0-9\s.+_-]+)$',
      caseSensitive: false,
    ).firstMatch(lower);
    if (match == null) return null;
    var target = (match.group(1) ?? '').trim();
    target = target
        .replaceAll(RegExp(r'\b(please|now|on whatsapp)\b'), '')
        .replaceAll(RegExp(r'[?.!]+$'), '')
        .trim();
    return target.isEmpty ? null : target;
  }

  /// Deterministic, warm offline intent routing for zero-latency reliability & tests.
  VoiceIntentPlan resolveOffline(
    String transcript, {
    VoiceElderContext context = const VoiceElderContext(),
  }) {
    final lower = transcript.toLowerCase().trim();

    // 0. Sleep / Farewell & SOS safety controls
    if (isSleepCommand(lower)) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.sleepAssistant,
        spokenReply:
            'Take care, ${context.seniorName}! Say "Hey Jozz" anytime you want to talk.',
        requiresConfirmation: false,
      );
    }

    if (_looksLikeCancelSos(lower)) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.cancelSos,
        spokenReply:
            'Okay, I am cancelling the SOS alert and marking you safe right now.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('mute siren') || lower.contains('silence siren')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.toggleSiren,
        targetBool: true,
        spokenReply: 'I have muted the siren for you.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('unmute siren')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.toggleSiren,
        targetBool: false,
        spokenReply: 'I turned the siren sound back on.',
        requiresConfirmation: false,
      );
    }

    // 1. Emergency / Fall
    if (lower.contains('help') &&
            (lower.contains('fell') || lower.contains('fall')) ||
        lower.contains('emergency') ||
        lower.contains('sos') ||
        lower.contains('chest pain') ||
        lower.contains('dizzy') ||
        lower.contains('ambulance')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.triggerSos,
        spokenReply:
            'Stay calm, I am right here. Starting your 3-second emergency alert now—say I am safe or tap the green button if you do not need help.',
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
      final isElectrician = lower.contains('electrician');
      return VoiceIntentPlan(
        actionType: VoiceActionType.requestPlumberConfirm,
        targetName: isElectrician ? 'electrician' : 'plumber',
        spokenReply:
            'Oh, a leaking tap is frustrating! I have our RWA-Verified Plumber ready for ₹150 fixed fee, and Meera can pay from Bengaluru. Should I send him now? Just say yes or tap confirm.',
        requiresConfirmation: true,
        confirmLabel: 'Yes, Send Plumber',
      );
    }

    // 2b. Other trusted services (Groceries / Tiffin / Auto / Pharmacy)
    if (lower.contains('grocer') ||
        lower.contains('tiffin') ||
        lower.contains('meal') ||
        lower.contains('food') ||
        lower.contains('auto') ||
        lower.contains('cab') ||
        lower.contains('ride')) {
      final isAuto = lower.contains('auto') ||
          lower.contains('cab') ||
          lower.contains('ride');
      final serviceTarget = isAuto ? 'auto' : 'groceries';
      return VoiceIntentPlan(
        actionType: VoiceActionType.requestServiceConfirm,
        targetName: serviceTarget,
        spokenReply: isAuto
            ? 'Sure, ${context.seniorName}! I can book Colony Auto Stand (Ramesh) at meter rate with zero booking fee. Should I send the request?'
            : 'I can request Green Park Kirana and Tiffin (₹90 fixed drop, Meera can pay). Would you like me to book it now?',
        requiresConfirmation: true,
        confirmLabel:
            isAuto ? 'Yes, Book Auto' : 'Yes, Book Groceries & Tiffin',
      );
    }

    // 3. Medicine Refill
    if (lower.contains('refill') ||
        lower.contains('order medicine') ||
        lower.contains('order pill') ||
        lower.contains('finished my tablets')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.requestMedicineRefill,
        targetName: transcript,
        spokenReply:
            'Got it, ${context.seniorName}. I am sending a refill request to Sree Krishna Pharmacy for your medicine right now.',
        requiresConfirmation: false,
      );
    }

    // 4. Morning or specific medicine taken -> Direct action
    if ((lower.contains('took') ||
            lower.contains('taken') ||
            lower.contains('finished') ||
            lower.contains('had') ||
            lower.contains('mark')) &&
        (lower.contains('medicine') ||
            lower.contains('pill') ||
            lower.contains('tablet') ||
            lower.contains('vitamin') ||
            lower.contains('amlodipine') ||
            lower.contains('metformin') ||
            lower.contains('sugar') ||
            lower.contains('bp') ||
            lower.contains('calcium'))) {
      final isMorning =
          lower.contains('morning') && !lower.contains('vitamin') && !lower.contains('evening');
      final isGeneric = !lower.contains('vitamin') &&
          !lower.contains('evening') &&
          !lower.contains('sugar') &&
          !lower.contains('metformin') &&
          !lower.contains('calcium') &&
          !lower.contains('lunch') &&
          !lower.contains('dinner');
      if (isMorning || isGeneric) {
        return VoiceIntentPlan(
          actionType: VoiceActionType.markMorningMedicineTaken,
          spokenReply:
              'That is great, ${context.seniorName}! I marked your ${context.nextMedicineName} as taken and updated Meera so she knows you are doing well.',
          requiresConfirmation: false,
        );
      }
      return VoiceIntentPlan(
        actionType: VoiceActionType.markSpecificMedicineTaken,
        targetName: transcript,
        spokenReply:
            'Well done, ${context.seniorName}! I updated your medicine schedule and notified Meera.',
        requiresConfirmation: false,
      );
    }

    // 5. Medicine schedule readout vs Medical Card
    if (lower.contains('schedule') ||
        lower.contains('what medicine') ||
        lower.contains('which medicine') ||
        lower.contains('what pill') ||
        lower.contains('which pill') ||
        lower.contains('next medicine') ||
        lower.contains('medicine list')) {
      final summary = context.medicinesSummary.isNotEmpty
          ? context.medicinesSummary
          : 'You have ${context.dueMedicinesCount} medicines left today. Your next one is ${context.nextMedicineName}.';
      return VoiceIntentPlan(
        actionType: VoiceActionType.readMedicineSchedule,
        spokenReply:
            'Here is your medicine schedule, ${context.seniorName}: $summary',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('did i take') ||
        lower.contains('have i taken') ||
        lower.contains('medicine') ||
        lower.contains('pill') ||
        lower.contains('tablet')) {
      final msg = context.dueMedicinesCount == 0
          ? 'Yes! All your scheduled medicines are done for today, ${context.seniorName}. I opened your medicine screen so you can see.'
          : 'You still have ${context.dueMedicinesCount} medicine due today, starting with ${context.nextMedicineName}. Let me open your Medicines screen.';
      return VoiceIntentPlan(
        actionType: VoiceActionType.openMedicalCard,
        spokenReply: msg,
        requiresConfirmation: false,
      );
    }

    if (lower.contains('medical card') ||
        lower.contains('blood group') ||
        lower.contains('allergy') ||
        lower.contains('allergies')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.openMedicalCard,
        spokenReply:
            'Here is your Medical Card with your blood group, allergies, and medicines.',
        requiresConfirmation: false,
      );
    }

    // 6. Calling contacts (WeCare contacts + Android phone contacts)
    if (lower.contains('call') ||
        lower.contains('phone') ||
        lower.contains('dial') ||
        lower.contains('ring')) {
      if (lower.contains('daughter') || lower.contains('meera')) {
        return const VoiceIntentPlan(
          actionType: VoiceActionType.callDaughter,
          spokenReply: 'Calling your daughter Meera right now.',
          requiresConfirmation: false,
        );
      }
      if (lower.contains('neighbour') ||
          lower.contains('neighbor') ||
          lower.contains('rajesh')) {
        return const VoiceIntentPlan(
          actionType: VoiceActionType.callPrimaryNeighbour,
          spokenReply: 'Calling your neighbour Rajesh next door right now.',
          requiresConfirmation: false,
        );
      }
      final target = _extractCallTarget(lower);
      if (target != null) {
        return VoiceIntentPlan(
          actionType: VoiceActionType.callContact,
          targetName: target,
          spokenReply: 'Looking up $target in your contacts to place the call.',
          requiresConfirmation: false,
        );
      }
    }

    // 6b. WhatsApp message
    if (lower.contains('whatsapp') ||
        lower.contains('send message') ||
        lower.contains('text ')) {
      final target = _extractWhatsAppTarget(lower) ?? 'meera';
      return VoiceIntentPlan(
        actionType: VoiceActionType.whatsAppContact,
        targetName: target,
        spokenReply: 'Opening WhatsApp for $target right now.',
        requiresConfirmation: false,
      );
    }

    // 7. Wellness check-in & mood
    if (lower.contains('doing good') ||
        lower.contains("i'm good") ||
        lower.contains('im good') ||
        lower.contains('i am good') ||
        lower.contains('i am fine') ||
        lower.contains("i'm fine") ||
        lower.contains('check in') ||
        lower.contains('tell my daughter')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.logWellnessGood,
        spokenReply:
            'Wonderful to hear, ${context.seniorName}! I logged your morning check-in and notified Meera.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('feeling happy') || lower.contains('i am happy')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.setMood,
        targetName: 'happy',
        spokenReply:
            'That warms my heart, ${context.seniorName}! I saved your happy mood for today.',
        requiresConfirmation: false,
      );
    }

    // 8. Language switching
    if (lower.contains('malayalam') || lower.contains('മലയാളം')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchLanguage,
        targetLocaleCode: 'ml',
        spokenReply: 'ശരി, മലയാളത്തിലേക്ക് മാറുന്നു. ഇനി എന്നോട് മലയാളത്തിൽ സംസാരിക്കാം.',
        requiresConfirmation: false,
      );
    }
    if (lower.contains('hindi') || lower.contains('हिंदी')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchLanguage,
        targetLocaleCode: 'hi',
        spokenReply: 'ठीक है, मैं भाषा हिंदी में बदल रहा हूँ।',
        requiresConfirmation: false,
      );
    }
    if (lower.contains('tamil') || lower.contains('தமிழ்')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchLanguage,
        targetLocaleCode: 'ta',
        spokenReply: 'சரி, இப்போது தமிழ் மொழிக்கு மாற்றுகிறேன்.',
        requiresConfirmation: false,
      );
    }
    if (lower.contains('english')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchLanguage,
        targetLocaleCode: 'en',
        spokenReply: 'Sure! Switching the app back to English now.',
        requiresConfirmation: false,
      );
    }

    // 9. Mode switching
    if (lower.contains('simpler') ||
        lower.contains('simple mode') ||
        lower.contains('big buttons') ||
        lower.contains('easy view')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchMode,
        targetViewMode: SeniorViewMode.simple,
        spokenReply:
            'Should I switch to Simple Mode with 4 giant easy buttons? Say yes to switch.',
        requiresConfirmation: true,
        confirmLabel: 'Yes, Switch to Simple Mode',
      );
    }
    if (lower.contains('intermediate') ||
        lower.contains('full view') ||
        lower.contains('all cards') ||
        lower.contains('guided mode')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchMode,
        targetViewMode: SeniorViewMode.intermediate,
        spokenReply:
            'Should I switch to Guided Visual Mode so you see all 4 care cards? Say yes to confirm.',
        requiresConfirmation: true,
        confirmLabel: 'Yes, Switch View',
      );
    }

    // 10. Scam Shield & UPI Sandbox
    if (lower.contains('upi') ||
        lower.contains('practice payment') ||
        lower.contains('digital payment')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.openUpiPractice,
        spokenReply:
            'Opening the risk-free zero-rupee UPI Practice Sandbox for you, ${context.seniorName}.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('digital arrest') ||
        lower.contains('kyc') ||
        lower.contains('electricity cut') ||
        lower.contains('power disconnected') ||
        lower.contains('bank blocked') ||
        lower.contains('otp') ||
        lower.contains('cbi') ||
        lower.contains('lottery') ||
        lower.contains('bit.ly') ||
        (lower.contains('someone called') || lower.contains('got an sms') || lower.contains('got a message')) &&
            (lower.contains('scam') ||
                lower.contains('fraud') ||
                lower.contains('money') ||
                lower.contains('pin') ||
                lower.contains('link'))) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.analyzeScamText,
        payloadText: transcript,
        spokenReply:
            'Let me check that carefully in Scam Shield for you right now.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('scam') ||
        lower.contains('fraud') ||
        lower.contains('suspicious') ||
        lower.contains('safe digital')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.openScamShield,
        spokenReply:
            'Do not worry, let us check it together. I opened Scam Shield—just read the message or tell me what the caller said.',
        requiresConfirmation: false,
      );
    }

    // 11. Silver Wisdom, Resting Today & Community Events
    if (lower.contains('resting today') ||
        lower.contains('take rest') ||
        lower.contains('pause sharing') ||
        lower.contains('want to rest')) {
      final turnOff = lower.contains('off') ||
          lower.contains('resume') ||
          lower.contains('stop resting');
      return VoiceIntentPlan(
        actionType: VoiceActionType.toggleRestingToday,
        targetBool: !turnOff,
        spokenReply: turnOff
            ? 'Welcome back, ${context.seniorName}! I turned off Resting Today so your community offers are active again.'
            : 'Of course, ${context.seniorName}. Take all the rest you need—I turned on Resting Today so nobody will disturb you.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('tea circle') ||
        lower.contains('laughter') ||
        lower.contains('eye checkup') ||
        lower.contains('join event') ||
        lower.contains('rsvp')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.rsvpCommunityEvent,
        targetName: transcript,
        spokenReply:
            'Lovely! I updated your community event RSVP and opened Silver Wisdom for you.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('lonely') ||
        lower.contains('alone') ||
        lower.contains('sad') ||
        lower.contains('wisdom') ||
        lower.contains('community') ||
        lower.contains('volunteer') ||
        lower.contains('tutor') ||
        lower.contains('recipe') ||
        lower.contains('stories') ||
        lower.contains('woodworking')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.openSilverWisdom,
        spokenReply:
            'I am always here to talk with you, ${context.seniorName}. Would you like to share a quick recipe or story on Silver Wisdom, or have a young volunteer call you? I opened Silver Wisdom for you.',
        requiresConfirmation: false,
      );
    }

    // 12. Services & Home Navigation
    if (lower.contains('service') ||
        lower.contains('neighbour') ||
        lower.contains('neighbor')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.openServices,
        spokenReply:
            'Opening Neighbours and Verified Services—you can call anyone just by asking me.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('go home') ||
        lower.contains('back home') ||
        lower.contains('home screen') ||
        lower.contains('main screen')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.goHome,
        spokenReply: 'Taking you back to your home screen, ${context.seniorName}.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('family dashboard') ||
        lower.contains('child view') ||
        lower.contains('meera view')) {
      return const VoiceIntentPlan(
        actionType: VoiceActionType.switchRole,
        targetName: 'child',
        spokenReply: 'Switching to the Family Care dashboard.',
        requiresConfirmation: false,
      );
    }

    // 13. Warm conversational friend mode (Alexa / Gemini style)
    if (lower.contains('how are you') ||
        lower.contains('how r u') ||
        lower.contains('doing today')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.none,
        spokenReply:
            'I am doing great, ${context.seniorName}, especially now that we are chatting! How are you feeling today—did you sleep well and have your tea?',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('who are you') ||
        lower.contains('your name') ||
        lower.contains('what can you do')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.none,
        spokenReply:
            'I am Jozz, your hands-free WeCare friend! You can ask me to call anyone from your contacts, read or mark your medicine schedule, book a verified plumber or groceries, check scam messages, or just keep you company.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('joke') || lower.contains('make me laugh')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.none,
        spokenReply:
            'Here is a gentle one for you, ${context.seniorName}: Why did the coffee file a police report? Because it got mugged! Tell me another topic if you want a story or another joke.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('story') || lower.contains('tell me something')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.none,
        spokenReply:
            'Once, an old gardener planted mango saplings every morning even though he knew he might not eat their fruit. When asked why, he smiled and said, I ate mangoes planted by people I never met—this is my thank you to tomorrow.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('time is it') || lower.contains('what time')) {
      final now = DateTime.now();
      final hour12 = now.hour == 0 ? 12 : (now.hour > 12 ? now.hour - 12 : now.hour);
      final min = now.minute.toString().padLeft(2, '0');
      final period = now.hour >= 12 ? 'PM' : 'AM';
      return VoiceIntentPlan(
        actionType: VoiceActionType.none,
        spokenReply:
            'Right now it is $hour12:$min $period, ${context.seniorName}.',
        requiresConfirmation: false,
      );
    }

    if (lower.contains('thank')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.none,
        spokenReply:
            'You are always welcome, ${context.seniorName}! I am right here whenever you need a hand or a chat.',
        requiresConfirmation: false,
      );
    }

    if (lower == 'hi' ||
        lower == 'hello' ||
        lower == 'hey' ||
        lower.contains('good morning') ||
        lower.contains('good afternoon') ||
        lower.contains('good evening') ||
        lower.contains('namaste')) {
      return VoiceIntentPlan(
        actionType: VoiceActionType.none,
        spokenReply:
            'Hi ${context.seniorName}! So nice to hear your voice. How is your day going so far?',
        requiresConfirmation: false,
      );
    }

    // Default warm conversational fallback
    return VoiceIntentPlan(
      actionType: VoiceActionType.none,
      spokenReply:
          'I hear you, ${context.seniorName}. Tell me more, or if you need me to call someone, check your ${context.nextMedicineName}, book a service, or check a suspicious message, just say the word!',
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
        .take(_history.length > 8 ? 8 : _history.length)
        .map((t) => '${t.isUser ? context.seniorName : "Jozz"}: ${t.text}')
        .join('\n');

    final systemPrompt = '''
You are "Jozz", a warm, lively, patient, hands-free AI voice companion (like Alexa or Gemini Live, yet warm like a caring grandchild) inside the WeCare app for ${context.seniorName}.
Speak naturally in short, friendly spoken sentences (1-3 sentences, NO markdown, NO bullet points, NO emojis).
Address the user warmly as ${context.seniorName} when natural. You can hold normal friendly conversations, tell stories/jokes, answer questions, AND trigger any feature in WeCare.

LIVE APP CONTEXT:
- User name: ${context.seniorName}
- Medicines (${context.dueMedicinesCount} due, next: ${context.nextMedicineName}): ${context.medicinesSummary}
- Morning check-in done: ${context.checkedInToday}
- Resting today: ${context.restingToday}
- SOS active: ${context.sosActive}
- Neighbours: ${context.neighboursSummary}
- Services: ${context.partnersSummary}
- Active UI language: ${context.localeCode}
- Current screen mode: ${context.viewMode.name}
- Waiting for Yes/No confirmation on pending action: ${context.hasPendingConfirmation} (${context.pendingConfirmationSummary ?? "none"})

RECENT CONVERSATION:
$recentConversation

Return ONLY valid JSON with these keys:
{
  "action": "one of: none, goHome, openMedicalCard, openScamShield, openUpiPractice, openSilverWisdom, openServices, readMedicineSchedule, markMorningMedicineTaken, markSpecificMedicineTaken, requestMedicineRefill, logWellnessGood, setMood, switchLanguage, switchMode, switchRole, requestPlumberConfirm, requestServiceConfirm, toggleRestingToday, toggleWisdomOffer, rsvpCommunityEvent, analyzeScamText, triggerSos, cancelSos, toggleSiren, confirmPending, cancelPending, callDaughter, callPrimaryNeighbour, callContact, whatsAppContact, sleepAssistant",
  "locale": "en | hi | ml | ta | null",
  "mode": "simple | intermediate | null",
  "targetName": "person name for callContact/whatsAppContact, medicine name, service name, mood (happy|okay|lonely), role (senior|child|admin), or null",
  "payloadText": "scam SMS/caller text for analyzeScamText or message body, or null",
  "targetBool": true | false | null,
  "reply": "your warm, human-like spoken response"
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
        .timeout(const Duration(seconds: 7));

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

    final targetName = (parsed['targetName'] as String?)?.trim();
    final payloadText = (parsed['payloadText'] as String?)?.trim();
    final targetBool = parsed['targetBool'] as bool?;

    return VoiceIntentPlan(
      actionType: action,
      spokenReply:
          reply.isEmpty ? resolveOffline(transcript, context: context).spokenReply : reply,
      requiresConfirmation: action == VoiceActionType.requestPlumberConfirm ||
          action == VoiceActionType.requestServiceConfirm ||
          action == VoiceActionType.switchMode,
      confirmLabel: action == VoiceActionType.requestPlumberConfirm
          ? 'Yes, Send Plumber'
          : action == VoiceActionType.requestServiceConfirm
              ? 'Yes, Book Service'
              : action == VoiceActionType.switchMode
                  ? 'Yes, Switch View'
                  : null,
      targetLocaleCode: parsed['locale'] as String?,
      targetViewMode: parsed['mode'] == 'simple'
          ? SeniorViewMode.simple
          : parsed['mode'] == 'intermediate'
              ? SeniorViewMode.intermediate
              : null,
      targetName: (targetName != null && targetName.isNotEmpty) ? targetName : null,
      payloadText: (payloadText != null && payloadText.isNotEmpty) ? payloadText : null,
      targetBool: targetBool,
      usedGemini: true,
    );
  }
}
