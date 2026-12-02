import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';
import 'package:wecare/l10n/app_localizations.dart';
import 'package:wecare/ui/core/wecare_theme.dart';
import 'package:wecare/ui/core/wecare_widgets.dart';

/// Pillar 4: Scam Shield ("Is This Safe?") + Risk-Free ₹0 UPI Sandbox.
class SafeDigitalHelperScreen extends StatefulWidget {
  const SafeDigitalHelperScreen({
    super.key,
    required this.repository,
    required this.speechService,
  });

  final EcosystemRepository repository;
  final VoiceSpeechService speechService;

  @override
  State<SafeDigitalHelperScreen> createState() =>
      _SafeDigitalHelperScreenState();
}

class _SafeDigitalHelperScreenState extends State<SafeDigitalHelperScreen> {
  final TextEditingController _textController = TextEditingController();
  String? _upiFeedback;
  bool _upiTrapRejected = false;

  static const _scenarios = <(String label, String text)>[
    (
      'Bank KYC Blocked',
      'Dear Customer, your Bank KYC is blocked! Click link immediately bit.ly/kyc-99 and share OTP to avoid account freeze.',
    ),
    (
      'Electricity Cut Tonight',
      'Urgent: Your electricity power disconnected tonight at 9:30 PM. Call officer and share OTP to update bill.',
    ),
    (
      'Digital Arrest Video Call',
      'Someone on video call says they are CBI police officer and my Aadhaar has a customs narcotics case, stay on call for digital arrest.',
    ),
    (
      'Wrong UPI Cashback',
      'Congratulations! Enter UPI PIN to receive cashback of ₹2,000 in your bank account.',
    ),
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _analyze(String input) {
    _textController.text = input;
    final res = widget.repository.runScamAnalysis(input);
    widget.speechService.speak(
      '${res.headline}. ${res.advice}',
      localeCode: widget.repository.localeCode,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = widget.repository.lastScamAnalysis;
    final showUpiTab = widget.repository.showUpiSandboxTab;

    return Column(
      children: [
        SeniorSubPageHeader(
          title: l10n.tileSafety,
          onBackHome: () =>
              widget.repository.setSeniorSubRoute(SeniorSubRoute.home),
          speechService: widget.speechService,
          localeCode: widget.repository.localeCode,
          readSummary:
              '${l10n.scamShieldTitle}. Or practice UPI safely with zero real money.',
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton(
                      onPressed: () =>
                          widget.repository.setShowUpiSandboxTab(false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: !showUpiTab
                            ? WeCareColors.calmIndigo
                            : WeCareColors.cardWhite,
                        foregroundColor: !showUpiTab
                            ? Colors.white
                            : WeCareColors.charcoalInk,
                        side: const BorderSide(
                          color: WeCareColors.calmIndigo,
                          width: 1.5,
                        ),
                      ),
                      child: const Text('Check Scam SMS / Call'),
                    ),
                    ElevatedButton(
                      onPressed: () =>
                          widget.repository.setShowUpiSandboxTab(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: showUpiTab
                            ? WeCareColors.calmIndigo
                            : WeCareColors.cardWhite,
                        foregroundColor: showUpiTab
                            ? Colors.white
                            : WeCareColors.charcoalInk,
                        side: const BorderSide(
                          color: WeCareColors.calmIndigo,
                          width: 1.5,
                        ),
                      ),
                      child: Text(l10n.upiSandboxTitle),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (!showUpiTab) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: WeCareColors.cardWhite,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: WeCareColors.warmBorder,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.scamShieldTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _textController,
                          maxLines: 3,
                          style: const TextStyle(fontSize: 18),
                          decoration: const InputDecoration(
                            labelText: 'SMS or phone call text to check',
                            hintText:
                                'Paste SMS or type what a caller said on phone...',
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => _analyze(_textController.text),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: WeCareColors.calmIndigo,
                          ),
                          icon: const Icon(Icons.shield_rounded, size: 26),
                          label: Text(l10n.scamCheckButton),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Test Real Indian Scam Scenarios:',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _scenarios.map((item) {
                            return ActionChip(
                              onPressed: () => _analyze(item.$2),
                              backgroundColor: WeCareColors.indigoSoftBg,
                              side: const BorderSide(
                                color: WeCareColors.calmIndigo,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              label: Text(
                                item.$1,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: WeCareColors.calmIndigo,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  if (result != null) ...[
                    const SizedBox(height: 16),
                    _ScamVerdictCard(
                      result: result,
                      speechService: widget.speechService,
                      localeCode: widget.repository.localeCode,
                    ),
                  ],
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: WeCareColors.indigoSoftBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: WeCareColors.calmIndigo,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.upiSandboxTitle,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: WeCareColors.calmIndigo,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.upiSandboxNote,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: WeCareColors.charcoalInk,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Safe Practice Card
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: WeCareColors.cardWhite,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: WeCareColors.deepSageAccessible,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Lesson 1: Safe Shop QR Payment',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Verified Name: Sree Krishna Pharmacy • Amount: ₹0 Practice',
                                style: TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 10),
                              ElevatedButton.icon(
                                onPressed: () {
                                  widget.repository.recordUpiPracticeSuccess();
                                  setState(() {
                                    _upiFeedback =
                                        'Great job! Shop name matched "Sree Krishna Pharmacy" and ₹0 practice payment succeeded.';
                                  });
                                },
                                icon: const Icon(Icons.qr_code_2_rounded),
                                label: const Text(
                                  'Practice Safe ₹0 Pay to Pharmacy',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Cashback PIN Trap Lesson
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: WeCareColors.sosSoftBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: WeCareColors.sosCrimson,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Lesson 2: Spot & Reject a Cashback PIN Trap!',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: WeCareColors.sosCrimsonDark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Pop-up says: "You won ₹2,000 Cashback! Enter your UPI PIN to receive money."',
                                style: TextStyle(fontSize: 17),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      widget.repository
                                          .recordUpiPracticeSuccess();
                                      setState(() {
                                        _upiTrapRejected = true;
                                        _upiFeedback =
                                            'Excellent! You NEVER enter a UPI PIN to receive money. You rejected the trap safely!';
                                      });
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          WeCareColors.deepSageAccessible,
                                    ),
                                    icon: const Icon(Icons.block_rounded),
                                    label: Text(
                                      _upiTrapRejected
                                          ? 'Trap Rejected ✓'
                                          : 'Reject & Close (Safe Choice)',
                                    ),
                                  ),
                                  OutlinedButton(
                                    onPressed: () {
                                      setState(() {
                                        _upiFeedback =
                                            'Watch out! Entering a PIN to "receive cashback" actually SENDS money out of your bank. Always tap Reject!';
                                      });
                                    },
                                    child: const Text('Enter PIN (Test Trap)'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (_upiFeedback != null) ...[
                          const SizedBox(height: 14),
                          Semantics(
                            container: true,
                            liveRegion: true,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: WeCareColors.sageSoftBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: WeCareColors.deepSageAccessible,
                                ),
                              ),
                              child: Text(
                                _upiFeedback!,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => widget.repository.setSeniorSubRoute(
                            SeniorSubRoute.silverWisdom,
                          ),
                          icon: const Icon(Icons.group_rounded),
                          label: const Text(
                            'Practice Together with a Youth Volunteer',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ScamVerdictCard extends StatelessWidget {
  const _ScamVerdictCard({
    required this.result,
    required this.speechService,
    required this.localeCode,
  });

  final ScamAnalysisResult result;
  final VoiceSpeechService speechService;
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final isDanger = result.verdict == ScamVerdict.danger;
    final isCaution = result.verdict == ScamVerdict.caution;

    final borderColor = isDanger
        ? WeCareColors.sosCrimson
        : isCaution
            ? WeCareColors.amberBorder
            : WeCareColors.deepSageAccessible;
    final bgColor = isDanger
        ? WeCareColors.sosSoftBg
        : isCaution
            ? WeCareColors.amberSoftBg
            : WeCareColors.sageSoftBg;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 2.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    result.headline,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: isDanger
                          ? WeCareColors.sosCrimsonDark
                          : WeCareColors.charcoalInk,
                    ),
                  ),
                ),
                ReadAloudButton(
                  textToRead: '${result.headline}. ${result.advice}',
                  speechService: speechService,
                  localeCode: localeCode,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              result.advice,
              style: const TextStyle(
                fontSize: 18,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (result.matchedPhrases.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Trap Phrases Detected:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: result.matchedPhrases.map((phrase) {
                  return Chip(
                    backgroundColor: WeCareColors.cardWhite,
                    side: BorderSide(color: borderColor),
                    label: Text(
                      phrase,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
