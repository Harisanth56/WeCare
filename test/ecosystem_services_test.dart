import 'package:flutter_test/flutter_test.dart';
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
  });
}
