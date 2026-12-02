import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/l10n/app_localizations.dart';
import 'package:wecare/ui/core/wecare_theme.dart';
import 'package:wecare/ui/core/wecare_widgets.dart';

/// Zero-learning, single-screen Simple Mode with 4 giant Calm Craft elements.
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
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. GIANT SOS BANNER (Crimson strictly reserved for SOS, >=7:1 AAA)
          Semantics(
            button: true,
            excludeSemantics: true,
            label: '${l10n.sosBannerTitle}. ${l10n.sosBannerSubtitle}',
            child: InkWell(
              onTap: repository.triggerSosCountdown,
              focusColor: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                constraints: const BoxConstraints(minHeight: 92),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: WeCareColors.sosCrimsonDark,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: WeCareDecorations.softCardShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.45),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.emergency_share_rounded,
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
            decoration: WeCareDecorations.calmCard(
              color: WeCareColors.terracottaSoftBg,
              borderColor: WeCareColors.warmTerracotta,
              borderWidth: 1.75,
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
                    focusColor: WeCareColors.calmIndigo.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                    child: Row(
                      children: [
                        const CalmIconMedallion(
                          icon: Icons.mic_rounded,
                          iconColor: Colors.white,
                          backgroundColor: WeCareColors.terracottaDark,
                          size: 56,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Talk to Jozz (${l10n.tapToSpeak})',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Just say "Hey Jozz" — calls contacts, checks medicines & controls the app hands-free',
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
                      label: '"Hey Jozz, call Meera"',
                      onTap: onOpenVoiceMitr,
                    ),
                    _QuickVoicePill(
                      label: '"Medicine schedule"',
                      onTap: onOpenVoiceMitr,
                    ),
                    _QuickVoicePill(
                      label: '"My tap is leaking"',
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
            decoration: WeCareDecorations.calmCard(
              borderColor: WeCareColors.deepSageAccessible,
              borderWidth: 1.75,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    MedicineProgressRing(
                      taken: repository.takenMedicinesCount,
                      total: repository.medicines.length,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            allMedsDone
                                ? l10n.medsDueCount(0)
                                : 'Next: ${nextMed.slotLabel}',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            allMedsDone
                                ? 'All scheduled pills done for today.'
                                : '${nextMed.name} • ${nextMed.dosage}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: WeCareColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed:
                      allMedsDone ? null : repository.markNextMedicineTaken,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 68),
                    backgroundColor: WeCareColors.deepSageAccessible,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: WeCareColors.sageSoftBg,
                    disabledForegroundColor: WeCareColors.deepSageAccessible,
                  ),
                  icon: const Icon(Icons.medication_rounded, size: 28),
                  label: Text(
                    allMedsDone
                        ? l10n.medsDueCount(0)
                        : '${l10n.medTakeButton} • ${nextMed.slotLabel}',
                    textAlign: TextAlign.center,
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
                      width: 1.75,
                    ),
                    foregroundColor: WeCareColors.calmIndigo,
                  ),
                  icon: const CalmAvatarBadge(
                    initials: 'M',
                    backgroundColor: WeCareColors.calmIndigo,
                    radius: 15,
                  ),
                  label: const Text('Call Daughter Meera'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 4. I'M DOING GOOD TODAY
          Container(
            padding: const EdgeInsets.all(18),
            decoration: repository.checkedInToday
                ? WeCareDecorations.calmCard(color: WeCareColors.sageSoftBg)
                : WeCareDecorations.sunriseHero(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  onPressed: repository.logWellnessGood,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 66),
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
                  ),
                  icon: Icon(
                    repository.checkedInToday
                        ? Icons.check_circle_rounded
                        : Icons.wb_sunny_rounded,
                    size: 28,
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
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ReadAloudButton(
                      textToRead:
                          'Good morning ${repository.medicalCard.seniorName}. ${l10n.medsDueCount(repository.dueMedicinesCount)}. Tap the red SOS button if you need urgent help.',
                      speechService: speechService,
                      localeCode: repository.localeCode,
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 56),
                      child: FilterChip(
                        selected: repository.extraLargeText,
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onSelected: repository.setExtraLargeText,
                        label: const Text('Extra-Large Text'),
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
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: 'Open Voice Mitr to say $label',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: ActionChip(
          onPressed: onTap,
          materialTapTargetSize: MaterialTapTargetSize.padded,
          backgroundColor: WeCareColors.cardWhite,
          side: const BorderSide(color: WeCareColors.terracottaDark, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: WeCareColors.charcoalInk,
            ),
          ),
        ),
      ),
    );
  }
}
