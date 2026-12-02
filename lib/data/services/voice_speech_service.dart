import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Platform-safe hands-free Speech-to-Text & Text-to-Speech engine.
///
/// Built to handle Android/iOS audio-focus handoffs cleanly between speaking
/// and continuous listening, separates permission denial from transient STT
/// silence timeouts, and safely disables plugins in headless tests.
class VoiceSpeechService extends ChangeNotifier {
  VoiceSpeechService({bool enablePlatformPlugins = true})
      : _enablePlatformPlugins = enablePlatformPlugins {
    if (_enablePlatformPlugins) {
      _wireTtsCallbacks();
    }
  }

  final bool _enablePlatformPlugins;
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();

  bool _isSpeaking = false;
  bool _isListening = false;
  bool _slowClearSpeech = true;
  bool _sttInitialized = false;
  bool _permissionDenied = false;
  String _lastSpokenText = '';
  String _liveTranscript = '';
  String _lastSttError = '';
  String _activeVoiceName = 'Auto (Best Available)';
  List<Map<String, String>> _cachedVoices = <Map<String, String>>[];
  Map<String, String>? _preferredVoice;

  Completer<void>? _speakCompleter;
  VoidCallback? _onSessionEnded;
  ValueChanged<String>? _activeOnFinalResult;
  bool _currentSessionSubmitted = false;
  int _listenGeneration = 0;

  bool get platformEnabled => _enablePlatformPlugins;
  bool get isSpeaking => _isSpeaking;
  bool get isListening => _isListening;
  bool get slowClearSpeech => _slowClearSpeech;
  bool get permissionDenied => _permissionDenied;
  String get lastSpokenText => _lastSpokenText;
  String get liveTranscript => _liveTranscript;
  String get lastSttError => _lastSttError;
  String get activeVoiceName => _activeVoiceName;
  List<Map<String, String>> get cachedVoices => List.unmodifiable(_cachedVoices);

  void _completeSpeakWaiter() {
    final completer = _speakCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
    _speakCompleter = null;
  }

  void _wireTtsCallbacks() {
    try {
      // Keep awaitSpeakCompletion(false) and rely strictly on our completion/
      // error/cancel handlers so speakAndWait never double-waits on Android.
      _tts.awaitSpeakCompletion(false);
      _tts.setCompletionHandler(() {
        _isSpeaking = false;
        _completeSpeakWaiter();
        notifyListeners();
      });
      _tts.setCancelHandler(() {
        _isSpeaking = false;
        _completeSpeakWaiter();
        notifyListeners();
      });
      _tts.setErrorHandler((_) {
        _isSpeaking = false;
        _completeSpeakWaiter();
        notifyListeners();
      });
    } catch (_) {
      // Ignore if platform implementation doesn't support handlers.
    }
  }

  void setSlowClearSpeech(bool value) {
    _slowClearSpeech = value;
    notifyListeners();
  }

  Future<void> setPreferredVoice(Map<String, String>? voice) async {
    _preferredVoice = voice;
    _activeVoiceName = voice?['name'] ?? 'Auto (Best Available)';
    notifyListeners();
  }

