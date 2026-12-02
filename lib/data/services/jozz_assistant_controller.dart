import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/data/services/voice_intent_service.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';

/// Global hands-free AI companion controller ("Jozz").
///
/// Runs continuously in the background while the app is open:
/// - Standby mode listens quietly for "Jozz" / "Hey Jozz".
/// - On wake word, responds with "Hi {username}..." and enters active
///   multi-turn conversation mode (no need to repeat the wake word).
/// - Executes every WeCare feature, medicine schedule action, and device
///   contact call without requiring button clicks.
class JozzAssistantController extends ChangeNotifier {
  JozzAssistantController({
    required this.repository,
    required this.intentService,
    required this.speechService,
    required this.launchService,
  }) {
    _messages.add(
      VoiceChatTurn(
        isUser: false,
        text:
            'Hi ${repository.medicalCard.seniorName}! Say "Hey Jozz" anytime—no button clicks needed.',
        usedGemini: intentService.hasGeminiKey,
      ),
    );
    repository.addListener(_onRepositoryChanged);
  }

  final EcosystemRepository repository;
  final VoiceIntentService intentService;
  final VoiceSpeechService speechService;
  final ExternalLaunchService launchService;

  final List<VoiceChatTurn> _messages = <VoiceChatTurn>[];
  VoiceIntentPlan? _pendingPlan;
  String _partialTranscript = '';
  bool _isAwake = false;
  bool _isBusy = false;
  bool _isPaused = false;
  bool _micAvailable = true;
  bool _started = false;
  bool _disposed = false;
  int _silentAwakeCycles = 0;
  Timer? _restartTimer;

  List<VoiceChatTurn> get messages => List.unmodifiable(_messages);
  VoiceIntentPlan? get pendingPlan => _pendingPlan;
  String get partialTranscript => _partialTranscript;
  bool get isAwake => _isAwake;
  bool get isBusy => _isBusy;
  bool get isPaused => _isPaused;
  bool get micAvailable => _micAvailable;

  bool get shouldAutoListen =>
      !_disposed &&
      !_isPaused &&
      _micAvailable &&
      speechService.platformEnabled &&
      repository.authStage == AuthEntryStage.authenticated &&
      repository.activeRole == AppRole.senior;

  void _onRepositoryChanged() {
    if (_disposed) return;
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
    _scheduleListen(delayMs: 350);
  }

  Future<void> togglePaused() async {
    _isPaused = !_isPaused;
    _restartTimer?.cancel();
    if (_isPaused) {
      _isAwake = false;
      await speechService.stopListening();
      await speechService.stopSpeaking();
    } else {
      _micAvailable = true;
      _started = true;
      _scheduleListen(delayMs: 250);
    }
    notifyListeners();
  }

