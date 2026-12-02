import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/data/services/jozz_assistant_controller.dart';
import 'package:wecare/data/services/local_medicine_notification_service.dart';
import 'package:wecare/data/services/scam_detector_service.dart';
import 'package:wecare/data/services/voice_intent_service.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';

class _FakeExternalLaunchService extends ExternalLaunchService {
  _FakeExternalLaunchService({
    this.deviceContacts = const <DeviceContactMatch>[],
  }) : super(enableLaunch: false);

  final List<DeviceContactMatch> deviceContacts;
  final List<String> calledNumbers = <String>[];
  final List<String> whatsAppNumbers = <String>[];

  @override
  Future<bool> callPhone(String phoneNumber) async {
    calledNumbers.add(phoneNumber);
    return true;
  }

  @override
  Future<List<DeviceContactMatch>> searchContacts(String query) async {
    final lower = query.toLowerCase();
    return deviceContacts
        .where((c) => c.name.toLowerCase().contains(lower))
        .toList(growable: false);
  }

  @override
  Future<bool> openWhatsApp({
    required String phoneNumber,
    required String message,
  }) async {
    whatsAppNumbers.add(phoneNumber);
    return true;
  }
}

void main() {
  group('ScamDetectorService', () {
    const detector = ScamDetectorService();

    test('flags Bank KYC Blocked SMS with bit.ly and OTP as danger', () {
      final result = detector.analyze(
        'Dear Customer, your Bank KYC is blocked! Click bit.ly/kyc-99 and share OTP.',
      );
      expect(result.verdict, ScamVerdict.danger);
      expect(result.headline, contains('DANGER'));
      expect(result.matchedPhrases, contains('kyc is blocked'));
      expect(result.matchedPhrases, contains('bit.ly'));
    });

    test('flags Digital Arrest live video call extortion as danger', () {
      final result = detector.analyze(
        'Someone on video call says CBI police case and digital arrest.',
      );
      expect(result.verdict, ScamVerdict.danger);
      expect(result.advice, contains('Digital Arrest'));
    });

    test('flags UPI cashback PIN trap as danger', () {
      final result = detector.analyze(
        'Enter UPI PIN to receive cashback of ₹2,000 now.',
      );
      expect(result.verdict, ScamVerdict.danger);
      expect(result.advice, contains('NEVER enter your UPI PIN'));
    });

    test('never claims 100% safe for clean messages', () {
      final result = detector.analyze('Good morning Appa, reaching home at 7.');
      expect(result.verdict, ScamVerdict.noRedFlags);
      expect(result.headline.toLowerCase(), isNot(contains('100% safe')));
      expect(result.headline, contains('NEVER share OTP or UPI PIN'));
    });
  });

  group('VoiceIntentService offline action routing', () {
    final service = VoiceIntentService(apiKey: '');

    test('routes leaking tap to 1-step confirmed plumber request', () {
      final plan = service.resolveOffline(
        'My kitchen tap is leaking, send a plumber',
      );
      expect(plan.actionType, VoiceActionType.requestPlumberConfirm);
      expect(plan.requiresConfirmation, isTrue);
    });

    test('routes morning medicine taken to direct action', () {
      final plan = service.resolveOffline('I took my morning medicine');
      expect(plan.actionType, VoiceActionType.markMorningMedicineTaken);
      expect(plan.requiresConfirmation, isFalse);
    });

    test('routes language switch to Malayalam', () {
      final plan = service.resolveOffline('Switch to Malayalam');
      expect(plan.actionType, VoiceActionType.switchLanguage);
      expect(plan.targetLocaleCode, 'ml');
    });

    test('routes fall emergency to immediate SOS trigger', () {
      final plan = service.resolveOffline('Help, I fell!');
      expect(plan.actionType, VoiceActionType.triggerSos);
      expect(plan.requiresConfirmation, isFalse);
    });

    test('handles verbal Yes/No confirmation when pending action exists',
        () async {
      final yesPlan = await service.resolveIntent(
        'Yes, go ahead',
        context: const VoiceElderContext(
          hasPendingConfirmation: true,
          pendingConfirmationSummary: 'Yes, Send Plumber',
        ),
      );
      expect(yesPlan.actionType, VoiceActionType.confirmPending);

      final noPlan = await service.resolveIntent(
        'No, cancel it',
        context: const VoiceElderContext(
          hasPendingConfirmation: true,
          pendingConfirmationSummary: 'Yes, Send Plumber',
        ),
      );
      expect(noPlan.actionType, VoiceActionType.cancelPending);
    });

    test('uses live medicine context and warm call/loneliness routing',
        () async {
      final medPlan = await service.resolveIntent(
        'Did I take my medicine?',
        context: const VoiceElderContext(
          dueMedicinesCount: 2,
          nextMedicineName: 'Morning BP Tablet',
        ),
      );
      expect(medPlan.actionType, VoiceActionType.openMedicalCard);
      expect(medPlan.spokenReply, contains('2 medicine'));

      final callPlan = await service.resolveIntent('Call my daughter Meera');
      expect(callPlan.actionType, VoiceActionType.callDaughter);

      final lonelyPlan = await service.resolveIntent('I feel lonely today');
      expect(lonelyPlan.actionType, VoiceActionType.openSilverWisdom);
    });
  });

  group('EcosystemRepository state & locks', () {
    late EcosystemRepository repo;

    setUp(() {
      repo = EcosystemRepository();
    });

    tearDown(() {
      repo.dispose();
    });

    test('respects Child Lock Screen Mode unless bypassed by Child/Admin',
        () async {
      expect(repo.seniorViewMode, SeniorViewMode.simple);
      await repo.setModeLocked(true);

      await repo.setSeniorViewMode(SeniorViewMode.intermediate);
      expect(repo.seniorViewMode, SeniorViewMode.simple);

      await repo.setSeniorViewMode(
        SeniorViewMode.intermediate,
        bypassLock: true,
      );
      expect(repo.seniorViewMode, SeniorViewMode.intermediate);
    });

    test('supports Plumber booking and Child Pays Remotely flow', () {
      final initialUnpaid = repo.unpaidChildBills.length;
      final plumber = repo.partners.firstWhere((p) => p.id == 'partner_plumber');

      repo.requestService(
        title: 'Bathroom Tap Repair',
        partner: plumber,
        paymentOption: PaymentOption.childPaysRemotely,
        escortRequested: true,
      );
      expect(repo.unpaidChildBills.length, initialUnpaid + 1);

      final newestId = repo.unpaidChildBills.first.id;
      repo.payServiceRemotely(newestId);
      expect(repo.unpaidChildBills.length, initialUnpaid);
    });

    test('supports SOS safe cancel and active dispatch', () {
      repo.triggerSosCountdown();
      expect(repo.sosPhase, SosPhase.countdown);

      repo.cancelSos();
      expect(repo.sosPhase, SosPhase.idle);

      repo.dispatchSosNow();
      expect(repo.sosPhase, SosPhase.active);

      repo.resolveSos();
      expect(repo.sosPhase, SosPhase.idle);
    });
  });

  group('VoiceSpeechService text normalization', () {
    test('normalizes currency, symbols, and acronyms for natural speech', () {
      final cleaned = VoiceSpeechService.cleanTextForSpeech(
        'Plumber ₹150 ✓ • Check SMS & UPI & BP now',
      );
      expect(cleaned, contains('150 rupees'));
      expect(cleaned, contains('done'));
      expect(cleaned, contains('S M S'));
      expect(cleaned, contains('U P I'));
      expect(cleaned, contains('blood pressure'));
      expect(cleaned, isNot(contains('₹')));
      expect(cleaned, isNot(contains('✓')));
    });
  });

  group('Offline medicine alarms & onboarding state', () {
    test('nextOccurrence schedules same day when upcoming, next day when past', () {
      final morning = DateTime(2026, 12, 2, 7, 30);
      final sameDay = LocalMedicineNotificationService.nextOccurrence(
        morning,
        hour24: 8,
        minute: 0,
      );
      expect(sameDay, DateTime(2026, 12, 2, 8, 0));

      final afternoon = DateTime(2026, 12, 2, 10, 0);
      final nextDay = LocalMedicineNotificationService.nextOccurrence(
        afternoon,
        hour24: 8,
        minute: 0,
      );
      expect(nextDay, DateTime(2026, 12, 3, 8, 0));
    });

    test('remote medicine editor updates count and offline queue records taken', () async {
      final repo = EcosystemRepository();
      addTearDown(repo.dispose);
      final before = repo.medicines.length;

      await repo.addOrUpdateMedicine(
        name: 'Evening Calcium',
        dosage: '1 Tablet',
        slotLabel: '6:00 PM',
        hour24: 18,
        minute: 0,
      );
      expect(repo.medicines.length, before + 1);

      final addedId = repo.medicines.last.id;
      repo.markMedicineTakenFromNotification(addedId);
      expect(repo.medicines.last.taken, isTrue);
      expect(repo.pendingOfflineMedicineIds, contains(addedId));
    });

    test('volunteer KYC starts pending until RWA Admin approves badge', () async {
      final repo = EcosystemRepository();
      addTearDown(repo.dispose);

      await repo.registerVolunteerWithKyc(
        name: 'Riya Menon',
        addressLabel: 'Flat 12B',
        verificationSummary: 'College ID Verified',
      );
      expect(repo.isVolunteerPendingApproval, isTrue);

      final candId = repo.activeVolunteerCandidate!.id;
      repo.approveKycCandidate(candId);
      expect(repo.isVolunteerPendingApproval, isFalse);
    });

    test('pre-seeds Senior, Family, and Combined Desktop Admin accounts and creates new accounts',
        () async {
      final repo = EcosystemRepository();
      addTearDown(repo.dispose);

      expect(repo.accountsForRole(AppRole.senior), hasLength(1));
      expect(repo.accountsForRole(AppRole.child), hasLength(1));
      expect(repo.accountsForRole(AppRole.admin), hasLength(1));
      expect(repo.accountsForRole(AppRole.admin).first.isDesktopApp, isTrue);

      final createdFamily = await repo.createAccount(
        fullName: 'Karthik Nair',
        role: AppRole.child,
        contact: 'karthik@example.com',
        wardLabel: 'Chennai',
      );
      expect(createdFamily.isDesktopApp, isFalse);
      expect(repo.activeRole, AppRole.child);
      expect(repo.activeAccount.fullName, 'Karthik Nair');
    });
  });

  group('Jozz wake-word, contacts calling, and full-app hands-free flow', () {
    test('parses Jozz and Hey Jozz wake phrases and strips trailing command', () {
      final onlyWake = VoiceIntentService.parseWakePhrase('Hey Jozz');
      expect(onlyWake.detected, isTrue);
      expect(onlyWake.commandText, isEmpty);

      final bareWake = VoiceIntentService.parseWakePhrase('jozz');
      expect(bareWake.detected, isTrue);
      expect(bareWake.commandText, isEmpty);

      final withCommand =
          VoiceIntentService.parseWakePhrase('Hey Jozz, call my daughter');
      expect(withCommand.detected, isTrue);
      expect(withCommand.commandText, 'call my daughter');

      final sttVariant =
          VoiceIntentService.parseWakePhrase('hey joss what is my medicine schedule');
      expect(sttVariant.detected, isTrue);
      expect(sttVariant.commandText, 'what is my medicine schedule');

      final unrelated =
          VoiceIntentService.parseWakePhrase('The weather looks nice today');
      expect(unrelated.detected, isFalse);
    });

    test('Jozz wakes on Hey Jozz, greets user by name, runs multi-turn actions, and sleeps on Bye Jozz',
        () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final repo = EcosystemRepository(startAuthenticated: true);
      addTearDown(repo.dispose);
      final fakeLauncher = _FakeExternalLaunchService(
        deviceContacts: const [
          DeviceContactMatch(name: 'Harish Kumar', phone: '+91 99001 12233'),
        ],
      );
      final jozz = JozzAssistantController(
        repository: repo,
        intentService: VoiceIntentService(apiKey: ''),
        speechService: VoiceSpeechService(enablePlatformPlugins: false),
        launchService: fakeLauncher,
      );
      addTearDown(jozz.dispose);

      // Background speech without wake word is ignored in standby.
      await jozz.handleSpokenInput('Pass me the newspaper please');
      expect(jozz.isAwake, isFalse);

      // Wake word greets with "Hi {username}!"
      await jozz.handleSpokenInput('Hey Jozz');
      expect(jozz.isAwake, isTrue);
      expect(jozz.messages.last.text, contains('Hi Narayanan'));

      // Active conversation without repeating wake word: medicine schedule
      await jozz.handleSpokenInput('What is my medicine schedule?');
      expect(repo.seniorSubRoute, SeniorSubRoute.medicines);
      expect(jozz.messages.last.text, contains('Morning BP Tablet'));

      // Mark specific medicine taken
      await jozz.handleSpokenInput('I took my Vitamin D');
      expect(
        repo.medicines.firstWhere((m) => m.id == 'med_vitd').taken,
        isTrue,
      );

      // Call device contact by name
      await jozz.handleSpokenInput('Call Harish');
      expect(fakeLauncher.calledNumbers, contains('+91 99001 12233'));
      expect(jozz.messages.last.text, contains('Harish Kumar'));

      // Live scam shield analysis
      await jozz.handleSpokenInput(
        'Someone called saying CBI digital arrest and asked for Aadhaar',
      );
      expect(repo.seniorSubRoute, SeniorSubRoute.safeDigitalHelper);
      expect(repo.lastScamAnalysis?.verdict, ScamVerdict.danger);

      // Sleep back to standby
      await jozz.handleSpokenInput('Bye Jozz');
      expect(jozz.isAwake, isFalse);
    });

    test('responds in selected local language, highlights specific buttons, and stays awake continuously when sheet is open',
        () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final repo = EcosystemRepository(startAuthenticated: true);
      addTearDown(repo.dispose);
      final fakeLauncher = _FakeExternalLaunchService();
      final jozz = JozzAssistantController(
        repository: repo,
        intentService: VoiceIntentService(apiKey: ''),
        speechService: VoiceSpeechService(enablePlatformPlugins: false),
        launchService: fakeLauncher,
      );
      addTearDown(jozz.dispose);

      // Switch selected language to Malayalam ('ml')
      await repo.setLocaleCode('ml');
      jozz.setSheetOpen(true);
      await jozz.wakeWithGreeting();
      expect(jozz.isAwake, isTrue);
      expect(jozz.messages.last.text, contains('ജോസ്'));

      // Ask to find a specific button in Malayalam
      await jozz.handleSpokenInput('SOS ബട്ടൺ എവിടെയാണ്?');
      expect(repo.highlightedControlId, 'sos_button');
      expect(jozz.messages.last.text, contains('NEED HELP NOW'));

      // Ask to call a neighbour in Malayalam
      await jozz.handleSpokenInput('രാജേഷിനെ വിളിക്കൂ');
      expect(fakeLauncher.calledNumbers, contains('+91 98450 78219'));
      expect(jozz.messages.last.text, contains('വിളിക്കുന്നു'));

      // Verify Switch to Hindi responds in Hindi
      await repo.setLocaleCode('hi');
      await jozz.handleSpokenInput('मीरा को कॉल करो');
      expect(fakeLauncher.calledNumbers, contains('+91 98450 11223'));
      expect(jozz.messages.last.text, contains('मीरा'));
    });

    test('works directly without wake word when requireWakeWord is false and supports Gemini/HF JSON',
        () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final repo = EcosystemRepository(startAuthenticated: true);
      addTearDown(repo.dispose);
      final fakeLauncher = _FakeExternalLaunchService();

      final mockClient = MockClient((request) async {
        expect(request.url.host, contains('generativelanguage.googleapis.com'));
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'action': 'markMorningMedicineTaken',
                        'locale': null,
                        'mode': null,
                        'targetName': null,
                        'payloadText': null,
                        'targetBool': null,
                        'reply':
                            'Well done Narayanan! I marked your morning tablet taken right away.',
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final controller = JozzAssistantController(
        repository: repo,
        intentService: VoiceIntentService(
          httpClient: mockClient,
          apiKey: 'test-gemini-key',
          provider: VoiceAiProvider.gemini,
        ),
        speechService: VoiceSpeechService(enablePlatformPlugins: false),
        launchService: fakeLauncher,
        requireWakeWord: false,
      );
      addTearDown(controller.dispose);

      await controller.handleSpokenInput('I took my morning tablet');
      expect(repo.medicines.first.taken, isTrue);
      expect(controller.messages.last.usedGemini, isTrue);
      expect(controller.messages.last.text, contains('Well done Narayanan'));
    });

    test('parses Hugging Face OpenAI-compatible JSON responses cleanly',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.url.host, 'router.huggingface.co');
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'content':
                      '```json\n{"action":"openServices","locale":null,"mode":null,"targetName":null,"payloadText":null,"targetBool":null,"reply":"Opening your verified local services now."}\n```',
                },
              },
            ],
          }),
          200,
        );
      });

      final hfService = VoiceIntentService(
        httpClient: mockClient,
        apiKey: 'hf_test_token',
        provider: VoiceAiProvider.huggingFace,
      );
      final plan = await hfService.resolveIntent('I need groceries');
      expect(plan.usedGemini, isTrue);
      expect(plan.actionType, VoiceActionType.openServices);
      expect(plan.spokenReply, contains('verified local services'));
    });

    test('understands Malayalam, Tamil, Hindi & general conversation automatically without wake word',
        () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final repo = EcosystemRepository(startAuthenticated: true);
      addTearDown(repo.dispose);
      final fakeLauncher = _FakeExternalLaunchService();
      final controller = JozzAssistantController(
        repository: repo,
        intentService: VoiceIntentService(apiKey: ''),
        speechService: VoiceSpeechService(enablePlatformPlugins: false),
        launchService: fakeLauncher,
        requireWakeWord: false,
      );
      addTearDown(controller.dispose);

      // Spoken Malayalam automatically detected -> marks morning medicine & replies in Malayalam
      await controller.handleSpokenInput('ഞാൻ രാവിലത്തെ മരുന്ന് കഴിച്ചു');
      expect(repo.medicines.first.taken, isTrue);
      expect(controller.messages.last.text, contains('രേഖപ്പെടുത്തി'));

      // Spoken Tamil open-ended weather/daily question -> replies in Tamil
      await controller.handleSpokenInput('இன்று மழை பெய்யுமா?');
      expect(controller.messages.last.text, contains('அமைதியான'));

      // Spoken Hindi health complaint -> replies empathetically in Hindi
      await controller.handleSpokenInput('मुझे बहुत सिरदर्द हो रहा है');
      expect(controller.messages.last.text, contains('आराम'));

      // Spoken Malayalam open-ended conversation about food -> replies in Malayalam
      await controller.handleSpokenInput('എനിക്ക് ചായ കുടിക്കണം');
      expect(controller.messages.last.text, contains('വെള്ളം'));
    });

    test('parses 12h/24h/Material-formatted alarm times and saves medicine alarms',
        () async {
      final parsedNarrow = EcosystemRepository.parseSlotTime('2:05\u202FPM');
      expect(parsedNarrow.hour24, 14);
      expect(parsedNarrow.minute, 5);

      final parsed24 = EcosystemRepository.parseSlotTime('21:30');
      expect(parsed24.hour24, 21);
      expect(parsed24.minute, 30);

      final repo = EcosystemRepository();
      addTearDown(repo.dispose);
      final msg = await repo.addOrUpdateMedicine(
        name: 'Zincovit',
        dosage: '1 Tablet',
        slotLabel: '2:05 PM',
        hour24: 14,
        minute: 5,
        frequency: 'Twice daily',
      );
      expect(msg, contains('2:05 PM'));
      expect(
        repo.medicines.any(
          (m) => m.name == 'Zincovit' && m.hour24 == 14 && m.minute == 5,
        ),
        isTrue,
      );
    });
  });
}
