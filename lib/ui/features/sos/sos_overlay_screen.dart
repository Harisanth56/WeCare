import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';
import 'package:wecare/l10n/app_localizations.dart';
import 'package:wecare/ui/core/wecare_theme.dart';
import 'package:wecare/ui/core/wecare_widgets.dart';

/// Full-screen 3-second Safe-Cancel SOS & $0 WhatsApp-First Cascade view.
class SosOverlayScreen extends StatelessWidget {
  const SosOverlayScreen({
    super.key,
    required this.repository,
    required this.speechService,
    required this.launchService,
  });

  final EcosystemRepository repository;
  final VoiceSpeechService speechService;
  final ExternalLaunchService launchService;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCountdown = repository.sosPhase == SosPhase.countdown;
    final neighbour = repository.primaryNeighbour;
    final card = repository.medicalCard;

    final whatsAppBody =
        'URGENT WeCare SOS: ${card.seniorName} (${card.age}) at ${card.address} needs help! '
        'Blood: ${card.bloodGroup}, Conditions: ${card.conditions}, Allergy: ${card.allergies}. '
        'Daughter ${card.emergencyContactName} notified.';

    return Scaffold(
      backgroundColor: WeCareColors.warmIvory,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed:
                        isCountdown ? repository.cancelSos : repository.resolveSos,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(120, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      backgroundColor: WeCareColors.cardWhite,
                      foregroundColor: WeCareColors.charcoalInk,
                      elevation: 0,
                      side: const BorderSide(
                        color: WeCareColors.strongBorder,
                        width: 1.5,
                      ),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded, size: 22),
                    label: Text(l10n.backToHome),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: WeCareColors.sosCrimsonDark,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'EMERGENCY SOS',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  ReadAloudButton(
                    textToRead: isCountdown
                        ? '${l10n.sosCountdownTitle} in ${repository.sosSecondsRemaining} seconds. ${l10n.sosCountdownHint}'
                        : '${l10n.sosActiveTitle}. ${l10n.sosDispatchedTo}',
                    speechService: speechService,
                    localeCode: repository.localeCode,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (isCountdown) ...[
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: WeCareColors.sosSoftBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: WeCareColors.sosCrimsonDark,
                        width: 2.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.sosCountdownTitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                        const SizedBox(height: 14),
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: WeCareColors.sosCrimsonDark,
                          child: Text(
                            '${repository.sosSecondsRemaining}',
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.sosCountdownHint,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: WeCareColors.charcoalInk,
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: repository.cancelSos,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 72),
                              backgroundColor: WeCareColors.deepSageAccessible,
                            ),
                            icon: const Icon(
                              Icons.check_circle_rounded,
                              size: 30,
                            ),
                            label: Text(
                              l10n.sosCancelButton,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: WeCareColors.sosSoftBg,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: WeCareColors.sosCrimsonDark,
                        width: 2.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.sosActiveTitle,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: WeCareColors.sosCrimsonDark,
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.sosDispatchedTo,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: WeCareColors.charcoalInk,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          Chip(
                            backgroundColor: WeCareColors.cardWhite,
                            side: const BorderSide(
                              color: WeCareColors.sosCrimson,
                            ),
                            label: Text(
                              repository.sirenMuted
                                  ? 'Local Siren Muted'
                                  : 'Loud Local Siren Playing',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: repository.toggleSirenMuted,
                            child: Text(
                              repository.sirenMuted
                                  ? 'Unmute Siren'
                                  : 'Mute Siren',
                              style: const TextStyle(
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
                ),
                const SizedBox(height: 16),
                const Text(
                  'Zero-App Linked Neighbour Actions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: WeCareColors.charcoalInk,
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
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => launchService.callPhone(neighbour.phone),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 64),
                    backgroundColor: WeCareColors.deepSageAccessible,
                  ),
                  icon: const Icon(Icons.call_rounded, size: 28),
                  label: Text(
                    'Call ${neighbour.name} (${neighbour.distanceLabel})',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () async {
                    await launchService.openWhatsApp(
                      phoneNumber: neighbour.phone,
                      message: whatsAppBody,
                    );
                    repository.markNeighbourWhatsAppDispatched();
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 64),
                    backgroundColor: WeCareColors.whatsAppGreen,
                  ),
                  icon: const Icon(Icons.chat_rounded, size: 28),
                  label: Text(
                    repository.neighbourWhatsAppDispatched
                        ? 'WhatsApp SOS Opened for ${neighbour.name} ✓'
                        : 'Send Pre-Filled WhatsApp SOS (₹0)',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => launchService.callPhone('108'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 60),
                    backgroundColor: WeCareColors.sosCrimsonDark,
                  ),
                  icon: const Icon(Icons.local_hospital_rounded, size: 26),
                  label: const Text('Call 108 Ambulance / 112'),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: WeCareColors.cardWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: WeCareColors.calmIndigo,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Just-In-Time Shared Medical Card (SOS Only)',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: WeCareColors.calmIndigo,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${card.seniorName} (${card.age} yrs) • Blood: ${card.bloodGroup}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Conditions: ${card.conditions}\nAllergy: ${card.allergies}\nAddress: ${card.address}',
                        style: const TextStyle(fontSize: 17, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: repository.resolveSos,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 64),
                    side: const BorderSide(
                      color: WeCareColors.deepSageAccessible,
                      width: 2,
                    ),
                    foregroundColor: WeCareColors.deepSageAccessible,
                  ),
                  icon: const Icon(Icons.verified_user_rounded, size: 26),
                  label: Text(l10n.sosResolvedButton),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