  /// Normalizes currency, symbols, and acronyms so TTS sounds warm & natural.
  @visibleForTesting
  static String cleanTextForSpeech(String raw) {
    var text = raw;
    text = text.replaceAllMapped(
      RegExp(r'₹\s*([0-9,]+)'),
      (m) => '${m.group(1)} rupees',
    );
    text = text
        .replaceAll('₹', 'rupees ')
        .replaceAll('✓', 'done')
        .replaceAll('•', ', ')
        .replaceAll('—', ', ')
        .replaceAll('→', ' to ')
        .replaceAll('←', '')
        .replaceAll('🔊', '')
        .replaceAll('🔒', '')
        .replaceAll(RegExp(r'\bUPI\b'), 'U P I')
        .replaceAll(RegExp(r'\bSMS\b'), 'S M S')
        .replaceAll(RegExp(r'\bSOS\b'), 'S O S')
        .replaceAll(RegExp(r'\bKYC\b'), 'K Y C')
        .replaceAll(RegExp(r'\bRWA\b'), 'R W A')
        .replaceAll(RegExp(r'\bOTP\b'), 'O T P')
        .replaceAll(RegExp(r'\bPIN\b'), 'pin')
        .replaceAll(RegExp(r'\bBP\b'), 'blood pressure');
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Future<void> _pickBestVoice(String targetLocale) async {
    if (!_enablePlatformPlugins) return;
    try {
      final rawVoices = await _tts.getVoices;
      if (rawVoices is! List) return;

      final voices = rawVoices
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (v) => v.map(
              (k, val) => MapEntry(k.toString(), val?.toString() ?? ''),
            ),
          )
          .where((v) => (v['name'] ?? '').isNotEmpty)
          .toList();

      _cachedVoices = voices;
      if (voices.isEmpty) return;

      if (_preferredVoice != null) {
        await _tts.setVoice(_preferredVoice!);
        _activeVoiceName = _preferredVoice!['name'] ?? _activeVoiceName;
        return;
      }

      final langPrefix = targetLocale.split('-').first.toLowerCase();
      final matching = voices.where((v) {
        final loc = (v['locale'] ?? '').toLowerCase();
        return loc.startsWith(langPrefix);
      }).toList();

      // Never force an unrelated language voice (e.g. picking another locale)
      // when the active language voice isn't listed; let setLanguage handle it.
      if (matching.isEmpty) {
        _activeVoiceName = 'System ($targetLocale)';
        return;
      }

      int scoreVoice(Map<String, String> v) {
        final name = (v['name'] ?? '').toLowerCase();
        final loc = (v['locale'] ?? '').toLowerCase();
        var score = 0;
        if (loc == targetLocale.toLowerCase()) score += 30;
        if (name.contains('natural') || name.contains('neural')) score += 60;
        if (name.contains('online')) score += 45;
        if (name.contains('google')) score += 35;
        if (name.contains('neerja') ||
            name.contains('swara') ||
            name.contains('sobhana') ||
            name.contains('pallavi') ||
            name.contains('aria') ||
            name.contains('jenny') ||
            name.contains('sonia') ||
            name.contains('libby') ||
            name.contains('samantha')) {
          score += 25;
        }
        if (name.contains('espeak') || name.contains('david')) score -= 40;
        return score;
      }

      matching.sort((a, b) => scoreVoice(b).compareTo(scoreVoice(a)));
      final chosen = matching.first;
      await _tts.setVoice(chosen);
      _activeVoiceName = chosen['name'] ?? 'Auto';
    } catch (_) {
      // Fallback safely to default engine voice.
    }
  }

  /// Speaks [text] and resolves once speech finishes so hands-free microphones
  /// never hear the assistant's own voice.
  Future<void> speakAndWait(String text, {String localeCode = 'en'}) async {
    final cleaned = cleanTextForSpeech(text);
    if (cleaned.isEmpty) return;

    _lastSpokenText = cleaned;
    _isSpeaking = true;
    notifyListeners();

    if (!_enablePlatformPlugins) {
      _isSpeaking = false;
      notifyListeners();
      return;
    }

    // Ensure STT completely releases Android audio focus before TTS speaks.
    if (_isListening || _stt.isListening) {
      await stopListening();
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }

    final ttsLocale = _ttsLocale(localeCode);
    final speechRate = kIsWeb
        ? (_slowClearSpeech ? 0.94 : 1.02)
        : (_slowClearSpeech ? 0.48 : 0.54);

    _completeSpeakWaiter();
    final waiter = Completer<void>();
    _speakCompleter = waiter;

    try {
      await _tts.stop();
      var chosenLocale = ttsLocale;
      try {
        final dynamic available = await _tts.isLanguageAvailable(ttsLocale);
        if (available == false && ttsLocale != 'en-IN') {
          chosenLocale = 'en-IN';
        }
      } catch (_) {}
      await _tts.setLanguage(chosenLocale);
      await _pickBestVoice(chosenLocale);
      await _tts.setSpeechRate(speechRate);
      await _tts.setPitch(1.03);
      await _tts.setVolume(1.0);
      await _tts.speak(cleaned);
      final maxWaitSeconds =
          (cleaned.split(' ').length * 0.65).ceil().clamp(3, 15);
      await waiter.future.timeout(
        Duration(seconds: maxWaitSeconds),
        onTimeout: () {},
      );
    } catch (_) {
      // Ignore TTS runtime errors gracefully.
    } finally {
      _isSpeaking = false;
      _completeSpeakWaiter();
      notifyListeners();
    }
  }

  Future<void> speak(String text, {String localeCode = 'en'}) async {
    await speakAndWait(text, localeCode: localeCode);
  }

  Future<void> stopSpeaking() async {
    _isSpeaking = false;
    _completeSpeakWaiter();
    notifyListeners();
    if (!_enablePlatformPlugins) return;
    try {
      await _tts.stop();
    } catch (_) {}
  }

