import 'package:wecare/domain/models/wecare_models.dart';

/// Offline-first Indian elder-fraud & live-call scam analyzer.
///
/// Never guarantees "100% Safe"; clean messages still include OTP/UPI PIN
/// caution advice.
class ScamDetectorService {
  const ScamDetectorService();

  static const List<String> _dangerPatterns = <String>[
    'kyc blocked',
    'kyc is blocked',
    'kyc suspended',
    'kyc is suspended',
    'bank kyc',
    'update kyc',
    'account freeze',
    'account blocked',
    'electricity cut',
    'power disconnected',
    'disconnection tonight',
    'digital arrest',
    'police case',
    'cbi',
    'customs',
    'fedex',
    'narcotics',
    'video call',
    'stay on call',
    'share otp',
    'otp',
    'enter pin',
    'upi pin',
    'receive cashback',
    'claim prize',
    'lottery',
    'bit.ly',
    'tinyurl',
    '.apk',
    'immediately',
    'urgent action',
  ];

  static const List<String> _cautionPatterns = <String>[
    'click link',
    'http://',
    'https://',
    'verify now',
    'refund',
    'cashback',
    'bank officer',
    'pension update',
    'aadhaar',
    'pan card',
  ];

  /// Analyzes an SMS, WhatsApp text, or spoken description of a phone call.
  ScamAnalysisResult analyze(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      return const ScamAnalysisResult(
        verdict: ScamVerdict.caution,
        headline: 'Please paste or speak what you received first.',
        advice:
            'If someone asks for an OTP, UPI PIN, or stays on a scary video call, hang up and call Daughter Meera or Neighbour Rajesh.',
        matchedPhrases: <String>[],
        inputText: '',
      );
    }

    final lower = trimmed.toLowerCase();
    final dangerMatches = <String>[];
    for (final pattern in _dangerPatterns) {
      if (lower.contains(pattern)) {
        dangerMatches.add(pattern);
      }
    }

    final cautionMatches = <String>[];
    for (final pattern in _cautionPatterns) {
      if (lower.contains(pattern) && !dangerMatches.contains(pattern)) {
        cautionMatches.add(pattern);
      }
    }

    final isDigitalArrest = lower.contains('digital arrest') ||
        lower.contains('police') ||
        lower.contains('cbi') ||
        lower.contains('customs') ||
        lower.contains('video call');

    final isUpiTrap = lower.contains('upi pin') ||
        lower.contains('enter pin') ||
        lower.contains('receive cashback');

    if (dangerMatches.isNotEmpty) {
      String advice =
          'Do not tap any link, do not share OTPs, and never enter your UPI PIN. Real banks, electricity boards, and police never ask for money or OTPs over SMS or video calls.';
      if (isDigitalArrest) {
        advice =
            'DANGER: Police and courts NEVER conduct "Digital Arrest" or investigations over WhatsApp/Skype video calls. Disconnect the call calmly and call Daughter Meera or Neighbour Rajesh.';
      } else if (isUpiTrap) {
        advice =
            'DANGER: You NEVER enter your UPI PIN to receive money or cashback. Entering a PIN sends money out of your bank account. Reject and close immediately.';
      }

      return ScamAnalysisResult(
        verdict: ScamVerdict.danger,
        headline: 'DANGER — LIKELY SCAM',
        advice: advice,
        matchedPhrases: <String>[...dangerMatches, ...cautionMatches],
        inputText: trimmed,
      );
    }

    if (cautionMatches.isNotEmpty) {
      return ScamAnalysisResult(
        verdict: ScamVerdict.caution,
        headline: 'BE CAREFUL — CHECK WITH FAMILY FIRST',
        advice:
            'This message contains links or banking requests. Ask Daughter Meera or your RWA coordinator before tapping anything or sharing any details.',
        matchedPhrases: cautionMatches,
        inputText: trimmed,
      );
    }

    return ScamAnalysisResult(
      verdict: ScamVerdict.noRedFlags,
      headline:
          'No scam red flags found — still NEVER share OTP or UPI PIN.',
      advice:
          'Even when a message looks normal, never share an OTP, bank PIN, or remote-access app code with anyone on phone or chat.',
      matchedPhrases: const <String>[],
      inputText: trimmed,
    );
  }
}
