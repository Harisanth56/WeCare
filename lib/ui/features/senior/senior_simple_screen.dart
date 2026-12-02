import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/l10n/app_localizations.dart';
import 'package:wecare/ui/core/wecare_theme.dart';
import 'package:wecare/ui/core/wecare_widgets.dart';

/// Zero-learning, single-screen Simple Mode with 4 giant tactile elements.
class SeniorSimpleScreen extends StatelessWidget {
  const SeniorSimpleScreen({
    super.key,
    required this.repository,
    required this.speechService,
    required this.launchService,
    required this.onOpenVoiceMitr,
  });

  final EcosystemRepository repository;
  final VoiceSpeechService speechService;
  final ExternalLaunchService launchService;
  final VoidCallback onOpenVoiceMitr;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nextMed = repository.nextDueMedicine;
    final allMedsDone = repository.dueMedicinesCount == 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. GIANT SOS BANNER (Crimson strictly reserved for SOS, >=7:1 AAA contrast)
          Semantics(
            button: true,
            excludeSemantics: true,
            label: '${l10n.sosBannerTitle}. ${l10n.sosBannerSubtitle}',
            child: InkWell(
              onTap: repository.triggerSosCountdown,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                constraints: const BoxConstraints(minHeight: 88),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: WeCareColors.sosCrimsonDark,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.emergency_share_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.sosBannerTitle,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.sosBannerSubtitle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 2. TALK TO WECARE (VOICE MITR)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: WeCareColors.terracottaSoftBg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: WeCareColors.warmTerracotta,
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  button: true,
                  excludeSemantics: true,
                  label:
                      '${l10n.tapToSpeak}. Handles medicines, plumber, groceries and scam checks by voice.',
                  child: InkWell(
                    onTap: onOpenVoiceMitr,
                    borderRadius: BorderRadius.circular(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: WeCareColors.terracottaDark,
                          child: const Icon(
                            Icons.mic_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.tapToSpeak,
                                style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: WeCareColors.charcoalInk,
                                ),
                              ),
                              const Text(
                                'Handles medicines, plumber, groceries & scam checks by voice',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: WeCareColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _QuickVoicePill(
                      label: '"My tap is leaking"',
                      onTap: onOpenVoiceMitr,
                    ),
                    _QuickVoicePill(
                      label: '"Check an SMS"',
                      onTap: onOpenVoiceMitr,
                    ),
                    _QuickVoicePill(
                      label: '"I took my pill"',
                      onTap: onOpenVoiceMitr,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3. I TOOK MY MEDICINE + CALL DAUGHTER MEERA
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: WeCareColors.cardWhite,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: WeCareColors.deepSageAccessible,
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  onPressed:
                      allMedsDone ? null : repository.markNextMedicineTaken,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 70),
                    backgroundColor: allMedsDone
                        ? WeCareColors.sageSoftBg
                        : WeCareColors.deepSageAccessible,
                    foregroundColor: allMedsDone
                        ? WeCareColors.deepSageAccessible
                        : Colors.white,
                  ),
                  icon: const Icon(Icons.medication_rounded, size: 30),
                  label: Text(
                    allMedsDone
                        ? l10n.medsDueCount(0)
                        : '${l10n.medTakeButton} • ${nextMed.slotLabel}',
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 10),
                if (!allMedsDone)
                  Text(
                    'Next: ${nextMed.name} (${nextMed.dosage})',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: WeCareColors.inkMuted,
                    ),
                  ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => launchService.callPhone(
                    repository.medicalCard.emergencyContactPhone,
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 62),
                    side: const BorderSide(
                      color: WeCareColors.calmIndigo,
                      width: 2,
                    ),
                    foregroundColor: WeCareColors.calmIndigo,
                  ),
                  icon: const Icon(Icons.call_rounded, size: 28),
                  label: const Text('Call Daughter Meera'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 4. I'M DOING GOOD TODAY
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: repository.checkedInToday
                  ? WeCareColors.sageSoftBg
                  : WeCareColors.cardWhite,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: WeCareColors.warmBorder,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  onPressed: repository.logWellnessGood,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 68),
                    backgroundColor: repository.checkedInToday
                        ? WeCareColors.deepSageAccessible
                        : WeCareColors.cardWhite,
                    foregroundColor: repository.checkedInToday
                        ? Colors.white
                        : WeCareColors.deepSageAccessible,
                    side: const BorderSide(
                      color: WeCareColors.deepSageAccessible,
                      width: 2,
                    ),
                    elevation: 0,
                  ),
                  icon: Icon(
                    repository.checkedInToday
                        ? Icons.check_circle_rounded
                        : Icons.sentiment_satisfied_alt_rounded,
                    size: 30,
                  ),
                  label: Text(
                    repository.checkedInToday
                        ? l10n.imGoodDone
                        : l10n.imGoodButton,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    ReadAloudButton(
                      textToRead:
                          'Good morning Narayanan. ${l10n.medsDueCount(repository.dueMedicinesCount)}. Tap the red SOS button if you need urgent help.',
                      speechService: speechService,
                      localeCode: repository.localeCode,
                    ),
                    FilterChip(
                      selected: repository.extraLargeText,
                      onSelected: repository.setExtraLargeText,
                      label: const Text(
                        'Extra-Large Text',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickVoicePill extends StatelessWidget {
  const _QuickVoicePill({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      backgroundColor: WeCareColors.cardWhite,
      side: const BorderSide(color: WeCareColors.terracottaDark, width: 1.5),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: WeCareColors.charcoalInk,
        ),
      ),
    );
  }
}
