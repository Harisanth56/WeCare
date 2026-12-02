import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/data/services/voice_intent_service.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';

/// Global hands-free AI companion controller.
///
/// Runs directly across the app with NO separate AI page or modal sheet:
/// - Listens hands-free whenever the Senior view is open (unless paused).
/// - In [requireWakeWord == false] (default for live app), responds directly to
///   anything the user says without requiring a wake word.
/// - Supports barge-in (tap to interrupt speaking and listen immediately),
///   clean Android audio-focus delays, and inline Yes/No confirmations.
class JozzAssistantController extends ChangeNotifier {
  JozzAssistantController({
    required this.repository,
    required this.intentService,
    required this.speechService,
    required this.launchService,
    this.requireWakeWord = true,
  })  : _lastLocaleCode = repository.localeCode,
        _isAwake = !requireWakeWord {
    _messages.add(
      VoiceChatTurn(
        isUser: false,
        text: VoiceIntentService.buildWakeGreeting(
          repository.medicalCard.seniorName,
          localeCode: repository.localeCode,
        ),
        usedGemini: intentService.hasAiKey,
      ),
    );
    repository.addListener(_onRepositoryChanged);
  }

  final EcosystemRepository repository;
  final VoiceIntentService intentService;
  final VoiceSpeechService speechService;
  final ExternalLaunchService launchService;
  final bool requireWakeWord;

  final List<VoiceChatTurn> _messages = <VoiceChatTurn>[];
  VoiceIntentPlan? _pendingPlan;
  String _partialTranscript = '';
  String _lastLocaleCode;
  bool _isAwake;
  bool _isBusy = false;
  bool _isPaused = false;
  bool _sheetOpen = false;
  bool _micAvailable = true;
  bool _started = false;
  bool _disposed = false;
  int _silentCycles = 0;
  Timer? _restartTimer;

  List<VoiceChatTurn> get messages => List.unmodifiable(_messages);
  VoiceChatTurn? get latestReply => _messages.isEmpty
      ? null
      : _messages.lastWhere(
          (m) => !m.isUser,
          orElse: () => _messages.last,
        );
  VoiceChatTurn? get latestUserMessage {
    for (var i = _messages.length - 1; i >= 0; i--) {
      if (_messages[i].isUser) return _messages[i];
    }
    return null;
  }

  VoiceIntentPlan? get pendingPlan => _pendingPlan;
  String get partialTranscript => _partialTranscript;
  bool get isAwake => _isAwake;
  bool get isBusy => _isBusy;
  bool get isPaused => _isPaused;
  bool get micAvailable => _micAvailable;
  bool get isSheetOpen => _sheetOpen;

  bool get shouldAutoListen =>
      !_disposed &&
      !_isPaused &&
      _micAvailable &&
      speechService.platformEnabled &&
      repository.authStage == AuthEntryStage.authenticated &&
      (repository.activeRole == AppRole.senior || _sheetOpen);

  void _onRepositoryChanged() {
    if (_disposed) return;

    if (_lastLocaleCode != repository.localeCode) {
      _lastLocaleCode = repository.localeCode;
      _silentCycles = 0;
      if (_messages.length == 1 && !_messages.first.isUser) {
        _messages[0] = VoiceChatTurn(
          isUser: false,
          text: VoiceIntentService.buildWakeGreeting(
            repository.medicalCard.seniorName,
            localeCode: repository.localeCode,
          ),
          usedGemini: intentService.hasAiKey,
        );
      }
      // Restart active STT immediately so Google Speech switches to ml_IN / hi_IN / ta_IN / en_IN.
      if (speechService.isListening) {
        _restartTimer?.cancel();
        speechService.stopListening().then((_) {
          if (!_disposed && shouldAutoListen) {
            _scheduleListen(delayMs: 350);
          }
        });
      }
      notifyListeners();
    }

    if (shouldAutoListen &&
        !_started &&
        !speechService.isListening &&
        !speechService.isSpeaking &&
        !_isBusy) {
      ensureStarted();
    } else if (!shouldAutoListen && speechService.isListening) {
      _restartTimer?.cancel();
      speechService.stopListening();
    }
  }

