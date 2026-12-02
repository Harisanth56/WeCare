import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';
import 'package:wecare/l10n/app_localizations.dart';
import 'package:wecare/ui/core/wecare_theme.dart';
import 'package:wecare/ui/core/wecare_widgets.dart';

/// Pillar 3: Silver Wisdom Two-Way Dignity Exchange (Mutual Knowledge & Help).
class SilverWisdomScreen extends StatelessWidget {
  const SilverWisdomScreen({
    super.key,
    required this.repository,
    required this.speechService,
  });

  final EcosystemRepository repository;
  final VoiceSpeechService speechService;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final seniorOffers =
        repository.wisdomOffers.where((w) => w.isSeniorToCommunity).toList();
    final volunteerHelp =
        repository.wisdomOffers.where((w) => !w.isSeniorToCommunity).toList();

    return Column(
      children: [
        SeniorSubPageHeader(
          title: l10n.silverWisdomTitle,
          onBackHome: () => repository.setSeniorSubRoute(SeniorSubRoute.home),
          speechService: speechService,
          localeCode: repository.localeCode,
          readSummary:
              '${l10n.silverWisdomSub}. Share Math, Cooking, or Woodworking by voice, or get friendly help with digital payments.',
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Resting Today Guilt-Free Toggle
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: repository.restingToday
                        ? WeCareColors.amberSoftBg
                        : WeCareColors.cardWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: repository.restingToday
                          ? WeCareColors.amberBorder
                          : WeCareColors.warmBorder,
                      width: 1.5,
                    ),
                  ),
                  child: SwitchListTile(
                    value: repository.restingToday,
                    onChanged: (_) => repository.toggleRestingToday(),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.restingToday,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      l10n.restingTodaySub,
                      style: const TextStyle(
                        fontSize: 16,
                        color: WeCareColors.inkMuted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Senior -> Community
                const Text(
                  'Share Your Lifetime Wisdom (Seated, Voice-Only)',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: WeCareColors.terracottaDark,
                  ),
                ),
                const SizedBox(height: 10),
                ...seniorOffers.map((offer) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _WisdomOfferCard(
                      offer: offer,
                      accentColor: WeCareColors.terracottaDark,
                      softBg: WeCareColors.terracottaSoftBg,
                      restingToday: repository.restingToday,
                      onToggle: () => repository.toggleWisdomOffer(offer.id),
                    ),
                  );
                }),
                const SizedBox(height: 14),

                // Community -> Senior
                const Text(
                  'Get Friendly Help From Young Volunteers',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: WeCareColors.calmIndigo,
                  ),
                ),
                const SizedBox(height: 10),
                ...volunteerHelp.map((offer) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _WisdomOfferCard(
                      offer: offer,
                      accentColor: WeCareColors.calmIndigo,
                      softBg: WeCareColors.indigoSoftBg,
                      restingToday: repository.restingToday,
                      onToggle: () => repository.toggleWisdomOffer(offer.id),
                    ),
                  );
                }),
                const SizedBox(height: 14),

                // Gratitude Wall
                Text(
                  l10n.gratitudeWall,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                ...repository.gratitudeWall.map((note) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: WeCareColors.sageSoftBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: WeCareColors.deepSageAccessible,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '"${note.message}"',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '— ${note.fromName} • ${note.timeLabel}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: WeCareColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 14),

                // Ward 12 Community Events
                Semantics(
                  header: true,
                  child: Text(
                    l10n.circleTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 8),
                ...repository.communityEvents.map((evt) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: WeCareDecorations.calmCard(),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          MergeSemantics(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  evt.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  evt.whenWhere,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: WeCareColors.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Semantics(
                            button: true,
                            excludeSemantics: true,
                            label: evt.rsvpJoined
                                ? 'Joined ${evt.title}. Double tap to leave'
                                : 'Indicate interest in ${evt.title}',
                            child: ElevatedButton(
                              onPressed: () =>
                                  repository.toggleEventRsvp(evt.id),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: evt.rsvpJoined
                                    ? WeCareColors.sageSoftBg
                                    : WeCareColors.terracottaDark,
                                foregroundColor: evt.rsvpJoined
                                    ? WeCareColors.deepSageAccessible
                                    : Colors.white,
                              ),
                              child: Text(
                                evt.rsvpJoined ? 'Joined ✓' : "I'm Interested",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WisdomOfferCard extends StatelessWidget {
  const _WisdomOfferCard({
    required this.offer,
    required this.accentColor,
    required this.softBg,
    required this.restingToday,
    required this.onToggle,
  });

  final SilverWisdomOffer offer;
  final Color accentColor;
  final Color softBg;
  final bool restingToday;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final active = offer.isActive && !restingToday;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WeCareColors.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: active ? accentColor : WeCareColors.warmBorder,
          width: active ? 2 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            offer.title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            offer.description,
            style: const TextStyle(fontSize: 16, color: WeCareColors.inkMuted),
          ),
          const SizedBox(height: 12),
          Semantics(
            button: true,
            enabled: !restingToday,
            excludeSemantics: true,
            label: restingToday
                ? '${offer.title}: Paused while resting today'
                : active
                    ? '${offer.title}: Active today'
                    : (offer.isSeniorToCommunity
                        ? '${offer.title}: Offer via voice today'
                        : '${offer.title}: Book 15 minute volunteer help'),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: restingToday ? null : onToggle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: active ? softBg : accentColor,
                  foregroundColor: active ? accentColor : Colors.white,
                  side: BorderSide(color: accentColor, width: 1.5),
                  elevation: 0,
                ),
                icon: Icon(
                  active ? Icons.check_circle_rounded : Icons.mic_rounded,
                ),
                label: Text(
                  restingToday
                      ? 'Paused (Resting Today)'
                      : active
                          ? (offer.isSeniorToCommunity
                              ? 'Offered Today ✓'
                              : 'Requested Session ✓')
                          : (offer.isSeniorToCommunity
                              ? 'Offer via Voice Today'
                              : 'Book 15-Min Volunteer Help'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