  /// Wakes Jozz manually (e.g. if user taps the bar) and greets by name.
  Future<void> wakeWithGreeting() async {
    if (_disposed || _isBusy) return;
    _isPaused = false;
    _micAvailable = true;
    _isAwake = true;
    _silentAwakeCycles = 0;
    _restartTimer?.cancel();
    await speechService.stopListening();

    final greeting =
        VoiceIntentService.buildWakeGreeting(repository.medicalCard.seniorName);
    _appendMessage(
      VoiceChatTurn(
        isUser: false,
        text: greeting,
        usedGemini: intentService.hasGeminiKey,
      ),
    );
    notifyListeners();

    await speechService.speakAndWait(
      greeting,
      localeCode: repository.localeCode,
    );
    if (!_disposed && shouldAutoListen) {
      _scheduleListen(delayMs: 250);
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
          handleSpokenInput(words);
        } else {
          _handleSilentSessionEnd();
        }
      },
      onSessionEnded: _handleSilentSessionEnd,
    );

    if (!started && !_disposed) {
      _micAvailable = false;
      notifyListeners();
    }
  }

  void _handleSilentSessionEnd() {
    if (_disposed || _isBusy || speechService.isSpeaking) return;
    _partialTranscript = '';
    if (_isAwake) {
      _silentAwakeCycles += 1;
      // After two quiet listening windows in active mode, return to standby
      // wake-word listening so Jozz stays ready for "Hey Jozz".
      if (_silentAwakeCycles >= 2) {
        _isAwake = false;
        _silentAwakeCycles = 0;
      }
    }
    notifyListeners();
    if (shouldAutoListen) {
      _scheduleListen(delayMs: 550);
    }
  }

  void _appendMessage(VoiceChatTurn turn) {
    _messages.add(turn);
    if (_messages.length > 24) {
      _messages.removeRange(0, _messages.length - 24);
    }
  }

  /// Processes a voice or typed utterance. When [bypassWakeCheck] is false and
  /// Jozz is in standby, ignores speech that does not contain the "Jozz" wake
  /// word and keeps listening quietly.
  Future<void> handleSpokenInput(
    String rawText, {
    bool bypassWakeCheck = false,
  }) async {
    final cleaned = rawText.trim();
    if (cleaned.isEmpty || _isBusy || _disposed) return;

    var textToProcess = cleaned;
    var justWokeUp = false;

    if (!_isAwake && !bypassWakeCheck) {
      final wake = VoiceIntentService.parseWakePhrase(cleaned);
      if (!wake.detected) {
        if (shouldAutoListen) {
          _scheduleListen(delayMs: 400);
        }
        return;
      }
      _isAwake = true;
      justWokeUp = true;
      _silentAwakeCycles = 0;
      textToProcess = wake.commandText;
    } else {
      _isAwake = true;
      _silentAwakeCycles = 0;
    }

    _restartTimer?.cancel();
    await speechService.stopListening();
    if (_disposed) return;

    // Wake word spoken alone ("Hey Jozz"): greet warmly by name and stay awake.
    if (textToProcess.isEmpty) {
      final userName = repository.medicalCard.seniorName;
      final greeting = VoiceIntentService.buildWakeGreeting(userName);
      _appendMessage(VoiceChatTurn(isUser: true, text: cleaned));
      _appendMessage(
        VoiceChatTurn(
          isUser: false,
          text: greeting,
          usedGemini: intentService.hasGeminiKey,
        ),
      );
      notifyListeners();

      await speechService.speakAndWait(
        greeting,
        localeCode: repository.localeCode,
      );
      if (!_disposed && shouldAutoListen) {
        _scheduleListen(delayMs: 250);
      }
      return;
    }

    _isBusy = true;
    _appendMessage(VoiceChatTurn(isUser: true, text: cleaned));
    notifyListeners();

    final elderContext = repository.buildVoiceContext(
      hasPendingConfirmation: _pendingPlan != null,
      pendingConfirmationSummary: _pendingPlan?.confirmLabel,
    );
    final plan = await intentService.resolveIntent(
      textToProcess,
      context: elderContext,
    );
    if (_disposed) return;

    // Handle verbal confirmation of pending action.
    if (plan.actionType == VoiceActionType.confirmPending &&
        _pendingPlan != null) {
      final toConfirm = _pendingPlan!;
      _pendingPlan = null;
      _isBusy = false;
      final overrideReply = await repository.executeConfirmedVoicePlan(
        toConfirm,
        launchService: launchService,
      );
      final reply = overrideReply ?? plan.spokenReply;
      _appendMessage(VoiceChatTurn(isUser: false, text: reply));
      notifyListeners();
      await speechService.speakAndWait(
        reply,
        localeCode: repository.localeCode,
      );
      if (!_disposed && shouldAutoListen) {
        _scheduleListen(delayMs: 250);
      }
      return;
    }

    if (plan.actionType == VoiceActionType.cancelPending &&
        _pendingPlan != null) {
      _pendingPlan = null;
      _isBusy = false;
      _appendMessage(VoiceChatTurn(isUser: false, text: plan.spokenReply));
      notifyListeners();
      await speechService.speakAndWait(
        plan.spokenReply,
        localeCode: repository.localeCode,
      );
      if (!_disposed && shouldAutoListen) {
        _scheduleListen(delayMs: 250);
      }
      return;
    }

    String? dynamicReply;
    if (!plan.requiresConfirmation) {
      dynamicReply = await repository.executeConfirmedVoicePlan(
        plan,
        launchService: launchService,
      );
    }
    if (_disposed) return;

    var finalReply = dynamicReply ?? plan.spokenReply;
    final userName = repository.medicalCard.seniorName;
    if (justWokeUp &&
        !finalReply.toLowerCase().contains(userName.toLowerCase())) {
      finalReply = 'Hi $userName! $finalReply';
    }

    if (plan.actionType == VoiceActionType.sleepAssistant) {
      _isAwake = false;
    }

    _isBusy = false;
    _pendingPlan = plan.requiresConfirmation ? plan : null;
    _appendMessage(
      VoiceChatTurn(
        isUser: false,
        text: finalReply,
        usedGemini: plan.usedGemini,
      ),
    );
    notifyListeners();

    await speechService.speakAndWait(
      finalReply,
      localeCode: repository.localeCode,
    );

    if (!_disposed &&
        shouldAutoListen &&
        plan.actionType != VoiceActionType.triggerSos &&
        plan.actionType != VoiceActionType.callDaughter &&
        plan.actionType != VoiceActionType.callPrimaryNeighbour &&
        plan.actionType != VoiceActionType.callContact) {
      _scheduleListen(delayMs: 250);
    } else if (!_disposed && shouldAutoListen) {
      // After launching an external call or SOS, return to standby after a brief
      // settle delay so "Hey Jozz, I am safe" remains available hands-free.
      if (plan.actionType != VoiceActionType.triggerSos) {
        _isAwake = false;
      }
      _scheduleListen(delayMs: 1200);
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
    final reply = overrideReply ?? 'Done! Your request has been sent safely.';
    _appendMessage(VoiceChatTurn(isUser: false, text: reply));
    notifyListeners();
    await speechService.speakAndWait(
      reply,
      localeCode: repository.localeCode,
    );
    if (!_disposed && shouldAutoListen) {
      _scheduleListen(delayMs: 250);
    }
  }

  Future<void> cancelPendingFromUi() async {
    if (_pendingPlan == null || _disposed) return;
    _pendingPlan = null;
    const reply = 'No problem at all—cancelled. Nothing was sent.';
    _appendMessage(const VoiceChatTurn(isUser: false, text: reply));
    notifyListeners();
    await speechService.speakAndWait(
      reply,
      localeCode: repository.localeCode,
    );
    if (!_disposed && shouldAutoListen) {
      _scheduleListen(delayMs: 250);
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