  void ensureStarted() {
    if (!shouldAutoListen) return;
    _started = true;
    _scheduleListen(delayMs: 450);
  }

  void setSheetOpen(bool open) {
    if (_disposed || _sheetOpen == open) return;
    _sheetOpen = open;
    if (open) {
      _micAvailable = true;
      _isPaused = false;
      _isAwake = true;
      _silentCycles = 0;
      if (shouldAutoListen &&
          !_isBusy &&
          !speechService.isSpeaking &&
          !speechService.isListening) {
        _scheduleListen(delayMs: 350);
      }
    }
    notifyListeners();
  }

  Future<void> togglePaused() async {
    _isPaused = !_isPaused;
    _restartTimer?.cancel();
    if (_isPaused) {
      if (requireWakeWord) _isAwake = false;
      await speechService.stopListening();
      await speechService.stopSpeaking();
    } else {
      _micAvailable = true;
      _started = true;
      _isAwake = true;
      _silentCycles = 0;
      _scheduleListen(delayMs: 300);
    }
    notifyListeners();
  }

  /// Interrupts speaking (barge-in) or resumes from pause and listens now.
  Future<void> interruptAndListen() async {
    if (_disposed) return;
    _isPaused = false;
    _micAvailable = true;
    _started = true;
    _isAwake = true;
    _silentCycles = 0;
    _restartTimer?.cancel();
    await speechService.stopSpeaking();
    if (speechService.isListening) {
      return;
    }
    if (speechService.platformEnabled) {
      await _startListeningCycle();
    }
    notifyListeners();
  }

  /// Wakes and speaks a warm greeting in-place, then listens hands-free.
  Future<void> wakeWithGreeting() async {
    if (_disposed || _isBusy) return;
    _isPaused = false;
    _micAvailable = true;
    _started = true;
    _isAwake = true;
    _silentCycles = 0;
    _restartTimer?.cancel();
    await speechService.stopListening();

    final greeting = VoiceIntentService.buildWakeGreeting(
      repository.medicalCard.seniorName,
      localeCode: repository.localeCode,
    );
    _appendMessage(
      VoiceChatTurn(
        isUser: false,
        text: greeting,
        usedGemini: intentService.hasAiKey,
      ),
    );
    notifyListeners();

    await speechService.speakAndWait(
      greeting,
      localeCode: repository.localeCode,
    );
    if (!_disposed && shouldAutoListen) {
      _scheduleListen(delayMs: 350);
    }
  }

  void _scheduleListen({int delayMs = 450}) {
    if (!shouldAutoListen || _isBusy || speechService.isSpeaking) return;
    _restartTimer?.cancel();
    _restartTimer = Timer(Duration(milliseconds: delayMs), () {
      _startListeningCycle();
    });
  }

  Future<void> _startListeningCycle() async {
    if (!shouldAutoListen ||
        _isBusy ||
        speechService.isListening ||
        speechService.isSpeaking) {
      return;
    }

    final started = await speechService.startHandsFreeListening(
      localeCode: repository.localeCode,
      onPartialResult: (words) {
        if (_disposed) return;
        _partialTranscript = words;
        notifyListeners();
      },
      onFinalResult: (words) {
        if (_disposed) return;
        _partialTranscript = '';
        notifyListeners();
        if (words.trim().isNotEmpty) {
          handleSpokenInput(
            words,
            bypassWakeCheck: !requireWakeWord || _sheetOpen || _isAwake,
          );
        } else {
          _handleSilentSessionEnd();
        }
      },
      onSessionEnded: _handleSilentSessionEnd,
    );

    if (!started && !_disposed) {
      if (speechService.permissionDenied) {
        _micAvailable = false;
        notifyListeners();
      } else {
        // Transient initialization/busy error: retry calmly instead of locking out.
        _silentCycles += 1;
        _scheduleListen(delayMs: _silentCycles > 3 ? 2000 : 1000);
      }
    }
  }

