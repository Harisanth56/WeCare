import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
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

/// Persistent floating Voice Mitr bottom bar pinned across Senior screens.
class PersistentVoiceMitrBar extends StatelessWidget {
  const PersistentVoiceMitrBar({
    super.key,
    required this.onOpenVoiceMitr,
  });

  final VoidCallback onOpenVoiceMitr;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onOpenVoiceMitr,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              backgroundColor: WeCareColors.terracottaDark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: const Icon(Icons.mic_rounded, size: 28),
            label: Text(
              l10n.tapToSpeak,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the interactive Agentic Voice Mitr sheet with hands-free live
/// listening, conversational chat memory, and 1-step verbal/tap confirmation.
Future<void> showVoiceMitrSheet({
  required BuildContext context,
  required EcosystemRepository repository,
  required VoiceIntentService intentService,
  required VoiceSpeechService speechService,
  ExternalLaunchService? launchService,
}) async {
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
    ),
  );
  await speechService.stopListening();
  await speechService.stopSpeaking();
}

class _VoiceMitrSheetBody extends StatefulWidget {
  const _VoiceMitrSheetBody({
    required this.repository,
    required this.intentService,
    required this.speechService,
    this.launchService,
  });

  final EcosystemRepository repository;
  final VoiceIntentService intentService;
  final VoiceSpeechService speechService;
  final ExternalLaunchService? launchService;

  @override
  State<_VoiceMitrSheetBody> createState() => _VoiceMitrSheetBodyState();
}

class _VoiceMitrSheetBodyState extends State<_VoiceMitrSheetBody> {
  final TextEditingController _controller = TextEditingController();
  final List<VoiceChatTurn> _messages = <VoiceChatTurn>[];
  VoiceIntentPlan? _pendingPlan;
  bool _busy = false;
  bool _handsFreeLoop = true;
  bool _micAvailable = true;

  static const _quickChips = <String>[
    'My kitchen tap is leaking, send a plumber',
    'I took my morning medicine',
    'Tell my daughter I am doing good',
    'Where is my medical card?',
    'Check an SMS scam',
    'Make it simpler',
  ];

