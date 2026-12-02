import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/data/services/voice_intent_service.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';
import 'package:wecare/l10n/app_localizations.dart';
import 'package:wecare/ui/core/wecare_theme.dart';
import 'package:wecare/ui/core/wecare_widgets.dart';
import 'package:wecare/ui/features/admin/rwa_admin_portal.dart';
import 'package:wecare/ui/features/auth/qr_handshake_sheet.dart';
import 'package:wecare/ui/features/child/child_dashboard_screen.dart';
import 'package:wecare/ui/features/senior/medicines_screen.dart';
import 'package:wecare/ui/features/senior/safe_digital_helper_screen.dart';
import 'package:wecare/ui/features/senior/senior_intermediate_screen.dart';
import 'package:wecare/ui/features/senior/senior_simple_screen.dart';
import 'package:wecare/ui/features/senior/services_screen.dart';
import 'package:wecare/ui/features/senior/silver_wisdom_screen.dart';
import 'package:wecare/ui/features/sos/sos_overlay_screen.dart';
import 'package:wecare/ui/features/split_demo/live_split_view_screen.dart';
import 'package:wecare/ui/features/volunteer/volunteer_hub_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    WeCareApp(
      repository: EcosystemRepository(prefs: prefs),
    ),
  );
}

class WeCareApp extends StatefulWidget {
  const WeCareApp({
    super.key,
    this.repository,
    this.intentService,
    this.speechService,
    this.launchService,
  });

  final EcosystemRepository? repository;
  final VoiceIntentService? intentService;
  final VoiceSpeechService? speechService;
  final ExternalLaunchService? launchService;

  @override
  State<WeCareApp> createState() => _WeCareAppState();
}

class _WeCareAppState extends State<WeCareApp> {
  late final EcosystemRepository _repository;
  late final VoiceIntentService _intentService;
  late final VoiceSpeechService _speechService;
  late final ExternalLaunchService _launchService;
  late final bool _ownsRepository;

  @override
  void initState() {
    super.initState();
    _ownsRepository = widget.repository == null;
    _repository = widget.repository ?? EcosystemRepository();
    _intentService = widget.intentService ?? VoiceIntentService();
    _speechService = widget.speechService ?? VoiceSpeechService();
    _launchService = widget.launchService ?? const ExternalLaunchService();
  }

  @override
  void dispose() {
    if (_ownsRepository) {
      _repository.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _repository,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'WeCare — Age With Dignity',
          theme: WeCareTheme.buildTheme(
            extraLargeText: _repository.extraLargeText,
          ),
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final factor = _repository.extraLargeText ? 1.18 : 1.0;
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(
                  media.textScaler.scale(1.0) * factor,
                ),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          locale: Locale(_repository.localeCode),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: WeCareShell(
            repository: _repository,
            intentService: _intentService,
            speechService: _speechService,
            launchService: _launchService,
          ),
        );
      },
    );
  }
}

class WeCareShell extends StatelessWidget {
  const WeCareShell({
    super.key,
    required this.repository,
    required this.intentService,
    required this.speechService,
    required this.launchService,
  });

  final EcosystemRepository repository;
  final VoiceIntentService intentService;
  final VoiceSpeechService speechService;
  final ExternalLaunchService launchService;

