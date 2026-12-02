import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/data/services/jozz_assistant_controller.dart';
import 'package:wecare/data/services/voice_intent_service.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';
import 'package:wecare/l10n/app_localizations.dart';
import 'package:wecare/ui/core/wecare_theme.dart';

/// Prominent speaker button that reads card content aloud via TTS.
class ReadAloudButton extends StatelessWidget {
  const ReadAloudButton({
    super.key,
    required this.textToRead,
    required this.speechService,
    required this.localeCode,
    this.compact = false,
  });

  final String textToRead;
  final VoiceSpeechService speechService;
  final String localeCode;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: speechService,
      builder: (context, _) {
        final speaking = speechService.isSpeaking;
        return OutlinedButton.icon(
          onPressed: () {
            if (speaking) {
              speechService.stopSpeaking();
            } else {
              speechService.speak(textToRead, localeCode: localeCode);
            }
          },
          style: OutlinedButton.styleFrom(
            minimumSize: Size(compact ? 56 : 120, 56),
            padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
            backgroundColor: speaking
                ? WeCareColors.calmIndigo
                : WeCareColors.indigoSoftBg,
            foregroundColor:
                speaking ? Colors.white : WeCareColors.calmIndigo,
            side: const BorderSide(color: WeCareColors.calmIndigo, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: Icon(
            speaking ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
            size: 24,
          ),
          label: Text(
            speaking ? 'Stop' : l10n.readAloud,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        );
      },
    );
  }
}

/// Calm Circular Medicine Ring (2/3) so seniors grasp daily progress at a glance.
class MedicineProgressRing extends StatelessWidget {
  const MedicineProgressRing({
    super.key,
    required this.taken,
    required this.total,
  });

  final int taken;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total <= 0 ? 0.0 : (taken / total).clamp(0.0, 1.0);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.45);
    final diameter = 72.0 * textScale;
    return Semantics(
      label: '$taken of $total medicines taken today',
      excludeSemantics: true,
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: diameter,
              height: diameter,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 8,
                backgroundColor: WeCareColors.warmBorder,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  WeCareColors.deepSageAccessible,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$taken/$total',
                  style: WeCareTheme.monoStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: WeCareColors.deepSageAccessible,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tinted 52x52 icon medallion for crisp, non-clinical visual hierarchy.
class CalmIconMedallion extends StatelessWidget {
  const CalmIconMedallion({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    this.size = 54,
  });

  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: iconColor, size: size * 0.56),
      ),
    );
  }
}

/// Warm initials avatar for family, neighbours, and volunteers.
class CalmAvatarBadge extends StatelessWidget {
  const CalmAvatarBadge({
    super.key,
    required this.initials,
    required this.backgroundColor,
    this.foregroundColor = Colors.white,
    this.radius = 22,
  });

  final String initials;
  final Color backgroundColor;
  final Color foregroundColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: backgroundColor,
        child: Text(
          initials,
          style: TextStyle(
            fontSize: radius * 0.72,
            fontWeight: FontWeight.w800,
            color: foregroundColor,
          ),
        ),
      ),
    );
  }
}

/// Visual QR graphic widget used in Family QR Handshake & UPI Practice.
class VisualQrPreviewCard extends StatelessWidget {
  const VisualQrPreviewCard({
    super.key,
    required this.codeLabel,
    this.paired = false,
  });

