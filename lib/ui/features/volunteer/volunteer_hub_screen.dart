import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/ui/core/wecare_theme.dart';

/// Tier 4 (Hybrid Community Layer): RWA-Verified Youth Volunteer & Escort Hub.
class VolunteerHubScreen extends StatelessWidget {
  const VolunteerHubScreen({
    super.key,
    required this.repository,
  });

  final EcosystemRepository repository;

  @override
  Widget build(BuildContext context) {
    final escortRequests = repository.serviceRequests
        .where((r) => r.escortRequested)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: WeCareColors.sageSoftBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: WeCareColors.deepSageAccessible,
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Aarav Sharma (Youth Volunteer)',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Chip(
                      backgroundColor: WeCareColors.deepSageAccessible,
                      label: const Text(
                        'RWA-Verified Volunteer ✓',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Nearest neighbours need NO app for SOS (reached via SIM Call & WhatsApp). '
                  'Verified volunteers use this hub for Silver Wisdom mutual exchange & escorted home repairs.',
                  style: TextStyle(
                    fontSize: 16,
                    color: WeCareColors.charcoalInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'Silver Wisdom: Two-Way Mutual Exchange',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: WeCareColors.terracottaDark,
            ),
          ),
          const SizedBox(height: 10),
          ...repository.volunteerSessions.map((session) {
            final accent = session.isSeniorTeaching
                ? WeCareColors.terracottaDark
                : WeCareColors.calmIndigo;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: WeCareColors.cardWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Chip(
                      backgroundColor: session.isSeniorTeaching
                          ? WeCareColors.terracottaSoftBg
                          : WeCareColors.indigoSoftBg,
                      label: Text(
                        session.isSeniorTeaching
                            ? 'Senior Teaches You'
                            : 'You Help Senior',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      session.title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${session.partnerName} • ${session.scheduleLabel}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: WeCareColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: session.accepted
                          ? null
                          : () => repository.acceptVolunteerSession(session.id),
                      style: ElevatedButton.styleFrom(backgroundColor: accent),
                      icon: Icon(
                        session.accepted
                            ? Icons.check_circle_rounded
                            : Icons.handshake_rounded,
                      ),
                      label: Text(
                        session.accepted
                            ? 'Session Confirmed ✓'
                            : (session.isSeniorTeaching
                                ? 'Request 15-Min Session'
                                : 'Accept & Guide Safe Session'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 8),
          const Text(
            'Safety Escorts & Local Errands',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...escortRequests.map((req) {
            final accepted = req.escortAcceptedBy != null;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: WeCareColors.cardWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: WeCareColors.deepSageAccessible,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Safety Escort: ${req.title}',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${req.partnerName} (₹${req.feeInr}) • ${req.statusLabel}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: accepted
                          ? null
                          : () => repository.acceptVolunteerEscort(
                                req.id,
                                'Aarav Sharma',
                              ),
                      icon: const Icon(Icons.shield_rounded),
                      label: Text(
                        accepted
                            ? 'Escort Confirmed (${req.escortAcceptedBy}) ✓'
                            : 'Offer to Be Present',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: WeCareColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Ward 12 Impact: ${repository.weeklyWisdomExchanges} mutual wisdom exchanges this week!',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