  void _finishListeningSession(int gen) {
    if (gen != _listenGeneration || !_isListening) return;
    _isListening = false;
    final pendingWords = _liveTranscript.trim();
    notifyListeners();
    if (!_currentSessionSubmitted) {
      if (pendingWords.isNotEmpty) {
        _currentSessionSubmitted = true;
        _activeOnFinalResult?.call(pendingWords);
      } else {
        _onSessionEnded?.call();
      }
    }
  }

  /// Starts hands-free continuous dictation with silence detection.
  Future<bool> startHandsFreeListening({
    required ValueChanged<String> onPartialResult,
    required ValueChanged<String> onFinalResult,
    VoidCallback? onSessionEnded,
    String localeCode = 'en',
  }) async {
    if (!_enablePlatformPlugins) {
      return false;
    }

    _listenGeneration += 1;
    final currentGen = _listenGeneration;
    _onSessionEnded = onSessionEnded;
    _activeOnFinalResult = onFinalResult;
    _currentSessionSubmitted = false;
    _lastSttError = '';

    try {
      await stopSpeaking();
      if (!_sttInitialized) {
        _sttInitialized = await _stt.initialize(
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') {
              _finishListeningSession(_listenGeneration);
            }
          },
          onError: (error) {
            final msg = error.errorMsg.toLowerCase();
            _lastSttError = error.errorMsg;
            if (msg.contains('permission')) {
              _permissionDenied = true;
            }
            _finishListeningSession(_listenGeneration);
          },
        );
      }
      if (!_sttInitialized) {
        return false;
      }

      if (_stt.isListening) {
        try {
          await _stt.cancel();
          await Future<void>.delayed(const Duration(milliseconds: 120));
        } catch (_) {}
      }

      final resolvedLocale = await _resolveSttLocaleId(localeCode);
      _permissionDenied = false;
      _liveTranscript = '';
      _isListening = true;
      notifyListeners();

      await _stt.listen(
        listenOptions: SpeechListenOptions(
          localeId: resolvedLocale,
          partialResults: true,
          listenMode: ListenMode.dictation,
          cancelOnError: false,
          listenFor: const Duration(seconds: 45),
          pauseFor: const Duration(milliseconds: 1800),
        ),
        onResult: (result) {
          if (currentGen != _listenGeneration) return;
          final words = result.recognizedWords.trim();
          _liveTranscript = words;
          notifyListeners();
          onPartialResult(words);
          if (result.finalResult && !_currentSessionSubmitted) {
            _currentSessionSubmitted = true;
            _isListening = false;
            notifyListeners();
            if (words.isNotEmpty) {
              onFinalResult(words);
            } else {
              _onSessionEnded?.call();
            }
          }
        },
      );
      return true;
    } catch (e) {
      _lastSttError = e.toString();
      _isListening = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> startListening({
    required ValueChanged<String> onResult,
    String localeCode = 'en',
  }) {
    return startHandsFreeListening(
      onPartialResult: onResult,
      onFinalResult: onResult,
      localeCode: localeCode,
    );
  }

  Future<void> stopListening() async {
    _listenGeneration += 1;
    _onSessionEnded = null;
    _activeOnFinalResult = null;
    _isListening = false;
    _liveTranscript = '';
    notifyListeners();
    if (!_enablePlatformPlugins) return;
    try {
      await _stt.cancel();
    } catch (_) {
      try {
        await _stt.stop();
      } catch (_) {}
    }
  }

  String _ttsLocale(String code) {
    switch (code) {
      case 'hi':
        return 'hi-IN';
      case 'ml':
        return 'ml-IN';
      case 'ta':
        return 'ta-IN';
      default:
        return 'en-IN';
    }
  }

  Future<String?> _resolveSttLocaleId(String code) async {
    final desired = _sttLocale(code);
    try {
      final locales = await _stt.locales();
      if (locales.isEmpty) return desired;
      final desiredNorm = desired.replaceAll('-', '_').toLowerCase();
      for (final loc in locales) {
        if (loc.localeId.replaceAll('-', '_').toLowerCase() == desiredNorm) {
          return loc.localeId;
        }
      }
      final prefix = code.toLowerCase();
      for (final loc in locales) {
        if (loc.localeId.toLowerCase().startsWith(prefix)) {
          return loc.localeId;
        }
      }
      return null; // Fall back to device system default locale cleanly.
    } catch (_) {
      return desired;
    }
  }

  String _sttLocale(String code) {
    switch (code) {
      case 'hi':
        return 'hi_IN';
      case 'ml':
        return 'ml_IN';
      case 'ta':
        return 'ta_IN';
      default:
        return 'en_IN';
    }
  }
}