  @override
  void initState() {
    super.initState();
    final name = widget.repository.medicalCard.seniorName;
    _messages.add(
      VoiceChatTurn(
        isUser: false,
        text:
            'Namaste $name! I am your Voice Mitr friend. Just speak naturally—no need to press record—or tap a phrase below.',
        usedGemini: widget.intentService.hasGeminiKey,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _handsFreeLoop) {
        _startLiveListening();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _startLiveListening() async {
    if (!mounted || _busy || widget.speechService.isListening) return;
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
    final plan = _pendingPlan;
    if (plan == null) return;
    await widget.repository.executeConfirmedVoicePlan(
      plan,
      launchService: widget.launchService,
    );
    final reply = customSpokenReply ?? 'Done! Your request has been sent safely.';
    if (!mounted) return;
    setState(() {
      _pendingPlan = null;
      _messages.add(VoiceChatTurn(isUser: false, text: reply));
    });
    await widget.speechService.speakAndWait(
      reply,
      localeCode: widget.repository.localeCode,
    );
  }

  Future<void> _cancelPendingPlan({String? customSpokenReply}) async {
    if (_pendingPlan == null) return;
    final reply = customSpokenReply ?? 'No problem at all—cancelled. Nothing was sent.';
    if (!mounted) return;
    setState(() {
      _pendingPlan = null;
      _messages.add(VoiceChatTurn(isUser: false, text: reply));
    });
    await widget.speechService.speakAndWait(
      reply,
      localeCode: widget.repository.localeCode,
    );
  }

  Future<void> _submitUtterance(String text) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty || _busy) return;

    await widget.speechService.stopListening();
    if (!mounted) return;

    setState(() {
      _busy = true;
      _controller.clear();
      _messages.add(VoiceChatTurn(isUser: true, text: cleaned));
    });

    final elderContext = widget.repository.buildVoiceContext(
      hasPendingConfirmation: _pendingPlan != null,
      pendingConfirmationSummary: _pendingPlan?.confirmLabel,
    );
    final plan = await widget.intentService.resolveIntent(
      cleaned,
      context: elderContext,
    );

    if (!mounted) return;

    if (plan.actionType == VoiceActionType.confirmPending &&
        _pendingPlan != null) {
      setState(() => _busy = false);
      await _confirmPendingPlan(customSpokenReply: plan.spokenReply);
      if (mounted && _handsFreeLoop && _micAvailable) {
        await _startLiveListening();
      }
      return;
    }

    if (plan.actionType == VoiceActionType.cancelPending &&
        _pendingPlan != null) {
      setState(() => _busy = false);
      await _cancelPendingPlan(customSpokenReply: plan.spokenReply);
      if (mounted && _handsFreeLoop && _micAvailable) {
        await _startLiveListening();
      }
      return;
    }

    if (!plan.requiresConfirmation) {
      await widget.repository.executeConfirmedVoicePlan(
        plan,
        launchService: widget.launchService,
      );
    }

    if (!mounted) return;
    setState(() {
      _busy = false;
      _messages.add(
        VoiceChatTurn(
          isUser: false,
          text: plan.spokenReply,
          usedGemini: plan.usedGemini,
        ),
      );
      _pendingPlan = plan.requiresConfirmation ? plan : null;
    });

    await widget.speechService.speakAndWait(
      plan.spokenReply,
      localeCode: widget.repository.localeCode,
    );

    // Automatically re-arm microphone after speaking for hands-free flow.
    if (mounted &&
        _handsFreeLoop &&
        _micAvailable &&
        plan.actionType != VoiceActionType.triggerSos) {
      await _startLiveListening();
    }
  }

  Future<void> _toggleMic() async {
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
        _messages.add(
          const VoiceChatTurn(
            isUser: false,
            text:
                'Microphone is unavailable on this device—tap any phrase below or type to chat with me.',
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleMessages = _messages.length > 4
        ? _messages.sublist(_messages.length - 4)
        : _messages;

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
                          'Voice Mitr Friend',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: WeCareColors.charcoalInk,
                          ),
                        ),
                      ),
                      Text(
                        widget.intentService.hasGeminiKey
                            ? 'Gemini Friend AI Active • Warm Neural Voice'
                            : 'Friendly Offline Mode • Add free Gemini key in Family view',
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
                if (!listening && !speaking && !_busy) {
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
                            listening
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
                            listening
                                ? (liveWords.isEmpty
                                    ? 'Listening live... speak naturally, pause when done'
                                    : '"$liveWords"')
                                : speaking
                                    ? 'Voice Mitr is speaking...'
                                    : 'Thinking like a friend...',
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
                          msg.isUser ? 'You: ${msg.text}' : msg.text,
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
                  if (_pendingPlan != null) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _confirmPendingPlan(),
                          icon: const Icon(Icons.check_rounded),
                          label: Text(
                            _pendingPlan!.confirmLabel ?? 'Yes, Confirm',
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
                    onPressed: _busy ? null : () => _submitUtterance(phrase),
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
                      labelText: 'Talk or type to Voice Mitr',
                      hintText: 'Ask anything like a friend...',
                    ),
                    onSubmitted: _submitUtterance,
                  ),
                ),
                const SizedBox(width: 10),
                Semantics(
                  button: true,
                  label: 'Send message to Voice Mitr',
                  excludeSemantics: true,
                  child: SizedBox(
                    height: 58,
                    child: ElevatedButton(
                      onPressed:
                          _busy ? null : () => _submitUtterance(_controller.text),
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
                    backgroundColor: listening
                        ? WeCareColors.sosCrimsonDark
                        : WeCareColors.terracottaDark,
                    minimumSize: const Size(double.infinity, 60),
                  ),
                  icon: Icon(
                    listening ? Icons.pause_rounded : Icons.mic_rounded,
                    size: 28,
                  ),
                  label: Text(
                    listening
                        ? 'Listening Live... Tap to Pause'
                        : 'Start Hands-Free Live Talk',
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