  @override
  Widget build(BuildContext context) {
    if (repository.sosPhase != SosPhase.idle) {
      return SosOverlayScreen(
        repository: repository,
        speechService: speechService,
        launchService: launchService,
      );
    }

    final l10n = AppLocalizations.of(context);
    final isSenior = repository.activeRole == AppRole.senior;

    return Scaffold(
      backgroundColor: WeCareColors.warmIvory,
      body: SafeArea(
        child: Column(
          children: [
            _TopEcosystemHeader(
              repository: repository,
              l10n: l10n,
            ),
            Expanded(
              child: _buildRoleBody(context),
            ),
            if (isSenior)
              PersistentVoiceMitrBar(
                onOpenVoiceMitr: () => showVoiceMitrSheet(
                  context: context,
                  repository: repository,
                  intentService: intentService,
                  speechService: speechService,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleBody(BuildContext context) {
    switch (repository.activeRole) {
      case AppRole.senior:
        switch (repository.seniorSubRoute) {
          case SeniorSubRoute.home:
            return repository.seniorViewMode == SeniorViewMode.simple
                ? SeniorSimpleScreen(
                    repository: repository,
                    speechService: speechService,
                    launchService: launchService,
                    onOpenVoiceMitr: () => showVoiceMitrSheet(
                      context: context,
                      repository: repository,
                      intentService: intentService,
                      speechService: speechService,
                    ),
                  )
                : SeniorIntermediateScreen(
                    repository: repository,
                    speechService: speechService,
                  );
          case SeniorSubRoute.medicines:
            return MedicinesScreen(
              repository: repository,
              speechService: speechService,
            );
          case SeniorSubRoute.services:
            return ServicesScreen(
              repository: repository,
              speechService: speechService,
              launchService: launchService,
            );
          case SeniorSubRoute.silverWisdom:
            return SilverWisdomScreen(
              repository: repository,
              speechService: speechService,
            );
          case SeniorSubRoute.safeDigitalHelper:
            return SafeDigitalHelperScreen(
              repository: repository,
              speechService: speechService,
            );
        }
      case AppRole.child:
        return ChildDashboardScreen(
          repository: repository,
          launchService: launchService,
        );
      case AppRole.volunteer:
        return VolunteerHubScreen(repository: repository);
      case AppRole.admin:
        return RwaAdminPortal(repository: repository);
      case AppRole.splitDemo:
        return LiveSplitViewScreen(
          repository: repository,
          launchService: launchService,
        );
    }
  }
}

class _TopEcosystemHeader extends StatelessWidget {
  const _TopEcosystemHeader({
    required this.repository,
    required this.l10n,
  });

  final EcosystemRepository repository;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final isSenior = repository.activeRole == AppRole.senior;
    final viewLabel = repository.seniorViewMode == SeniorViewMode.simple
        ? l10n.viewSimple
        : l10n.viewIntermediate;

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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const Icon(
                  Icons.volunteer_activism_rounded,
                  color: WeCareColors.deepSageAccessible,
                  size: 26,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.appTitle,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: WeCareColors.charcoalInk,
                        ),
                      ),
                    ),
                    Text(
                      l10n.appTagline,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: WeCareColors.inkMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                if (isSenior) ...[
                  OutlinedButton.icon(
                    onPressed: () => showSafeModePickerSheet(
                      context: context,
                      repository: repository,
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(110, 56),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: Icon(
                      repository.isModeLocked
                          ? Icons.lock_rounded
                          : Icons.tune_rounded,
                      size: 20,
                    ),
                    label: Text('View: $viewLabel'),
                  ),
                  const SizedBox(width: 8),
                ],
                OutlinedButton.icon(
                  onPressed: () => showQrHandshakeAndProfileSheet(
                    context: context,
                    repository: repository,
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(56, 56),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  icon: const Icon(Icons.qr_code_2_rounded, size: 20),
                  label: const Text('QR / Profiles'),
                ),
                const SizedBox(width: 8),
                LanguageSwitchPill(
                  currentLocale: repository.localeCode,
                  onSelected: repository.setLocaleCode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _RoleChip(
                  label: l10n.roleSenior,
                  selected: repository.activeRole == AppRole.senior,
                  onTap: () => repository.setActiveRole(AppRole.senior),
                ),
                const SizedBox(width: 8),
                _RoleChip(
                  label: l10n.roleFamily,
                  selected: repository.activeRole == AppRole.child,
                  onTap: () => repository.setActiveRole(AppRole.child),
                ),
                const SizedBox(width: 8),
                _RoleChip(
                  label: l10n.roleVolunteer,
                  selected: repository.activeRole == AppRole.volunteer,
                  onTap: () => repository.setActiveRole(AppRole.volunteer),
                ),
                const SizedBox(width: 8),
                _RoleChip(
                  label: l10n.roleAdmin,
                  selected: repository.activeRole == AppRole.admin,
                  onTap: () => repository.setActiveRole(AppRole.admin),
                ),
                const SizedBox(width: 8),
                _RoleChip(
                  label: l10n.roleSplitDemo,
                  selected: repository.activeRole == AppRole.splitDemo,
                  onTap: () => repository.setActiveRole(AppRole.splitDemo),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: WeCareColors.deepSageAccessible,
      backgroundColor: WeCareColors.surfaceSubtle,
      side: BorderSide(
        color: selected
            ? WeCareColors.deepSageAccessible
            : WeCareColors.warmBorder,
      ),
      label: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : WeCareColors.charcoalInk,
          ),
        ),
      ),
    );
  }
}
