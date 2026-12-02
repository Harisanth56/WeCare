import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';
import 'package:wecare/ui/core/wecare_theme.dart';
import 'package:wecare/ui/core/wecare_widgets.dart';
import 'package:wecare/ui/widgets/emergency_sos_alert_dialog.dart';

enum _AdminSection {
  wardOps,
  volunteerHub,
  kycAndAccounts,
  cityImpact,
}

/// Combined Desktop App Module uniting Youth Volunteers & Ward 12 RWA Admin.
class RwaAdminPortal extends StatefulWidget {
  const RwaAdminPortal({
    super.key,
    required this.repository,
    this.launchService,
  });

  final EcosystemRepository repository;
  final ExternalLaunchService? launchService;

  @override
  State<RwaAdminPortal> createState() => _RwaAdminPortalState();
}

class _RwaAdminPortalState extends State<RwaAdminPortal>
    with SosPopupWatcherMixin<RwaAdminPortal> {
  _AdminSection _section = _AdminSection.wardOps;
  late final ExternalLaunchService _fallbackLaunchService =
      ExternalLaunchService();

  @override
  EcosystemRepository get sosRepository => widget.repository;

  @override
  ExternalLaunchService get sosLaunchService =>
      widget.launchService ?? _fallbackLaunchService;

  @override
  bool get isAdminSosView => true;

  void _openSosPopupManually() {
    showDialog<void>(
      context: context,
      builder: (_) => EmergencySosAlertDialog(
        repository: widget.repository,
        launchService: sosLaunchService,
        isAdminPortal: true,
      ),
    );
  }

  static const _navItems = <(_AdminSection section, String label, IconData icon)>[
    (_AdminSection.wardOps, 'Ward 12 Overview', Icons.shield_rounded),
    (_AdminSection.volunteerHub, 'Volunteer & Escorts', Icons.volunteer_activism_rounded),
    (_AdminSection.kycAndAccounts, 'KYC & Accounts', Icons.verified_user_rounded),
    (_AdminSection.cityImpact, 'City Multi-Ward', Icons.public_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final sosActive = widget.repository.sosPhase != SosPhase.idle;
    final checkedInCount = widget.repository.checkedInToday ? 19 : 18;
    final pendingKycCount =
        widget.repository.kycCandidates.where((c) => !c.approved).length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideDesktop = constraints.maxWidth >= 880;
        final activeBody = _buildActiveSection(
          context,
          checkedInCount: checkedInCount,
          sosActive: sosActive,
          pendingKycCount: pendingKycCount,
        );

        if (isWideDesktop) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Desktop Navigation Rail Sidebar
              Container(
                width: 260,
                decoration: const BoxDecoration(
                  color: WeCareColors.cardWhite,
                  border: Border(
                    right: BorderSide(color: WeCareColors.warmBorder, width: 1.5),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: WeCareColors.indigoSoftBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'DESKTOP ADMIN APP',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: WeCareColors.calmIndigo,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Semantics(
                            header: true,
                            child: const Text(
                              'Volunteer & RWA Hub',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: WeCareColors.charcoalInk,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Indiranagar Ward 12 • $checkedInCount/20 Safe',
                            style: const TextStyle(
                              fontSize: 15,
                              color: WeCareColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    ..._navItems.map((item) {
                      final selected = _section == item.$1;
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: ListTile(
                          minVerticalPadding: 14,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          selected: selected,
                          selectedTileColor: WeCareColors.sageSoftBg,
                          leading: ExcludeSemantics(
                            child: Icon(
                              item.$3,
                              color: selected
                                  ? WeCareColors.deepSageAccessible
                                  : WeCareColors.inkMuted,
                            ),
                          ),
                          title: Text(
                            item.$2,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? WeCareColors.deepSageAccessible
                                  : WeCareColors.charcoalInk,
                            ),
                          ),
                          trailing: item.$1 == _AdminSection.kycAndAccounts &&
                                  pendingKycCount > 0
                              ? CircleAvatar(
                                  radius: 13,
                                  backgroundColor: WeCareColors.terracottaDark,
                                  child: Text(
                                    '$pendingKycCount',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              : null,
                          onTap: () => setState(() => _section = item.$1),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: activeBody,
                ),
              ),
            ],
          );
        }

        // Compact Desktop / Tablet view (< 880px)
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _navItems.map((item) {
                  final selected = _section == item.$1;
                  return ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: ChoiceChip(
                      selected: selected,
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      onSelected: (_) => setState(() => _section = item.$1),
                      selectedColor: WeCareColors.deepSageAccessible,
                      backgroundColor: WeCareColors.cardWhite,
                      label: Text(
                        item.$2,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : WeCareColors.charcoalInk,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              activeBody,
            ],
          ),
        );
      },
    );
  }

  Widget _buildActiveSection(
    BuildContext context, {
    required int checkedInCount,
    required bool sosActive,
    required int pendingKycCount,
  }) {
    final activeAcc = widget.repository.activeAccount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Desktop Module Banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: WeCareDecorations.calmCard(),
          child: Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: const Text(
                      'Indiranagar Ward 12 Community & RWA Admin Portal',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Signed in: ${activeAcc.fullName} • $checkedInCount / 20 Seniors Checked In Today',
                    style: const TextStyle(
                      fontSize: 16,
                      color: WeCareColors.inkMuted,
                    ),
                  ),
                ],
              ),
              Chip(
                backgroundColor: sosActive
                    ? WeCareColors.sosCrimsonDark
                    : WeCareColors.sageSoftBg,
                label: Text(
                  sosActive ? '1 ACTIVE SOS ALERT' : '0 Active SOS',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: sosActive
                        ? Colors.white
                        : WeCareColors.deepSageAccessible,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (sosActive || widget.repository.missedCheckInAlertActive)
          Semantics(
            container: true,
            liveRegion: true,
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: sosActive
                    ? WeCareColors.sosSoftBg
                    : WeCareColors.amberSoftBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: sosActive
                      ? WeCareColors.sosCrimsonDark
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
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sosActive
                              ? (widget.repository.sosPhase ==
                                        SosPhase.countdown
                                    ? 'WARD 12 SOS COUNTDOWN (${widget.repository.sosSecondsRemaining}s): ${widget.repository.medicalCard.seniorName} (${widget.repository.medicalCard.address})'
                                    : 'WARD 12 SOS ESCALATION: ${widget.repository.medicalCard.seniorName} (${widget.repository.medicalCard.address}) SOS Active')
                              : 'MISSED 10:30 AM CHECK-IN: ${widget.repository.medicalCard.seniorName} (House #14) — Nudge dispatched.',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (sosActive) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Blood: ${widget.repository.medicalCard.bloodGroup} • Conditions: ${widget.repository.medicalCard.conditions} • Linked Neighbour: ${widget.repository.primaryNeighbour.name} alerted.',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: WeCareColors.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (sosActive) ...[
                        ElevatedButton.icon(
                          onPressed:
                              widget.repository.sosRespondedByAdmin != null
                              ? null
                              : () => widget.repository.respondToSosAsAdmin(
                                  widget.repository.activeAccount.fullName,
                                ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: WeCareColors.calmIndigo,
                          ),
                          icon: const Icon(Icons.directions_run_rounded),
                          label: Text(
                            widget.repository.sosRespondedByAdmin != null
                                ? 'Escort Dispatched'
                                : 'Dispatch Escort',
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _openSosPopupManually,
                          icon: const Icon(Icons.medical_information_rounded),
                          label: const Text('Open SOS Card'),
                        ),
                      ],
                      ElevatedButton(
                        onPressed: widget.repository.resolveSos,
                        child: const Text('Mark Resolved'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

        if (widget.repository.isVolunteerPendingApproval)
          _buildPendingApprovalNotice(context),

        switch (_section) {
          _AdminSection.wardOps => _buildWardOverview(context, pendingKycCount),
          _AdminSection.volunteerHub => _buildVolunteerHubSection(context),
          _AdminSection.kycAndAccounts => _buildKycAndAccountsSection(context),
          _AdminSection.cityImpact => _buildCityImpactSection(context),
        },
      ],
    );
  }

  Widget _buildPendingApprovalNotice(BuildContext context) {
    final cand = widget.repository.activeVolunteerCandidate!;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: WeCareDecorations.calmCard(
        color: WeCareColors.amberSoftBg,
        borderColor: WeCareColors.amberBorder,
        borderWidth: 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ExcludeSemantics(
                child: Icon(
                  Icons.hourglass_top_rounded,
                  size: 36,
                  color: WeCareColors.amberBorder,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: const Text(
                        'Pending Ward 12 RWA Approval',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${cand.name} (${cand.verificationSummary}) — approve KYC badge below to unlock escorts.',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => widget.repository.approveKycCandidate(cand.id),
            icon: const Icon(Icons.verified_rounded),
            label: const Text('Approve RWA Badge'),
          ),
        ],
      ),
    );
  }

  Widget _buildWardOverview(BuildContext context, int pendingKycCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Quick KPI Row
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _KpiPill('${widget.repository.weeklyWisdomExchanges} Wisdom Exchanges'),
            _KpiPill(
              '${widget.repository.serviceRequests.where((r) => r.escortRequested).length} Escort Tasks',
            ),
            _KpiPill('$pendingKycCount Pending KYC'),
            _KpiPill('${widget.repository.accounts.length} Active Accounts'),
          ],
        ),
        const SizedBox(height: 16),

        // KYC Approval Queue Preview
        _buildKycQueueCard(),
        const SizedBox(height: 16),

        // Verified Fixed-Rate Local Directory
        Container(
          padding: const EdgeInsets.all(20),
          decoration: WeCareDecorations.calmCard(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: const Text(
                  'Verified Fixed-Rate Local Partners',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 12),
              ...widget.repository.partners.map((partner) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const ExcludeSemantics(
                    child: Icon(
                      Icons.storefront_rounded,
                      color: WeCareColors.deepSageAccessible,
                      size: 28,
                    ),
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
      ],
    );
  }

  Widget _buildVolunteerHubSection(BuildContext context) {
    final escortRequests = widget.repository.serviceRequests
        .where((r) => r.escortRequested)
        .toList();
    final activeVol = widget.repository.activeVolunteerCandidate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: WeCareDecorations.calmCard(
            color: WeCareColors.sageSoftBg,
            borderColor: WeCareColors.deepSageAccessible,
            borderWidth: 2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${activeVol?.name ?? "Aarav Sharma"} (Volunteer & Escort Ops)',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Chip(
                    backgroundColor: WeCareColors.deepSageAccessible,
                    label: Text(
                      'RWA-Verified Module',
                      style: TextStyle(
                        fontSize: 15,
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
                'Verified Ward volunteers & admins coordinate Silver Wisdom exchanges and escorted visits here.',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Semantics(
          header: true,
          child: const Text(
            'Silver Wisdom: Two-Way Mutual Exchange',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: WeCareColors.terracottaDark,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ...widget.repository.volunteerSessions.map((session) {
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
                        fontSize: 15,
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
                  Semantics(
                    button: true,
                    enabled: !session.accepted,
                    excludeSemantics: true,
                    label: session.accepted
                        ? '${session.title}: Session Confirmed'
                        : (session.isSeniorTeaching
                            ? 'Request 15 minute session for ${session.title}'
                            : 'Accept and guide safe session for ${session.title}'),
                    child: ElevatedButton.icon(
                      onPressed: session.accepted
                          ? null
                          : () => widget.repository
                              .acceptVolunteerSession(session.id),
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
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: const Text(
            'Safety Escorts & Local Errands',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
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
                  Semantics(
                    button: true,
                    enabled: !accepted,
                    excludeSemantics: true,
                    label: accepted
                        ? '${req.title}: Escort confirmed by ${req.escortAcceptedBy}'
                        : 'Offer to be present for ${req.title}',
                    child: ElevatedButton.icon(
                      onPressed: accepted
                          ? null
                          : () => widget.repository.acceptVolunteerEscort(
                                req.id,
                                activeVol?.name ?? 'Aarav Sharma',
                              ),
                      icon: const Icon(Icons.shield_rounded),
                      label: Text(
                        accepted
                            ? 'Escort Confirmed (${req.escortAcceptedBy}) ✓'
                            : 'Offer to Be Present',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildKycAndAccountsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildKycQueueCard(),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: WeCareDecorations.calmCard(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: const Text(
                  'Registered WeCare Accounts (Mobile & Desktop)',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 12),
              ...widget.repository.accounts.map((acc) {
                final appForm = acc.isDesktopApp ? 'Desktop App' : 'Mobile App';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: WeCareColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CalmAvatarBadge(
                              initials: acc.fullName.isNotEmpty
                                  ? acc.fullName[0].toUpperCase()
                                  : 'U',
                              backgroundColor: acc.isDesktopApp
                                  ? WeCareColors.calmIndigo
                                  : WeCareColors.deepSageAccessible,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    acc.fullName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${acc.subtitle} • ${acc.contact}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: WeCareColors.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Chip(
                              backgroundColor: acc.isDesktopApp
                                  ? WeCareColors.indigoSoftBg
                                  : WeCareColors.sageSoftBg,
                              label: Text(
                                appForm,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: acc.isDesktopApp
                                      ? WeCareColors.calmIndigo
                                      : WeCareColors.deepSageAccessible,
                                ),
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () =>
                                  widget.repository.switchToAccount(acc),
                              child: const Text('Open Account'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKycQueueCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WeCareDecorations.calmCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: const Text(
              'Volunteer & Partner KYC Verification Queue',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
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
                          : () => widget.repository.approveKycCandidate(cand.id),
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
    );
  }

  Widget _buildCityImpactSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
              Semantics(
                header: true,
                child: const Text(
                  'City / District Multi-Ward Oversight',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: WeCareColors.calmIndigo,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  const _KpiPill('24 Active Wards'),
                  const _KpiPill('4,820 Seniors Protected'),
                  _KpiPill('${widget.repository.cityScamsPrevented} Scams Prevented'),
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
          decoration: WeCareDecorations.calmCard(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: const Text(
                  'Ward Onboarding Status',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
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
