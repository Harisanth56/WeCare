import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Platform-safe wrapper around flutter_tts & speech_to_text.
///
/// Gracefully handles missing plugin channels (e.g., unit/widget tests or
/// desktop without mic permissions) without throwing uncaught exceptions.
class VoiceSpeechService extends ChangeNotifier {
  VoiceSpeechService({bool enablePlatformPlugins = true})
      : _enablePlatformPlugins = enablePlatformPlugins;

  final bool _enablePlatformPlugins;
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();

  bool _isSpeaking = false;
  bool _isListening = false;
  bool _slowClearSpeech = true;
  String _lastSpokenText = '';

  bool get isSpeaking => _isSpeaking;
  bool get isListening => _isListening;
  bool get slowClearSpeech => _slowClearSpeech;
  String get lastSpokenText => _lastSpokenText;

  void setSlowClearSpeech(bool value) {
    _slowClearSpeech = value;
    notifyListeners();
  }

  Future<void> speak(String text, {String localeCode = 'en'}) async {
    _lastSpokenText = text;
    _isSpeaking = true;
    notifyListeners();

    if (!_enablePlatformPlugins) {
      _isSpeaking = false;
      notifyListeners();
      return;
    }

    try {
      await _tts.stop();
      await _tts.setSpeechRate(_slowClearSpeech ? 0.42 : 0.50);
      await _tts.setPitch(1.0);
      await _tts.setLanguage(_ttsLocale(localeCode));
      await _tts.speak(text);
    } catch (_) {
      // Safe fallback on headless tests or unsupported hosts.
    } finally {
      _isSpeaking = false;
      notifyListeners();
    }
  }

  Future<void> stopSpeaking() async {
    _isSpeaking = false;
    notifyListeners();
    if (!_enablePlatformPlugins) return;
    try {
      await _tts.stop();
    } catch (_) {}
  }

  Future<bool> startListening({
    required ValueChanged<String> onResult,
    String localeCode = 'en',
  }) async {
    if (!_enablePlatformPlugins) {
      return false;
    }

    try {
      final available = await _stt.initialize();
      if (!available) {
        return false;
      }
      _isListening = true;
      notifyListeners();
      await _stt.listen(
        listenOptions: SpeechListenOptions(localeId: _sttLocale(localeCode)),
        onResult: (result) {
          onResult(result.recognizedWords);
          if (result.finalResult) {
            _isListening = false;
            notifyListeners();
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

  Future<void> stopListening() async {
    _isListening = false;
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