  final String codeLabel;
  final bool paired;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      excludeSemantics: true,
      label: paired
          ? 'Verified family pairing QR code $codeLabel'
          : 'Family pairing QR code $codeLabel',
      child: Container(
        constraints: const BoxConstraints(minWidth: 156, minHeight: 156),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: paired ? WeCareColors.sageSoftBg : WeCareColors.cardWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: WeCareColors.deepSageAccessible,
            width: 2.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              paired ? Icons.verified_rounded : Icons.qr_code_2_rounded,
              size: 84,
              color: WeCareColors.deepSageAccessible,
            ),
            const SizedBox(height: 6),
            Text(
              codeLabel,
              style: WeCareTheme.monoStyle(
                fontSize: 15,
                color: WeCareColors.deepSageAccessible,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pinned Back to Home header for every Senior sub-screen (zero dead-ends).
class SeniorSubPageHeader extends StatelessWidget {
  const SeniorSubPageHeader({
    super.key,
    required this.title,
    required this.onBackHome,
    required this.speechService,
    required this.localeCode,
    this.readSummary,
  });

  final String title;
  final VoidCallback onBackHome;
  final VoiceSpeechService speechService;
  final String localeCode;
  final String? readSummary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      decoration: const BoxDecoration(
        color: WeCareColors.cardWhite,
        border: Border(
          bottom: BorderSide(color: WeCareColors.warmBorder, width: 1.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: onBackHome,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(120, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  backgroundColor: WeCareColors.surfaceSubtle,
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
              if (readSummary != null)
                ReadAloudButton(
                  textToRead: readSummary!,
                  speechService: speechService,
                  localeCode: localeCode,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
    );
  }
}

/// Multilingual pill (`EN | हि | मल | तं`) keeping touch targets >= 56dp high.
class LanguageSwitchPill extends StatelessWidget {
  const LanguageSwitchPill({
    super.key,
    required this.currentLocale,
    required this.onSelected,
  });

  final String currentLocale;
  final ValueChanged<String> onSelected;

  static const _options = <(String code, String label, String fullName)>[
    ('en', 'EN', 'English'),
    ('hi', 'हि', 'Hindi'),
    ('ml', 'മല', 'Malayalam'),
    ('ta', 'த', 'Tamil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: WeCareColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: WeCareColors.strongBorder, width: 1.5),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _options.map((entry) {
          final isSelected = currentLocale == entry.$1;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Semantics(
              button: true,
              selected: isSelected,
              excludeSemantics: true,
              label: 'Switch language to ${entry.$3}',
              child: InkWell(
                onTap: () => onSelected(entry.$1),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? WeCareColors.deepSageAccessible
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    entry.$2,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color:
                          isSelected ? Colors.white : WeCareColors.charcoalInk,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Opens the confirmation-guarded Simple vs Intermediate picker sheet.
Future<void> showSafeModePickerSheet({
  required BuildContext context,
  required EcosystemRepository repository,
}) async {
  final l10n = AppLocalizations.of(context);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: WeCareColors.warmIvory,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.chooseViewTitle,
                  style: Theme.of(ctx).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 8),
              if (repository.isModeLocked)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: WeCareColors.amberSoftBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: WeCareColors.amberBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      const ExcludeSemantics(
                        child: Icon(
                          Icons.lock_rounded,
                          color: WeCareColors.amberBorder,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.modeLockedNote,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: WeCareColors.charcoalInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                const Text(
                  'Nothing changes until you tap one of the options below.',
                  style: TextStyle(fontSize: 17, color: WeCareColors.inkMuted),
                ),
              const SizedBox(height: 16),
              _ModeChoiceCard(
                title: '${l10n.viewSimple} Mode (Voice-First)',
                subtitle: '1 zero-scroll screen with 4 giant buttons + Voice Mitr.',
                selected: repository.seniorViewMode == SeniorViewMode.simple,
                enabled: !repository.isModeLocked,
                onTap: () async {
                  await repository.setSeniorViewMode(SeniorViewMode.simple);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
              ),
              const SizedBox(height: 12),
              _ModeChoiceCard(
                title: '${l10n.viewIntermediate} Mode (Guided Cards)',
                subtitle:
                    'Living Day Note + 4 visual cards (Medicines, Services, Silver Wisdom, Scam Shield).',
                selected:
                    repository.seniorViewMode == SeniorViewMode.intermediate,
                enabled: !repository.isModeLocked,
                onTap: () async {
                  await repository.setSeniorViewMode(
                    SeniorViewMode.intermediate,
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l10n.keepCurrentView),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ModeChoiceCard extends StatelessWidget {
  const _ModeChoiceCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      excludeSemantics: true,
      label: '$title. $subtitle',
      child: InkWell(
        onTap: enabled ? onTap : null,
        focusColor: WeCareColors.calmIndigo.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.65,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected
                ? WeCareColors.sageSoftBg
                : WeCareColors.cardWhite,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? WeCareColors.deepSageAccessible
                  : WeCareColors.strongBorder,
              width: selected ? 2.5 : 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected
                    ? WeCareColors.deepSageAccessible
                    : WeCareColors.inkMuted,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: WeCareColors.charcoalInk,
                      ),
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
            ],
          ),
        ),
      ),
      ),
    );
  }
}

/// Persistent floating Jozz hands-free bar pinned across Senior screens.
class PersistentVoiceMitrBar extends StatelessWidget {
  const PersistentVoiceMitrBar({
    super.key,
    required this.onOpenVoiceMitr,
    this.jozzController,
  });

  final VoidCallback onOpenVoiceMitr;
  final JozzAssistantController? jozzController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = jozzController;

    if (controller == null) {
      return _buildBar(
        context: context,
        label: l10n.tapToSpeak,
        isAwake: false,
        isPaused: false,
        isSpeaking: false,
        onTogglePause: null,
      );
    }

    return ListenableBuilder(
      listenable: Listenable.merge([controller, controller.speechService]),
      builder: (context, _) {
        final speech = controller.speechService;
        final isAwake = controller.isAwake;
        final isPaused = controller.isPaused;
        final isSpeaking = speech.isSpeaking;
        final isBusy = controller.isBusy;
        final partial = controller.partialTranscript;

        String label;
        if (isPaused) {
          label = 'Jozz Paused • Tap Mic to Resume';
        } else if (isBusy) {
          label = 'Jozz is thinking...';
        } else if (isSpeaking) {
          label = 'Jozz is speaking... (Tap to view)';
        } else if (isAwake && partial.isNotEmpty) {
          label = 'Jozz: "$partial"';
        } else if (isAwake) {
          label = 'Jozz is listening... speak naturally';
        } else if (partial.isNotEmpty) {
          label = 'Hearing: "$partial"';
        } else {
          label = 'Say "Hey Jozz" • Hands-Free Active';
        }

        return _buildBar(
          context: context,
          label: label,
          isAwake: isAwake,
          isPaused: isPaused,
          isSpeaking: isSpeaking,
          onTogglePause: controller.togglePaused,
        );
      },
    );
  }

  Widget _buildBar({
    required BuildContext context,
    required String label,
    required bool isAwake,
    required bool isPaused,
    required bool isSpeaking,
    required VoidCallback? onTogglePause,
  }) {
    final bgColor = isPaused
        ? WeCareColors.calmIndigo
        : (isAwake || isSpeaking)
            ? WeCareColors.deepSageAccessible
            : WeCareColors.terracottaDark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: const BoxDecoration(
        color: WeCareColors.cardWhite,
        border: Border(
          top: BorderSide(color: WeCareColors.warmBorder, width: 1.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onOpenVoiceMitr,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  backgroundColor: bgColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: Icon(
                  isSpeaking
                      ? Icons.volume_up_rounded
                      : isAwake
                          ? Icons.graphic_eq_rounded
                          : Icons.mic_rounded,
                  size: 26,
                ),
                label: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (onTogglePause != null) ...[
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: isPaused
                    ? 'Resume Jozz hands-free listening'
                    : 'Pause Jozz hands-free listening',
                excludeSemantics: true,
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: onTogglePause,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      side: BorderSide(color: bgColor, width: 1.75),
                      foregroundColor: bgColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Icon(
                      isPaused ? Icons.mic_off_rounded : Icons.hearing_rounded,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Opens the interactive Agentic Jozz sheet with hands-free live listening,
/// conversational chat memory, and 1-step verbal/tap confirmation.
Future<void> showVoiceMitrSheet({
  required BuildContext context,
  required EcosystemRepository repository,
  required VoiceIntentService intentService,
  required VoiceSpeechService speechService,
  ExternalLaunchService? launchService,
  JozzAssistantController? jozzController,
}) async {
  if (jozzController != null && !jozzController.isAwake) {
    // Greet immediately by name when opened via tap.
    jozzController.wakeWithGreeting();
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: WeCareColors.warmIvory,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _VoiceMitrSheetBody(
      repository: repository,
      intentService: intentService,
      speechService: speechService,
      launchService: launchService,
      jozzController: jozzController,
    ),
  );
  // Only stop mic on close if there is no global hands-free Jozz controller.
  if (jozzController == null) {
    await speechService.stopListening();
    await speechService.stopSpeaking();
  }
}

class _VoiceMitrSheetBody extends StatefulWidget {
  const _VoiceMitrSheetBody({
    required this.repository,
    required this.intentService,
    required this.speechService,
    this.launchService,
    this.jozzController,
  });

  final EcosystemRepository repository;
  final VoiceIntentService intentService;
  final VoiceSpeechService speechService;
  final ExternalLaunchService? launchService;
  final JozzAssistantController? jozzController;

  @override
  State<_VoiceMitrSheetBody> createState() => _VoiceMitrSheetBodyState();
}

class _VoiceMitrSheetBodyState extends State<_VoiceMitrSheetBody> {
  final TextEditingController _controller = TextEditingController();
  final List<VoiceChatTurn> _fallbackMessages = <VoiceChatTurn>[];
  VoiceIntentPlan? _fallbackPendingPlan;
  bool _fallbackBusy = false;
  bool _handsFreeLoop = true;
  bool _micAvailable = true;

  static const _quickChips = <String>[
    'What is my medicine schedule?',
    'Call my daughter Meera',
    'My kitchen tap is leaking, send a plumber',
    'I took my morning medicine',
    'Tell me a joke',
    'Check an SMS scam',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.jozzController == null) {
      final name = widget.repository.medicalCard.seniorName;
      _fallbackMessages.add(
        VoiceChatTurn(
          isUser: false,
          text: VoiceIntentService.buildWakeGreeting(name),
          usedGemini: widget.intentService.hasGeminiKey,
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _handsFreeLoop) {
          _startFallbackLiveListening();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _startFallbackLiveListening() async {
    if (!mounted || _fallbackBusy || widget.speechService.isListening) return;
    final started = await widget.speechService.startHandsFreeListening(
      localeCode: widget.repository.localeCode,
      onPartialResult: (words) {
        if (!mounted) return;
        _controller.text = words;
      },
      onFinalResult: (words) {
        if (!mounted || words.trim().isEmpty) return;
        _submitUtterance(words);
      },
    );
    if (!started && mounted) {
      setState(() {
        _micAvailable = false;
      });
    }
  }

  Future<void> _confirmPendingPlan({String? customSpokenReply}) async {
    final jozz = widget.jozzController;
    if (jozz != null) {
      await jozz.confirmPendingFromUi();
      return;
    }
    final plan = _fallbackPendingPlan;
    if (plan == null) return;
    final overrideReply = await widget.repository.executeConfirmedVoicePlan(
      plan,
      launchService: widget.launchService,
    );
    final reply = overrideReply ??
        customSpokenReply ??
        'Done! Your request has been sent safely.';
    if (!mounted) return;
    setState(() {
      _fallbackPendingPlan = null;
      _fallbackMessages.add(VoiceChatTurn(isUser: false, text: reply));
    });
    await widget.speechService.speakAndWait(
      reply,
      localeCode: widget.repository.localeCode,
    );
  }

  Future<void> _cancelPendingPlan({String? customSpokenReply}) async {
    final jozz = widget.jozzController;
    if (jozz != null) {
      await jozz.cancelPendingFromUi();
      return;
    }
    if (_fallbackPendingPlan == null) return;
    final reply =
        customSpokenReply ?? 'No problem at all—cancelled. Nothing was sent.';
    if (!mounted) return;
    setState(() {
      _fallbackPendingPlan = null;
      _fallbackMessages.add(VoiceChatTurn(isUser: false, text: reply));
    });
    await widget.speechService.speakAndWait(
      reply,
      localeCode: widget.repository.localeCode,
    );
  }

  Future<void> _submitUtterance(String text) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;

    final jozz = widget.jozzController;
    if (jozz != null) {
      _controller.clear();
      await jozz.handleSpokenInput(cleaned, bypassWakeCheck: true);
      return;
    }

    if (_fallbackBusy) return;
    await widget.speechService.stopListening();
    if (!mounted) return;

    setState(() {
      _fallbackBusy = true;
      _controller.clear();
      _fallbackMessages.add(VoiceChatTurn(isUser: true, text: cleaned));
    });

    final elderContext = widget.repository.buildVoiceContext(
      hasPendingConfirmation: _fallbackPendingPlan != null,
      pendingConfirmationSummary: _fallbackPendingPlan?.confirmLabel,
    );
    final plan = await widget.intentService.resolveIntent(
      cleaned,
      context: elderContext,
    );

    if (!mounted) return;

    if (plan.actionType == VoiceActionType.confirmPending &&
        _fallbackPendingPlan != null) {
      setState(() => _fallbackBusy = false);
      await _confirmPendingPlan(customSpokenReply: plan.spokenReply);
      if (mounted && _handsFreeLoop && _micAvailable) {
        await _startFallbackLiveListening();
      }
      return;
    }

    if (plan.actionType == VoiceActionType.cancelPending &&
        _fallbackPendingPlan != null) {
      setState(() => _fallbackBusy = false);
      await _cancelPendingPlan(customSpokenReply: plan.spokenReply);
      if (mounted && _handsFreeLoop && _micAvailable) {
        await _startFallbackLiveListening();
      }
      return;
    }

    String? overrideReply;
    if (!plan.requiresConfirmation) {
      overrideReply = await widget.repository.executeConfirmedVoicePlan(
        plan,
        launchService: widget.launchService,
      );
    }

    if (!mounted) return;
    final reply = overrideReply ?? plan.spokenReply;
    setState(() {
      _fallbackBusy = false;
      _fallbackMessages.add(
        VoiceChatTurn(
          isUser: false,
          text: reply,
          usedGemini: plan.usedGemini,
        ),
      );
      _fallbackPendingPlan = plan.requiresConfirmation ? plan : null;
    });

    await widget.speechService.speakAndWait(
      reply,
      localeCode: widget.repository.localeCode,
    );

    if (mounted &&
        _handsFreeLoop &&
        _micAvailable &&
        plan.actionType != VoiceActionType.triggerSos) {
      await _startFallbackLiveListening();
    }
  }

  Future<void> _toggleMic() async {
    final jozz = widget.jozzController;
    if (jozz != null) {
      await jozz.togglePaused();
      return;
    }
    if (widget.speechService.isListening) {
      await widget.speechService.stopListening();
      return;
    }
    final started = await widget.speechService.startHandsFreeListening(
      localeCode: widget.repository.localeCode,
      onPartialResult: (words) {
        if (!mounted) return;
        _controller.text = words;
      },
      onFinalResult: (words) {
        if (!mounted || words.trim().isEmpty) return;
        _submitUtterance(words);
      },
    );
    if (!started && mounted) {
      setState(() {
        _micAvailable = false;
        _fallbackMessages.add(
          const VoiceChatTurn(
            isUser: false,
            text:
                'Microphone is unavailable on this device—tap any phrase below or type to chat with Jozz.',
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final jozz = widget.jozzController;
    if (jozz != null) {
      return ListenableBuilder(
        listenable: Listenable.merge([jozz, widget.speechService]),
        builder: (context, _) => _buildSheetContent(
          context: context,
          messages: jozz.messages,
          pendingPlan: jozz.pendingPlan,
          busy: jozz.isBusy,
          isAwake: jozz.isAwake,
          isPaused: jozz.isPaused,
        ),
      );
    }
    return _buildSheetContent(
      context: context,
      messages: _fallbackMessages,
      pendingPlan: _fallbackPendingPlan,
      busy: _fallbackBusy,
      isAwake: true,
      isPaused: false,
    );
  }

  Widget _buildSheetContent({
    required BuildContext context,
    required List<VoiceChatTurn> messages,
    required VoiceIntentPlan? pendingPlan,
    required bool busy,
    required bool isAwake,
    required bool isPaused,
  }) {
    final visibleMessages =
        messages.length > 5 ? messages.sublist(messages.length - 5) : messages;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const ExcludeSemantics(
                  child: Icon(
                    Icons.record_voice_over_rounded,
                    color: WeCareColors.terracottaDark,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: const Text(
                          'Jozz — Hands-Free AI Friend',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: WeCareColors.charcoalInk,
                          ),
                        ),
                      ),
                      Text(
                        widget.intentService.hasGeminiKey
                            ? 'Say "Hey Jozz" anytime • Gemini AI + Offline Companion'
                            : 'Say "Hey Jozz" anytime • Smart Offline Companion (\$0)',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: WeCareColors.deepSageAccessible,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, size: 28),
                  tooltip: 'Close',
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Live hands-free listening status & partial transcript
            ListenableBuilder(
              listenable: widget.speechService,
              builder: (context, _) {
                final listening = widget.speechService.isListening;
                final speaking = widget.speechService.isSpeaking;
                final liveWords = widget.speechService.liveTranscript;
                if (!listening && !speaking && !busy && !isPaused) {
                  return const SizedBox.shrink();
                }
                return Semantics(
                  container: true,
                  liveRegion: true,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: listening
                          ? WeCareColors.terracottaSoftBg
                          : WeCareColors.sageSoftBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: listening
                            ? WeCareColors.terracottaDark
                            : WeCareColors.deepSageAccessible,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            isPaused
                                ? Icons.mic_off_rounded
                                : listening
                                    ? Icons.hearing_rounded
                                    : speaking
                                        ? Icons.volume_up_rounded
                                        : Icons.hourglass_top_rounded,
                            color: listening
                                ? WeCareColors.terracottaDark
                                : WeCareColors.deepSageAccessible,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isPaused
                                ? 'Jozz mic is paused. Tap Resume below to talk hands-free.'
                                : listening
                                    ? (liveWords.isEmpty
                                        ? (isAwake
                                            ? 'Jozz is listening... speak naturally'
                                            : 'Standby: Say "Hey Jozz" to wake me up')
                                        : '"$liveWords"')
                                    : speaking
                                        ? 'Jozz is speaking...'
                                        : 'Jozz is thinking...',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: WeCareColors.charcoalInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            // Conversational Chat Bubbles
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: WeCareColors.cardWhite,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: WeCareColors.warmBorder,
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...visibleMessages.asMap().entries.map((entry) {
                    final isLatestAssistant =
                        entry.key == visibleMessages.length - 1 &&
                            !entry.value.isUser;
                    final msg = entry.value;
                    final bubble = Align(
                      alignment: msg.isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: msg.isUser
                              ? WeCareColors.indigoSoftBg
                              : WeCareColors.warmIvory,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: msg.isUser
                                ? WeCareColors.calmIndigo
                                : WeCareColors.warmBorder,
                          ),
                        ),
                        child: Text(
                          msg.isUser ? 'You: ${msg.text}' : 'Jozz: ${msg.text}',
                          style: const TextStyle(
                            fontSize: 18,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                            color: WeCareColors.charcoalInk,
                          ),
                        ),
                      ),
                    );
                    if (isLatestAssistant) {
                      return Semantics(
                        container: true,
                        liveRegion: true,
                        child: bubble,
                      );
                    }
                    return bubble;
                  }),
                  if (pendingPlan != null) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _confirmPendingPlan(),
                          icon: const Icon(Icons.check_rounded),
                          label: Text(
                            pendingPlan.confirmLabel ?? 'Yes, Confirm',
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => _cancelPendingPlan(),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickChips.map((phrase) {
                return ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: ActionChip(
                    onPressed: busy ? null : () => _submitUtterance(phrase),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    backgroundColor: WeCareColors.terracottaSoftBg,
                    side: const BorderSide(
                      color: WeCareColors.warmTerracotta,
                      width: 1.5,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    label: Text(
                      '"$phrase"',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: WeCareColors.charcoalInk,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(fontSize: 18),
                    decoration: const InputDecoration(
                      labelText: 'Talk or type to Jozz',
                      hintText: 'Ask anything like a friend...',
                    ),
                    onSubmitted: _submitUtterance,
                  ),
                ),
                const SizedBox(width: 10),
                Semantics(
                  button: true,
                  label: 'Send message to Jozz',
                  excludeSemantics: true,
                  child: SizedBox(
                    height: 58,
                    child: ElevatedButton(
                      onPressed:
                          busy ? null : () => _submitUtterance(_controller.text),
                      child: const Icon(Icons.send_rounded, size: 24),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: widget.speechService,
              builder: (context, _) {
                final listening = widget.speechService.isListening;
                return ElevatedButton.icon(
                  onPressed: _toggleMic,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isPaused
                        ? WeCareColors.deepSageAccessible
                        : listening
                            ? WeCareColors.sosCrimsonDark
                            : WeCareColors.terracottaDark,
                    minimumSize: const Size(double.infinity, 60),
                  ),
                  icon: Icon(
                    isPaused
                        ? Icons.mic_rounded
                        : listening
                            ? Icons.pause_rounded
                            : Icons.mic_rounded,
                    size: 28,
                  ),
                  label: Text(
                    isPaused
                        ? 'Resume Hands-Free "Hey Jozz"'
                        : listening
                            ? 'Listening Live... Tap to Pause'
                            : 'Wake Jozz & Talk Live',
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: widget.speechService,
              builder: (context, _) {
                return Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (widget.jozzController == null)
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 56),
                        child: FilterChip(
                          selected: _handsFreeLoop,
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                          onSelected: (v) {
                            setState(() => _handsFreeLoop = v);
                          },
                          label: const Text('Auto-Listen After Reply'),
                        ),
                      ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 56),
                      child: FilterChip(
                        selected: widget.speechService.slowClearSpeech,
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onSelected: (v) {
                          widget.speechService.setSlowClearSpeech(v);
                        },
                        label: const Text('Clear Gentle Pace'),
                      ),
                    ),
                    Text(
                      'Voice: ${widget.speechService.activeVoiceName}',
                      style: const TextStyle(
                        fontSize: 15,
                        color: WeCareColors.inkMuted,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
