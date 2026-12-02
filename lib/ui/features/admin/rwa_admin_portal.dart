import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/domain/models/wecare_models.dart';
import 'package:wecare/ui/core/wecare_theme.dart';

/// Tier 5 Desktop/Web Portal: Local Ward 12 RWA Admin + City Impact Tab.
class RwaAdminPortal extends StatefulWidget {
  const RwaAdminPortal({
    super.key,
    required this.repository,
  });

  final EcosystemRepository repository;

  @override
  State<RwaAdminPortal> createState() => _RwaAdminPortalState();
}

class _RwaAdminPortalState extends State<RwaAdminPortal> {
  bool _cityTab = false;

  @override
  Widget build(BuildContext context) {
    final sosActive = widget.repository.sosPhase != SosPhase.idle;
    final checkedInCount = widget.repository.checkedInToday ? 19 : 18;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Portal Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: WeCareColors.cardWhite,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: WeCareColors.warmBorder, width: 1.5),
            ),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Indiranagar Ward 12 RWA Admin Portal',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Secretary Suresh Nair • $checkedInCount / 20 Seniors Checked In Today',
                      style: const TextStyle(
                        fontSize: 17,
                        color: WeCareColors.inkMuted,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Chip(
                      backgroundColor: sosActive
                          ? WeCareColors.sosCrimsonDark
                          : WeCareColors.sageSoftBg,
                      label: Text(
                        sosActive ? '1 ACTIVE SOS ALERT' : '0 Active SOS',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: sosActive
                              ? Colors.white
                              : WeCareColors.deepSageAccessible,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => setState(() => _cityTab = false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: !_cityTab
                            ? WeCareColors.deepSageAccessible
                            : WeCareColors.cardWhite,
                        foregroundColor: !_cityTab
                            ? Colors.white
                            : WeCareColors.charcoalInk,
                      ),
                      child: const Text('Ward 12 Operations'),
                    ),
                    ElevatedButton(
                      onPressed: () => setState(() => _cityTab = true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _cityTab
                            ? WeCareColors.calmIndigo
                            : WeCareColors.cardWhite,
                        foregroundColor:
                            _cityTab ? Colors.white : WeCareColors.charcoalInk,
                      ),
                      child: const Text('City / Multi-Ward Impact'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (!_cityTab) ...[
            // Escalation Alert if SOS or Missed Check-In
            if (sosActive || widget.repository.missedCheckInAlertActive)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: sosActive
                      ? WeCareColors.sosSoftBg
                      : WeCareColors.amberSoftBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: sosActive
                        ? WeCareColors.sosCrimson
                        : WeCareColors.amberBorder,
                    width: 2,
                  ),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      sosActive
                          ? 'ESCALATION: Narayanan (House #14) SOS Active — Linked Neighbour Rajesh alerted.'
                          : 'MISSED 10:30 AM CHECK-IN: Narayanan (House #14) — Nudge dispatched.',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: widget.repository.resolveSos,
                      child: const Text('Mark Resolved'),
                    ),
                  ],
                ),
              ),

            // Volunteer & Partner KYC Queue
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: WeCareColors.cardWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: WeCareColors.warmBorder, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Volunteer & Partner KYC Verification Queue',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  ...widget.repository.kycCandidates.map((cand) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: WeCareColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${cand.name} — ${cand.roleLabel}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${cand.addressLabel} • ${cand.verificationSummary}',
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                            ElevatedButton.icon(
                              onPressed: cand.approved
                                  ? null
                                  : () => widget.repository.approveKycCandidate(
                                        cand.id,
                                      ),
                              icon: const Icon(Icons.verified_rounded),
                              label: Text(
                                cand.approved
                                    ? 'RWA Badge Approved ✓'
                                    : 'Approve RWA Badge',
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
            const SizedBox(height: 16),

            // Fixed-Rate Local Directory
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: WeCareColors.cardWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: WeCareColors.warmBorder, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Verified Fixed-Rate Local Partners',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  ...widget.repository.partners.map((partner) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.storefront_rounded,
                        color: WeCareColors.deepSageAccessible,
                        size: 28,
                      ),
                      title: Text(
                        '${partner.name} (${partner.category})',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      trailing: Chip(
                        backgroundColor: WeCareColors.sageSoftBg,
                        label: Text(
                          partner.fixedRateLabel,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: WeCareColors.deepSageAccessible,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ] else ...[
            // City / Multi-Ward Impact Panel
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: WeCareColors.indigoSoftBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: WeCareColors.calmIndigo, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'City / District Multi-Ward Oversight',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: WeCareColors.calmIndigo,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _KpiPill('24 Active Wards'),
                      _KpiPill('4,820 Seniors Protected'),
                      _KpiPill(
                        '${widget.repository.cityScamsPrevented} Scams Prevented',
                      ),
                      _KpiPill(
                        '${widget.repository.weeklyWisdomExchanges} Weekly Silver Wisdom Exchanges',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Active Scam Rule: ${widget.repository.activeScamRuleBanner}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      widget.repository.pushCityScamRule(
                        'Pattern #409: Fake Pension KYC & Digital Arrest Video Call Rule Pushed to All 24 Wards ✓',
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: WeCareColors.terracottaDark,
                    ),
                    icon: const Icon(Icons.campaign_rounded),
                    label: const Text(
                      'Push Regional Scam Rule & Language Pack to All Wards',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: WeCareColors.cardWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: WeCareColors.warmBorder, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ward Onboarding Status',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  ...widget.repository.wardSummaries.map((w) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        w.wardName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        '${w.seniorsCount} Seniors • ${w.verifiedVolunteers} RWA-Verified Volunteers',
                        style: const TextStyle(fontSize: 16),
                      ),
                      trailing: Chip(
                        label: Text(
                          w.status,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _KpiPill extends StatelessWidget {
  const _KpiPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: WeCareColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: WeCareColors.calmIndigo, width: 1.5),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: WeCareColors.calmIndigo,
        ),
      ),
    );
  }
}
