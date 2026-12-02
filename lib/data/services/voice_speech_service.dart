import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Platform-safe wrapper around flutter_tts & speech_to_text.
///
/// Handles Web vs Mobile speech-rate differences, selects natural/neural voices
/// when available, normalizes symbols/acronyms (₹, UPI, SMS, ✓), supports
/// hands-free continuous dictation with silence pause detection, and safely
/// falls back in headless tests.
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
  String _lastSpokenText = '';
  String _liveTranscript = '';
  String _activeVoiceName = 'Auto (Best Available)';
  List<Map<String, String>> _cachedVoices = <Map<String, String>>[];
  Map<String, String>? _preferredVoice;
  Completer<void>? _speakCompleter;
  VoidCallback? _onSessionEnded;
  bool _currentSessionSubmitted = false;

  bool get platformEnabled => _enablePlatformPlugins;
  bool get isSpeaking => _isSpeaking;
  bool get isListening => _isListening;
  bool get slowClearSpeech => _slowClearSpeech;
  String get lastSpokenText => _lastSpokenText;
  String get liveTranscript => _liveTranscript;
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
      _tts.awaitSpeakCompletion(true);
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

      final pool = matching.isNotEmpty ? matching : voices;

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

      pool.sort((a, b) => scoreVoice(b).compareTo(scoreVoice(a)));
      final chosen = pool.first;
      await _tts.setVoice(chosen);
      _activeVoiceName = chosen['name'] ?? 'Auto';
    } catch (_) {
      // Fallback safely to default engine voice.
    }
  }

  /// Speaks [text] and resolves once speech finishes (or safely times out) so
  /// hands-free microphones never pick up Voice Mitr's own voice.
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

    final ttsLocale = _ttsLocale(localeCode);
    final speechRate = kIsWeb
        ? (_slowClearSpeech ? 0.94 : 1.02)
        : (_slowClearSpeech ? 0.47 : 0.53);

    _completeSpeakWaiter();
    final waiter = Completer<void>();
    _speakCompleter = waiter;

    try {
      await _tts.stop();
      await _tts.setLanguage(ttsLocale);
      await _pickBestVoice(ttsLocale);
      await _tts.setSpeechRate(speechRate);
      await _tts.setPitch(1.03);
      await _tts.setVolume(1.0);
      await _tts.speak(cleaned);
      // Wait for completion handler or safety timeout based on word count.
      final maxWaitSeconds = (cleaned.split(' ').length * 0.65).ceil().clamp(3, 18);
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

  /// Starts hands-free streaming listening with automatic silence detection.
  /// No separate "Record" or "Stop" button tap is required to submit speech.
  Future<bool> startHandsFreeListening({
    required ValueChanged<String> onPartialResult,
    required ValueChanged<String> onFinalResult,
    VoidCallback? onSessionEnded,
    String localeCode = 'en',
  }) async {
    if (!_enablePlatformPlugins) {
      return false;
    }

    _onSessionEnded = onSessionEnded;
    _currentSessionSubmitted = false;

    try {
      await stopSpeaking();
      if (!_sttInitialized) {
        _sttInitialized = await _stt.initialize(
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') {
              if (_isListening) {
                _isListening = false;
                notifyListeners();
                if (!_currentSessionSubmitted) {
                  _onSessionEnded?.call();
                }
              }
            }
          },
          onError: (_) {
            if (_isListening) {
              _isListening = false;
              notifyListeners();
              if (!_currentSessionSubmitted) {
                _onSessionEnded?.call();
              }
            }
          },
        );
      }
      if (!_sttInitialized) {
        return false;
      }

      _liveTranscript = '';
      _isListening = true;
      notifyListeners();

      await _stt.listen(
        listenOptions: SpeechListenOptions(
          localeId: _sttLocale(localeCode),
          partialResults: true,
          listenMode: ListenMode.dictation,
          cancelOnError: false,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(milliseconds: 1400),
        ),
        onResult: (result) {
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
    } catch (_) {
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
    _onSessionEnded = null;
    _isListening = false;
    _liveTranscript = '';
    notifyListeners();
    if (!_enablePlatformPlugins) return;
    try {
      await _stt.stop();
    } catch (_) {}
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
