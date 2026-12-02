import 'package:flutter/material.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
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
              borderRadius: BorderRadius.circular(14),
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
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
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
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: onBackHome,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(140, 56),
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
          const SizedBox(height: 6),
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
      padding: const EdgeInsets.all(4),
      child: Wrap(
        spacing: 4,
        children: _options.map((entry) {
          final isSelected = currentLocale == entry.$1;
          return Semantics(
            button: true,
            selected: isSelected,
            excludeSemantics: true,
            label: 'Switch language to ${entry.$3}',
            child: InkWell(
              onTap: () => onSelected(entry.$1),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? WeCareColors.deepSageAccessible
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  entry.$2,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color:
                        isSelected ? Colors.white : WeCareColors.charcoalInk,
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
              Text(
                l10n.chooseViewTitle,
                style: Theme.of(ctx).textTheme.headlineMedium,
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
                      const Icon(
                        Icons.lock_rounded,
                        color: WeCareColors.amberBorder,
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
                  : WeCareColors.warmBorder,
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
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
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
              minimumSize: const Size(double.infinity, 64),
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

/// Opens the interactive Agentic Voice Mitr sheet with 1-tap chips, mic, and
/// 1-step verbal/tap confirmation for important actions.
Future<void> showVoiceMitrSheet({
  required BuildContext context,
  required EcosystemRepository repository,
  required VoiceIntentService intentService,
  required VoiceSpeechService speechService,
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
    ),
  );
}

class _VoiceMitrSheetBody extends StatefulWidget {
  const _VoiceMitrSheetBody({
    required this.repository,
    required this.intentService,
    required this.speechService,
  });

  final EcosystemRepository repository;
  final VoiceIntentService intentService;
  final VoiceSpeechService speechService;

  @override
  State<_VoiceMitrSheetBody> createState() => _VoiceMitrSheetBodyState();
}

class _VoiceMitrSheetBodyState extends State<_VoiceMitrSheetBody> {
  final TextEditingController _controller = TextEditingController();
  VoiceIntentPlan? _pendingPlan;
  String _assistantReply =
      'Tap a phrase below or speak to me. I can mark medicines, call a plumber, check scams, or switch languages.';
  bool _busy = false;

  static const _quickChips = <String>[
    'My kitchen tap is leaking, send a plumber',
    'I took my morning medicine',
    'Tell my daughter I am doing good',
    'Where is my medical card?',
    'Check an SMS scam',
    'Make it simpler',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submitUtterance(String text) async {
    if (text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _controller.text = text;
    });

    final plan = await widget.intentService.resolveIntent(text);
    await widget.speechService.speak(
      plan.spokenReply,
      localeCode: widget.repository.localeCode,
    );

    if (!plan.requiresConfirmation) {
      await widget.repository.executeConfirmedVoicePlan(plan);
    }

    if (!mounted) return;
    setState(() {
      _busy = false;
      _assistantReply = plan.spokenReply;
      _pendingPlan = plan.requiresConfirmation ? plan : null;
    });
  }

  Future<void> _toggleMic() async {
    if (widget.speechService.isListening) {
      await widget.speechService.stopListening();
      return;
    }
    final started = await widget.speechService.startListening(
      localeCode: widget.repository.localeCode,
      onResult: (words) {
        _controller.text = words;
        if (words.trim().isNotEmpty && !widget.speechService.isListening) {
          _submitUtterance(words);
        }
      },
    );
    if (!started && mounted) {
      setState(() {
        _assistantReply =
            'Microphone unavailable here — tap any phrase chip below or type your request.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                const Icon(
                  Icons.record_voice_over_rounded,
                  color: WeCareColors.terracottaDark,
                  size: 30,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Voice Mitr Helper',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: WeCareColors.charcoalInk,
                    ),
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
            Semantics(
              container: true,
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: WeCareColors.cardWhite,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: WeCareColors.warmBorder,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _assistantReply,
                      style: const TextStyle(
                        fontSize: 18,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                        color: WeCareColors.charcoalInk,
                      ),
                    ),
                    if (_pendingPlan != null) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () async {
                              final plan = _pendingPlan!;
                              await widget.repository.executeConfirmedVoicePlan(
                                plan,
                              );
                              if (!context.mounted) return;
                              setState(() {
                                _pendingPlan = null;
                                _assistantReply =
                                    'Done! Your request has been sent safely.';
                              });
                            },
                            icon: const Icon(Icons.check_rounded),
                            label: Text(
                              _pendingPlan!.confirmLabel ?? 'Yes, Confirm',
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _pendingPlan = null;
                                _assistantReply =
                                    'Cancelled. Nothing was sent.';
                              });
                            },
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickChips.map((phrase) {
                return ActionChip(
                  onPressed: _busy ? null : () => _submitUtterance(phrase),
                  backgroundColor: WeCareColors.terracottaSoftBg,
                  side: const BorderSide(
                    color: WeCareColors.warmTerracotta,
                    width: 1.5,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  label: Text(
                    '"$phrase"',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: WeCareColors.charcoalInk,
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
                      labelText: 'Ask Voice Mitr',
                      hintText: 'Type what you want WeCare to do...',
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
            ElevatedButton.icon(
              onPressed: _toggleMic,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.speechService.isListening
                    ? WeCareColors.sosCrimsonDark
                    : WeCareColors.terracottaDark,
                minimumSize: const Size(double.infinity, 60),
              ),
              icon: Icon(
                widget.speechService.isListening
                    ? Icons.stop_rounded
                    : Icons.mic_rounded,
                size: 28,
              ),
              label: Text(
                widget.speechService.isListening
                    ? 'Listening... Tap to Stop'
                    : 'Tap & Speak Now',
              ),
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
                    FilterChip(
                      selected: widget.speechService.slowClearSpeech,
                      onSelected: (v) {
                        widget.speechService.setSlowClearSpeech(v);
                      },
                      label: const Text('Clear Gentle Pace'),
                    ),
                    Text(
                      'Voice: ${widget.speechService.activeVoiceName}',
                      style: const TextStyle(
                        fontSize: 14,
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
