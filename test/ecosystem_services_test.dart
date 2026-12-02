import 'package:flutter_test/flutter_test.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/local_medicine_notification_service.dart';
import 'package:wecare/data/services/scam_detector_service.dart';
import 'package:wecare/data/services/voice_intent_service.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';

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
  });
}
