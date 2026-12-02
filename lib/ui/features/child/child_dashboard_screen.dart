import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/data/services/voice_intent_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';
import 'package:wecare/l10n/app_localizations.dart';
import 'package:wecare/ui/core/wecare_theme.dart';
import 'package:wecare/ui/features/auth/qr_handshake_sheet.dart';
import 'package:wecare/ui/widgets/emergency_sos_alert_dialog.dart';

/// Tier 2: Remote Child / Caregiver (Meera in Bengaluru) dashboard.
class ChildDashboardScreen extends StatefulWidget {
  const ChildDashboardScreen({
    super.key,
    required this.repository,
    required this.launchService,
  });

  final EcosystemRepository repository;
  final ExternalLaunchService launchService;

  @override
  State<ChildDashboardScreen> createState() => _ChildDashboardScreenState();
}

class _ChildDashboardScreenState extends State<ChildDashboardScreen>
    with SosPopupWatcherMixin<ChildDashboardScreen> {
  EcosystemRepository get repository => widget.repository;
  ExternalLaunchService get launchService => widget.launchService;

  @override
  EcosystemRepository get sosRepository => widget.repository;

  @override
  ExternalLaunchService get sosLaunchService => widget.launchService;

  @override
  bool get isAdminSosView => false;

  void _openSosPopupManually() {
    showDialog<void>(
      context: context,
      builder: (_) => EmergencySosAlertDialog(
        repository: repository,
        launchService: launchService,
        isAdminPortal: false,
      ),
    );
  }

  Future<void> _showGeminiKeyDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _GeminiKeyDialog(repository: repository),
    );
  }

  Future<void> _showAddNeighbourDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _AddNeighbourDialog(repository: repository),
    );
  }

  Future<void> _showAddMedicineDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _RemoteMedicineDialog(repository: repository),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sosActive = repository.sosPhase != SosPhase.idle;
    final unpaidBills = repository.unpaidChildBills;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: WeCareColors.cardWhite,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: WeCareColors.warmBorder, width: 1.5),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Remote Family Care — Meera (Bengaluru)',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Appa: ${repository.medicalCard.seniorName} (${repository.medicalCard.age}) • Green Park #14',
                      style: const TextStyle(
                        fontSize: 16,
                        color: WeCareColors.inkMuted,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () =>
                          launchService.callPhone('+91 98450 00014'),
                      icon: const Icon(Icons.call_rounded),
                      label: const Text('Call Appa'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => showQrHandshakeAndProfileSheet(
                        context: context,
                        repository: repository,
                      ),
                      icon: const Icon(Icons.qr_code_2_rounded),
                      label: Text(l10n.qrHandshakeTitle),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (sosActive || repository.missedCheckInAlertActive) ...[
            Semantics(
              container: true,
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: sosActive
                      ? WeCareColors.sosSoftBg
                      : WeCareColors.amberSoftBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: sosActive
                        ? WeCareColors.sosCrimson
                        : WeCareColors.amberBorder,
                    width: 2.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        sosActive
                            ? (repository.sosPhase == SosPhase.countdown
                                  ? 'URGENT: Appa triggered SOS! (3s Countdown: ${repository.sosSecondsRemaining}s)'
                                  : 'URGENT: Appa triggered SOS!')
                            : 'Missed 10:30 AM Morning Check-In',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: sosActive
                              ? WeCareColors.sosCrimsonDark
                              : WeCareColors.charcoalInk,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      sosActive
                          ? 'Linked Neighbour ${repository.primaryNeighbour.name} alerted • Blood: ${repository.medicalCard.bloodGroup} • ${repository.medicalCard.address}'
                          : 'Linked Neighbour ${repository.primaryNeighbour.name} notified. Call or message Rajesh directly if needed:',
                      style: const TextStyle(fontSize: 17),
                    ),
                    if (repository.sosRespondedByAdmin != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Ward 12 Volunteer / RWA Dispatched: ${repository.sosRespondedByAdmin}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: WeCareColors.deepSageAccessible,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => launchService.callPhone(
                            repository.primaryNeighbour.phone,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: WeCareColors.sosCrimsonDark,
                          ),
                          icon: const Icon(Icons.call_rounded),
                          label:
                              Text('Call ${repository.primaryNeighbour.name}'),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            repository.markNeighbourWhatsAppDispatched();
                            launchService.openWhatsApp(
                              phoneNumber: repository.primaryNeighbour.phone,
                              message:
                                  'Hi ${repository.primaryNeighbour.name}, this is Meera. Could you please check on Appa at ${repository.medicalCard.address}?',
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: WeCareColors.whatsAppGreen,
                          ),
                          icon: const Icon(Icons.chat_rounded),
                          label: const Text('WhatsApp Neighbour'),
                        ),
                        if (sosActive) ...[
                          OutlinedButton.icon(
                            onPressed: _openSosPopupManually,
                            icon: const Icon(Icons.medical_information_rounded),
                            label: const Text('Open SOS Card'),
                          ),
                          ElevatedButton.icon(
                            onPressed: repository.resolveSos,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: WeCareColors.deepSageAccessible,
                            ),
                            icon: const Icon(Icons.check_circle_rounded),
                            label: const Text('Mark Resolved'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Appa's Care Pulse
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: WeCareColors.sageSoftBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: WeCareColors.deepSageAccessible,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: const Text(
                    "Appa's Care Pulse Today",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: WeCareColors.deepSageAccessible,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '• Status: ${repository.checkInTimeLabel}\n'
                  '• Mood: ${repository.mood.name.toUpperCase()}\n'
                  '• Medicines: ${repository.takenMedicinesCount} / ${repository.medicines.length} Taken\n'
                  '• Offline Pill Alarms: ${repository.scheduledOfflineAlarmsCount} scheduled on Appa\'s phone\n'
                  '• Silver Wisdom: Appa helped ${repository.gratitudeWall.length} neighbours this week!',
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _showAddMedicineDialog(context),
                  icon: const Icon(Icons.medication_liquid_rounded),
                  label: const Text('+ Add / Update Medicine Remotely'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Parent Screen Comfort & Mode Lock
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: WeCareColors.cardWhite,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: WeCareColors.warmBorder, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: const Text(
                    'Parent Screen Comfort (Remote Control)',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 56),
                      child: ChoiceChip(
                        selected:
                            repository.seniorViewMode == SeniorViewMode.simple,
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onSelected: (_) => repository.setSeniorViewMode(
                          SeniorViewMode.simple,
                          bypassLock: true,
                        ),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            'Simple Mode (4 Giant Buttons)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 56),
                      child: ChoiceChip(
                        selected: repository.seniorViewMode ==
                            SeniorViewMode.intermediate,
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onSelected: (_) => repository.setSeniorViewMode(
                          SeniorViewMode.intermediate,
                          bypassLock: true,
                        ),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            'Intermediate Mode (All Cards)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  value: repository.isModeLocked,
                  onChanged: repository.setModeLocked,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Lock Screen Mode (Prevent Accidental Switch)',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Family Pays Remotely
          Container(
            padding: const EdgeInsets.all(18),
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
                    'Family Pays Remotely (Zero Cash at Door)',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: WeCareColors.calmIndigo,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (unpaidBills.isEmpty)
                  const Text(
                    'All verified RWA bills are settled! ✓',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  )
                else
                  ...unpaidBills.map((bill) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: WeCareColors.cardWhite,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${bill.partnerName} — ${bill.title}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Fixed Fee: ₹${bill.feeInr} • ${bill.statusLabel}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 10),
                            Semantics(
                              button: true,
                              excludeSemantics: true,
                              label:
                                  'Pay ₹${bill.feeInr} for ${bill.partnerName} ${bill.title} safely via UPI',
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    repository.payServiceRemotely(bill.id),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: WeCareColors.calmIndigo,
                                ),
                                icon: const Icon(Icons.verified_user_rounded),
                                label:
                                    Text('Pay ₹${bill.feeInr} Safely via UPI'),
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
          const SizedBox(height: 14),

          // Linked Nearest Neighbours (Zero App Needed)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: WeCareColors.cardWhite,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: WeCareColors.warmBorder, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.linkedNeighboursTitle,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.zeroAppNote,
                  style: const TextStyle(
                    fontSize: 16,
                    color: WeCareColors.inkMuted,
                  ),
                ),
                const SizedBox(height: 10),
                ...repository.linkedNeighbours.map((nbr) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: WeCareColors.terracottaSoftBg,
                      child: Icon(
                        Icons.person_pin_circle_rounded,
                        color: WeCareColors.terracottaDark,
                      ),
                    ),
                    title: Text(
                      '${nbr.name} (${nbr.distanceLabel})',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${nbr.phone} • ${nbr.houseLabel}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _showAddNeighbourDialog(context),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('+ Add Neighbour Phone Number'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Recent Scam Alerts
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: WeCareColors.cardWhite,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: WeCareColors.warmBorder, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent Scam Shield Alerts',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...repository.scamAlertLog.take(3).map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '• $entry',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Voice Mitr AI Setup (Hidden cleanly in Family view)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: WeCareColors.cardWhite,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: WeCareColors.warmBorder, width: 1.5),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ExcludeSemantics(
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: WeCareColors.terracottaDark,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: const Text(
                              'Voice Mitr AI Companion',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            repository.geminiApiKey.isEmpty
                                ? 'Mode: Warm Offline Friend (No key needed)'
                                : 'Mode: ${repository.aiProvider.displayName} Active',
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
                OutlinedButton(
                  onPressed: () => _showGeminiKeyDialog(context),
                  child: Text(
                    repository.geminiApiKey.isEmpty ? 'Add Free Key' : 'Edit Key',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GeminiKeyDialog extends StatefulWidget {
  const _GeminiKeyDialog({required this.repository});

  final EcosystemRepository repository;

  @override
  State<_GeminiKeyDialog> createState() => _GeminiKeyDialogState();
}

class _GeminiKeyDialogState extends State<_GeminiKeyDialog> {
  late final TextEditingController _keyCtrl;
  late VoiceAiProvider _selectedProvider;
  String? _testStatus;
  bool _testing = false;

  @override
  void initState() {
    super.initState();
    _keyCtrl = TextEditingController(text: widget.repository.geminiApiKey);
    _selectedProvider = widget.repository.aiProvider;
  }

  @override
  void dispose() {
    _keyCtrl.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() {
      _testing = true;
      _testStatus = 'Testing ${_selectedProvider.shortLabel}...';
    });
    final probe = VoiceIntentService(
      apiKey: _keyCtrl.text.trim(),
      provider: _selectedProvider,
    );
    final result = await probe.testConnection();
    if (!mounted) return;
    setState(() {
      _testing = false;
      _testStatus = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Hands-Free Voice AI Provider'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose your free AI brain (Gemini 2.5 Flash recommended for Indian languages, Groq for ultra-fast replies, or Hugging Face open-source Qwen 2.5):',
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: VoiceAiProvider.values.map((p) {
                return ChoiceChip(
                  selected: _selectedProvider == p,
                  onSelected: (_) => setState(() => _selectedProvider = p),
                  label: Text(p.shortLabel),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _keyCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: switch (_selectedProvider) {
                  VoiceAiProvider.gemini => 'Gemini API Key (AIza...)',
                  VoiceAiProvider.groq => 'Groq API Key (gsk_...)',
                  VoiceAiProvider.huggingFace => 'Hugging Face Token (hf_...)',
                },
                hintText: 'Optional — stored locally on device',
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _testing ? null : _testConnection,
              icon: const Icon(Icons.bolt_rounded),
              label: Text(_testing ? 'Testing...' : 'Test AI Connection'),
            ),
            if (_testStatus != null) ...[
              const SizedBox(height: 8),
              Text(
                _testStatus!,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: WeCareColors.deepSageAccessible,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await widget.repository.setGeminiApiKey('');
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text('Use Offline Mode'),
        ),
        ElevatedButton(
          onPressed: () async {
            await widget.repository.setAiProvider(_selectedProvider);
            await widget.repository.setGeminiApiKey(_keyCtrl.text);
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text('Save & Activate'),
        ),
      ],
    );
  }
}

class _AddNeighbourDialog extends StatefulWidget {
  const _AddNeighbourDialog({required this.repository});

  final EcosystemRepository repository;

  @override
  State<_AddNeighbourDialog> createState() => _AddNeighbourDialogState();
}

class _AddNeighbourDialogState extends State<_AddNeighbourDialog> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _houseCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _houseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Link Nearest Neighbour (No App Needed)'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Neighbour Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Mobile Number'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _houseCtrl,
            decoration: const InputDecoration(labelText: 'House / Flat #'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nameCtrl.text.trim().isNotEmpty &&
                _phoneCtrl.text.trim().isNotEmpty) {
              widget.repository.addLinkedNeighbour(
                name: _nameCtrl.text.trim(),
                phone: _phoneCtrl.text.trim(),
                houseLabel: _houseCtrl.text.trim().isEmpty
                    ? 'Nearby'
                    : _houseCtrl.text.trim(),
              );
            }
            Navigator.of(context).pop();
          },
          child: const Text('Save Number'),
        ),
      ],
    );
  }
}

class _RemoteMedicineDialog extends StatefulWidget {
  const _RemoteMedicineDialog({required this.repository});

  final EcosystemRepository repository;

  @override
  State<_RemoteMedicineDialog> createState() => _RemoteMedicineDialogState();
}

class _RemoteMedicineDialogState extends State<_RemoteMedicineDialog> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _dosageCtrl =
      TextEditingController(text: '1 Tablet • After Food');
  final TextEditingController _slotCtrl =
      TextEditingController(text: '2:00 PM');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dosageCtrl.dispose();
    _slotCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add / Update Parent Medicine'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Medicine Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _dosageCtrl,
            decoration: const InputDecoration(labelText: 'Dosage & Note'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _slotCtrl,
            decoration:
                const InputDecoration(labelText: 'Time Label (e.g. 2:00 PM)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_nameCtrl.text.trim().isNotEmpty) {
              await widget.repository.addOrUpdateMedicine(
                name: _nameCtrl.text,
                dosage: _dosageCtrl.text,
                slotLabel: _slotCtrl.text,
                hour24: 14,
                minute: 0,
              );
            }
            if (context.mounted) Navigator.of(context).pop();
          },
          child: const Text('Save & Sync Alarm'),
        ),
      ],
    );
  }
}