  void _handleSilentSessionEnd() {
    if (_disposed || _isBusy || speechService.isSpeaking) return;
    _partialTranscript = '';
    _silentCycles += 1;
    if (requireWakeWord && _isAwake && !_sheetOpen && _silentCycles >= 5) {
      _isAwake = false;
      _silentCycles = 0;
    }
    notifyListeners();
    if (shouldAutoListen) {
      final backoffMs = _silentCycles >= 4 ? 1600 : 750;
      _scheduleListen(delayMs: backoffMs);
    }
  }

  void _appendMessage(VoiceChatTurn turn) {
    _messages.add(turn);
    if (_messages.length > 24) {
      _messages.removeRange(0, _messages.length - 24);
    }
  }

  /// Processes a voice or quick-pill utterance and acts directly on the app.
  Future<void> handleSpokenInput(
    String rawText, {
    bool bypassWakeCheck = false,
  }) async {
    final cleaned = rawText.trim();
    if (cleaned.isEmpty || _isBusy || _disposed) return;

    var textToProcess = cleaned;
    var justWokeUp = false;

    if (requireWakeWord && !_isAwake && !_sheetOpen && !bypassWakeCheck) {
      final wake = VoiceIntentService.parseWakePhrase(cleaned);
      if (!wake.detected) {
        if (shouldAutoListen) {
          _scheduleListen(delayMs: 500);
        }
        return;
      }
      _isAwake = true;
      justWokeUp = true;
      _silentCycles = 0;
      textToProcess = wake.commandText;
    } else {
      _isAwake = true;
      _silentCycles = 0;
    }

    _restartTimer?.cancel();
    await speechService.stopListening();
    if (_disposed) return;

    final locale = repository.localeCode;

    if (textToProcess.isEmpty) {
      final greeting = VoiceIntentService.buildWakeGreeting(
        repository.medicalCard.seniorName,
        localeCode: locale,
      );
      _appendMessage(VoiceChatTurn(isUser: true, text: cleaned));
      _appendMessage(
        VoiceChatTurn(
          isUser: false,
          text: greeting,
          usedGemini: intentService.hasAiKey,
        ),
      );
      notifyListeners();

      await speechService.speakAndWait(greeting, localeCode: locale);
      if (!_disposed && shouldAutoListen) {
        _scheduleListen(delayMs: 350);
      }
      return;
    }

    _isBusy = true;
    _appendMessage(VoiceChatTurn(isUser: true, text: cleaned));
    notifyListeners();

    VoiceIntentPlan? resolvedPlan;
    String replyText = '';

    try {
      final elderContext = repository.buildVoiceContext(
        hasPendingConfirmation: _pendingPlan != null,
        pendingConfirmationSummary: _pendingPlan?.confirmLabel,
      );
      final plan = await intentService.resolveIntent(
        textToProcess,
        context: elderContext,
      );
      resolvedPlan = plan;
      if (_disposed) return;

      if (plan.actionType == VoiceActionType.confirmPending &&
          _pendingPlan != null) {
        final toConfirm = _pendingPlan!;
        _pendingPlan = null;
        final overrideReply = await repository.executeConfirmedVoicePlan(
          toConfirm,
          launchService: launchService,
        );
        replyText =
            overrideReply ?? VoiceIntentService.localizedConfirmReply(locale);
      } else if (plan.actionType == VoiceActionType.cancelPending &&
          _pendingPlan != null) {
        _pendingPlan = null;
        replyText = VoiceIntentService.localizedCancelReply(locale);
      } else {
        String? dynamicReply;
        if (!plan.requiresConfirmation) {
          dynamicReply = await repository.executeConfirmedVoicePlan(
            plan,
            launchService: launchService,
          );
        }
        if (_disposed) return;

        replyText = dynamicReply ?? plan.spokenReply;
        final userName = repository.medicalCard.seniorName;
        if (justWokeUp &&
            !replyText.toLowerCase().contains(userName.toLowerCase())) {
          final prefix = VoiceIntentService.tr(
            locale,
            en: 'Hi $userName!',
            hi: 'नमस्ते $userName!',
            ml: 'നമസ്കാരം $userName!',
            ta: 'வணக்கம் $userName!',
          );
          replyText = '$prefix $replyText';
        }

        if (plan.actionType == VoiceActionType.sleepAssistant) {
          if (requireWakeWord) {
            _isAwake = false;
          } else {
            _isPaused = true;
          }
        }
        _pendingPlan = plan.requiresConfirmation ? plan : null;
      }
    } catch (_) {
      replyText = VoiceIntentService.tr(
        locale,
        en: 'I am right here with you. Could you please say that again?',
        hi: 'मैं आपके साथ हूँ। कृपया एक बार फिर बोलिए।',
        ml: 'ഞാൻ ഇവിടെയുണ്ട്. ദയവായി ഒരിക്കൽ കൂടി പറയൂ.',
        ta: 'நான் இங்கே இருக்கிறேன். தயவுசெய்து மீண்டும் சொல்லுங்கள்.',
      );
    } finally {
      _isBusy = false;
    }

    if (_disposed) return;

    _appendMessage(
      VoiceChatTurn(
        isUser: false,
        text: replyText,
        usedGemini: resolvedPlan?.usedGemini ?? false,
      ),
    );
    notifyListeners();

    final activeLocaleAfterPlan =
        resolvedPlan?.replyLocaleCode ?? repository.localeCode;
    await speechService.speakAndWait(
      replyText,
      localeCode: activeLocaleAfterPlan,
    );

    if (!_disposed && shouldAutoListen) {
      final isCallOrSos = resolvedPlan != null &&
          (resolvedPlan.actionType == VoiceActionType.triggerSos ||
              resolvedPlan.actionType == VoiceActionType.callDaughter ||
              resolvedPlan.actionType == VoiceActionType.callPrimaryNeighbour ||
              resolvedPlan.actionType == VoiceActionType.callContact);
      if (isCallOrSos) {
        if (requireWakeWord &&
            resolvedPlan.actionType != VoiceActionType.triggerSos &&
            !_sheetOpen) {
          _isAwake = false;
        }
        _scheduleListen(delayMs: 1200);
      } else {
        _scheduleListen(delayMs: 380);
      }
    }
  }

  Future<void> confirmPendingFromUi() async {
    final plan = _pendingPlan;
    if (plan == null || _disposed) return;
    _pendingPlan = null;
    final overrideReply = await repository.executeConfirmedVoicePlan(
      plan,
      launchService: launchService,
    );
    final locale = repository.localeCode;
    final reply =
        overrideReply ?? VoiceIntentService.localizedConfirmReply(locale);
    _appendMessage(VoiceChatTurn(isUser: false, text: reply));
    notifyListeners();
    await speechService.speakAndWait(reply, localeCode: locale);
    if (!_disposed && shouldAutoListen) {
      _scheduleListen(delayMs: 380);
    }
  }

  Future<void> cancelPendingFromUi() async {
    if (_pendingPlan == null || _disposed) return;
    _pendingPlan = null;
    final locale = repository.localeCode;
    final reply = VoiceIntentService.localizedCancelReply(locale);
    _appendMessage(VoiceChatTurn(isUser: false, text: reply));
    notifyListeners();
    await speechService.speakAndWait(reply, localeCode: locale);
    if (!_disposed && shouldAutoListen) {
      _scheduleListen(delayMs: 380);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _restartTimer?.cancel();
    repository.removeListener(_onRepositoryChanged);
    super.dispose();
  }
}
