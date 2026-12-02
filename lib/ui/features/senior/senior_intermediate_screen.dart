import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';
import 'package:wecare/l10n/app_localizations.dart';
import 'package:wecare/ui/core/wecare_theme.dart';
import 'package:wecare/ui/core/wecare_widgets.dart';

/// Guided Visual UI for active seniors: Sunrise Living Day Hero + 4 Pillar Cards.
class SeniorIntermediateScreen extends StatelessWidget {
  const SeniorIntermediateScreen({
    super.key,
    required this.repository,
    required this.speechService,
  });

  final EcosystemRepository repository;
  final VoiceSpeechService speechService;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final medsSummary = l10n.medsDueCount(repository.dueMedicinesCount);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // SOS Banner
          Semantics(
            button: true,
            excludeSemantics: true,
            label: '${l10n.sosBannerTitle}. ${l10n.sosBannerSubtitle}',
            child: InkWell(
              onTap: repository.triggerSosCountdown,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                constraints: const BoxConstraints(minHeight: 80),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: WeCareColors.sosCrimsonDark,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: WeCareDecorations.softCardShadow,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.emergency_share_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.sosBannerTitle,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            l10n.sosBannerSubtitle,
                            style: const TextStyle(
                              fontSize: 15,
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
                      size: 28,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Sunrise Living Day Hero Card with Circular Medicine Ring
          Container(
            padding: const EdgeInsets.all(18),
            decoration: WeCareDecorations.sunriseHero(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const ExcludeSemantics(
                                child: Icon(
                                  Icons.wb_sunny_rounded,
                                  color: WeCareColors.terracottaDark,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'TODAY\'S CARE',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: WeCareColors.terracottaDark,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Semantics(
                            header: true,
                            child: Text(
                              '${l10n.goodMorning}, ${repository.medicalCard.seniorName}!',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    MedicineProgressRing(
                      taken: repository.takenMedicinesCount,
                      total: repository.medicines.length,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '$medsSummary • Neighbour Anitha is walking at 5 PM.',
                  style: const TextStyle(
                    fontSize: 17,
                    color: WeCareColors.charcoalInk,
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
                          '${l10n.goodMorning}, ${repository.medicalCard.seniorName}! $medsSummary. Anitha next door is walking at 5 PM.',
                      speechService: speechService,
                      localeCode: repository.localeCode,
                    ),
                    ElevatedButton.icon(
                      onPressed: repository.logWellnessGood,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: repository.checkedInToday
                            ? WeCareColors.deepSageAccessible
                            : WeCareColors.cardWhite,
                        foregroundColor: repository.checkedInToday
                            ? Colors.white
                            : WeCareColors.deepSageAccessible,
                        side: const BorderSide(
                          color: WeCareColors.deepSageAccessible,
                          width: 1.75,
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_rounded, size: 24),
                      label: Text(
                        repository.checkedInToday
                            ? l10n.imGoodDone
                            : l10n.imGoodButton,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.moodPrompt,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    _MoodPill(
                      label: l10n.moodHappy,
                      icon: Icons.sentiment_very_satisfied_rounded,
                      selected: repository.mood == MoodOption.happy,
                      onTap: () => repository.setMood(MoodOption.happy),
                    ),
                    _MoodPill(
                      label: l10n.moodOkay,
                      icon: Icons.sentiment_neutral_rounded,
                      selected: repository.mood == MoodOption.okay,
                      onTap: () => repository.setMood(MoodOption.okay),
                    ),
                    _MoodPill(
                      label: l10n.moodLonely,
                      icon: Icons.sentiment_dissatisfied_rounded,
                      selected: repository.mood == MoodOption.lonely,
                      onTap: () => repository.setMood(MoodOption.lonely),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4 Oversized Pillar Cards with Calm Craft Medallions
          _PillarCard(
            title: l10n.tileMedicines,
            subtitle:
                '${l10n.tileMedicinesSub} (${repository.takenMedicinesCount}/${repository.medicines.length} taken)',
            icon: Icons.medication_rounded,
            accentColor: WeCareColors.deepSageAccessible,
            softBg: WeCareColors.sageSoftBg,
            onTap: () => repository.setSeniorSubRoute(SeniorSubRoute.medicines),
          ),
          const SizedBox(height: 12),
          _PillarCard(
            title: l10n.tileServices,
            subtitle:
                'Zero-app Neighbour Call/WhatsApp • Fixed-Rate Plumber ₹150 • Child Pays',
            icon: Icons.handyman_rounded,
            accentColor: WeCareColors.terracottaDark,
            softBg: WeCareColors.terracottaSoftBg,
            onTap: () => repository.setSeniorSubRoute(SeniorSubRoute.services),
          ),
          const SizedBox(height: 12),
          _PillarCard(
            title: '${l10n.tileCommunity} — ${l10n.silverWisdomTitle}',
            subtitle: l10n.silverWisdomSub,
            icon: Icons.volunteer_activism_rounded,
            accentColor: WeCareColors.terracottaDark,
            softBg: WeCareColors.terracottaSoftBg,
            onTap: () =>
                repository.setSeniorSubRoute(SeniorSubRoute.silverWisdom),
          ),
          const SizedBox(height: 12),
          _PillarCard(
            title: l10n.tileSafety,
            subtitle: l10n.tileSafetySub,
            icon: Icons.verified_user_rounded,
            accentColor: WeCareColors.calmIndigo,
            softBg: WeCareColors.indigoSoftBg,
            onTap: () =>
                repository.setSeniorSubRoute(SeniorSubRoute.safeDigitalHelper),
          ),
        ],
      ),
    );
  }
}

class _MoodPill extends StatelessWidget {
  const _MoodPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: ChoiceChip(
        selected: selected,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        onSelected: (_) => onTap(),
        selectedColor: WeCareColors.sageSoftBg,
        backgroundColor: WeCareColors.cardWhite,
        side: BorderSide(
          color: selected
              ? WeCareColors.deepSageAccessible
              : WeCareColors.strongBorder,
          width: selected ? 2 : 1.5,
        ),
        avatar: ExcludeSemantics(
          child: Icon(
            icon,
            color: selected
                ? WeCareColors.deepSageAccessible
                : WeCareColors.charcoalInk,
          ),
        ),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: WeCareColors.charcoalInk,
            ),
          ),
        ),
      ),
    );
  }
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.softBg,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color softBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '$title. $subtitle',
      child: InkWell(
        onTap: onTap,
        focusColor: WeCareColors.calmIndigo.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(24),
        child: Container(
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsets.all(18),
          decoration: WeCareDecorations.calmCard(
            borderColor: WeCareColors.warmBorder,
          ),
          child: Row(
            children: [
              CalmIconMedallion(
                icon: icon,
                iconColor: accentColor,
                backgroundColor: softBg,
                size: 56,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 16,
                        color: WeCareColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: accentColor),
            ],
          ),
        ),
      ),
    );
  }
}
