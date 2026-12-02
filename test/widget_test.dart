import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/alarm_ringer_service.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/data/services/local_medicine_notification_service.dart';
import 'package:wecare/data/services/voice_intent_service.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';
import 'package:wecare/main.dart';

WeCareApp _buildTestApp(EcosystemRepository repo) {
  return WeCareApp(
    repository: repo,
    intentService: VoiceIntentService(apiKey: ''),
    speechService: VoiceSpeechService(enablePlatformPlugins: false),
    launchService: const ExternalLaunchService(enableLaunch: false),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Welcome -> Senior QR Sign In -> Simple Home flow',
      (WidgetTester tester) async {
    final repo = EcosystemRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    expect(find.text('Independent at home.\nNever alone.'), findsOneWidget);
    await tester.ensureVisible(find.text('I Am a Senior Citizen'));
    await tester.tap(find.text('I Am a Senior Citizen'));
    await tester.pumpAndSettle();

    expect(find.text('Senior Sign In (Zero Passwords)'), findsOneWidget);
    await tester.ensureVisible(find.text('Scan Family QR Code (Instant)'));
    await tester.tap(find.text('Scan Family QR Code (Instant)'));
    await tester.pumpAndSettle();

    expect(find.text('View: Simple'), findsOneWidget);
    expect(find.text('NEED HELP NOW'), findsOneWidget);
  });

  testWidgets('Simple vs Intermediate mode switch requires confirmation',
      (WidgetTester tester) async {
    final repo = EcosystemRepository(startAuthenticated: true);
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    expect(find.text('View: Simple'), findsOneWidget);

    await tester.tap(find.text('View: Simple'));
    await tester.pumpAndSettle();
    expect(find.text('Choose Your Screen View'), findsOneWidget);
    await tester.tap(find.text('Keep Current View'));
    await tester.pumpAndSettle();
    expect(find.text('View: Simple'), findsOneWidget);

    await tester.tap(find.text('View: Simple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Intermediate Mode (Guided Cards)'));
    await tester.pumpAndSettle();
    expect(find.text('View: Intermediate'), findsOneWidget);
    expect(find.text('My Medicines & Health'), findsOneWidget);
  });

  testWidgets('SOS 3-second countdown can be safely cancelled or dispatched',
      (WidgetTester tester) async {
    final repo = EcosystemRepository(startAuthenticated: true);
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('NEED HELP NOW'));
    await tester.pump();
    expect(find.text('Sending Emergency Alert'), findsOneWidget);

    await tester.ensureVisible(find.text('I Am Safe — Cancel Alert'));
    await tester.tap(find.text('I Am Safe — Cancel Alert'));
    await tester.pumpAndSettle();
    expect(find.text('NEED HELP NOW'), findsOneWidget);

    await tester.tap(find.text('NEED HELP NOW'));
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Help Is On The Way'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

    await tester.ensureVisible(find.text('Back to Home'));
    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.text('NEED HELP NOW'), findsOneWidget);

    await tester.tap(find.text('NEED HELP NOW'));
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Help Is On The Way'), findsOneWidget);

    await tester.ensureVisible(find.text('Mark Safe & Close Alert'));
    await tester.tap(find.text('Mark Safe & Close Alert'));
    await tester.pumpAndSettle();
    expect(find.text('NEED HELP NOW'), findsOneWidget);
  });

  testWidgets('Plumber + Child Pays Remotely + UPI Trap Rejection flow',
      (WidgetTester tester) async {
    final repo = EcosystemRepository(startAuthenticated: true);
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    // Use profile switcher to open Family dashboard
    await tester.ensureVisible(find.byIcon(Icons.account_circle_rounded));
    await tester.tap(find.byIcon(Icons.account_circle_rounded));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Child: Meera (Bengaluru)'));
    await tester.tap(find.text('Child: Meera (Bengaluru)'));
    await tester.pumpAndSettle();

    expect(find.text('Remote Family Care — Meera (Bengaluru)'), findsOneWidget);

    await tester.ensureVisible(find.text('Pay ₹150 Safely via UPI'));
    await tester.tap(find.text('Pay ₹150 Safely via UPI'));
    await tester.pumpAndSettle();
    expect(find.text('All verified RWA bills are settled! ✓'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.account_circle_rounded));
    await tester.tap(find.byIcon(Icons.account_circle_rounded));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Senior: Narayanan (72)'));
    await tester.tap(find.text('Senior: Narayanan (72)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View: Simple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Intermediate Mode (Guided Cards)'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Safe Digital Helper'));
    await tester.tap(find.text('Safe Digital Helper'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Risk-Free UPI Practice'));
    await tester.tap(find.text('Risk-Free UPI Practice'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Reject & Close (Safe Choice)'));
    await tester.tap(find.text('Reject & Close (Safe Choice)'));
    await tester.pumpAndSettle();
    expect(find.text('Trap Rejected ✓'), findsOneWidget);
  });

  testWidgets('Silver Wisdom Two-Way Exchange, Resting Today & Event RSVP',
      (WidgetTester tester) async {
    final repo = EcosystemRepository(startAuthenticated: true);
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View: Simple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Intermediate Mode (Guided Cards)'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.text('Talk & Connect — Silver Wisdom Exchange'),
    );
    await tester.tap(find.text('Talk & Connect — Silver Wisdom Exchange'));
    await tester.pumpAndSettle();

    expect(find.text('Math & Study Tutoring'), findsOneWidget);
    expect(find.text('Gratitude Wall'), findsOneWidget);

    await tester.ensureVisible(find.text("I'm Interested").first);
    await tester.tap(find.text("I'm Interested").first);
    await tester.pumpAndSettle();
    expect(find.text('Joined ✓'), findsOneWidget);

    await tester.ensureVisible(find.text('Resting Today'));
    await tester.tap(find.text('Resting Today'));
    await tester.pumpAndSettle();
    expect(find.text('Paused (Resting Today)'), findsWidgets);
  });

  testWidgets('Senior Simple Mode meets automated accessibility guidelines',
      (WidgetTester tester) async {
    final handle = tester.ensureSemantics();
    final repo = EcosystemRepository(startAuthenticated: true);
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('Welcome Screen meets automated accessibility guidelines',
      (WidgetTester tester) async {
    final handle = tester.ensureSemantics();
    final repo = EcosystemRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('Combined Desktop Admin portal meets accessibility guidelines',
      (WidgetTester tester) async {
    final handle = tester.ensureSemantics();
    final repo = EcosystemRepository(startAuthenticated: true);
    repo.setActiveRole(AppRole.admin);
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets(
      'Combined Desktop Admin (Volunteer + RWA KYC) + Family & Senior Mobile Medicine sync',
      (WidgetTester tester) async {
    final repo = EcosystemRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Admin Account (Volunteer & RWA)'));
    await tester.tap(find.text('Admin Account (Volunteer & RWA)'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.text('Volunteer Field Badge (Pending Ward 12 KYC)'),
    );
    await tester.tap(find.text('Volunteer Field Badge (Pending Ward 12 KYC)'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.text('Create Admin Account & Open Desktop'),
    );
    await tester.tap(find.text('Create Admin Account & Open Desktop'));
    await tester.pumpAndSettle();

    expect(
      find.text('Indiranagar Ward 12 Community & RWA Admin Portal'),
      findsOneWidget,
    );
    expect(find.text('Pending Ward 12 RWA Approval'), findsOneWidget);

    await tester.ensureVisible(find.text('Approve RWA Badge').first);
    await tester.tap(find.text('Approve RWA Badge').first);
    await tester.pumpAndSettle();
    expect(find.text('Pending Ward 12 RWA Approval'), findsNothing);

    await tester.ensureVisible(find.text('Volunteer & Escorts'));
    await tester.tap(find.text('Volunteer & Escorts'));
    await tester.pumpAndSettle();
    expect(find.text('Safety Escorts & Local Errands'), findsOneWidget);

    await tester.ensureVisible(find.text('Family (Mobile)'));
    await tester.tap(find.text('Family (Mobile)'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('+ Add / Update Medicine Remotely'));
    await tester.tap(find.text('+ Add / Update Medicine Remotely'));
    await tester.pumpAndSettle();

    expect(find.text('Add / Update Parent Medicine'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).first,
      'Calcium 500mg',
    );
    await tester.ensureVisible(find.text('Save & Sync Alarm'));
    await tester.tap(find.text('Save & Sync Alarm'));
    await tester.pumpAndSettle();

    expect(find.textContaining('0 / 4 Taken'), findsOneWidget);

    await tester.ensureVisible(find.text('Senior (Mobile)'));
    await tester.tap(find.text('Senior (Mobile)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View: Simple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Intermediate Mode (Guided Cards)'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('My Medicines & Health'));
    await tester.tap(find.text('My Medicines & Health'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Calcium 500mg'), findsOneWidget);
  });

  testWidgets('Inline Hands-Free Voice acts directly without opening a modal page',
      (WidgetTester tester) async {
    final repo = EcosystemRepository(startAuthenticated: true);
    addTearDown(repo.dispose);
    final initialRequests = repo.serviceRequests.length;

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    // Tap quick phrase right on Senior Simple home -> inline dock shows confirmation, no modal page
    await tester.ensureVisible(find.text('"My tap is leaking"'));
    await tester.tap(find.text('"My tap is leaking"'));
    await tester.pumpAndSettle();

    expect(find.text('Yes, Send Plumber'), findsOneWidget);
    expect(find.text('Jozz — Hands-Free AI Friend'), findsNothing);

    await tester.ensureVisible(find.text('Yes, Send Plumber'));
    await tester.tap(find.text('Yes, Send Plumber'));
    await tester.pumpAndSettle();

    expect(repo.serviceRequests.length, initialRequests + 1);
  });

  testWidgets(
      'Senior SOS immediately pops urgent alert dialogs in Family and Admin sections',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = EcosystemRepository(startAuthenticated: true);
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    // Senior triggers SOS
    await tester.ensureVisible(find.text('NEED HELP NOW'));
    await tester.tap(find.text('NEED HELP NOW'));
    await tester.pump();
    expect(repo.sosPhase, SosPhase.countdown);
    expect(find.text('EMERGENCY SOS'), findsOneWidget);

    // Switch to Family (Mobile) while countdown/SOS is running -> Family popup appears
    await tester.tap(find.text('Family (Mobile)'));
    await tester.pumpAndSettle();
    expect(find.text('URGENT SOS: Narayanan Needs Help!'), findsOneWidget);
    expect(
      find.text('Just-In-Time Medical Card (Unlocked During SOS)'),
      findsOneWidget,
    );

    // Dismiss popup via Acknowledge -> persistent Family SOS banner stays visible
    await tester.ensureVisible(find.text('Acknowledge'));
    await tester.tap(find.text('Acknowledge'));
    await tester.pumpAndSettle();
    expect(find.textContaining('URGENT: Appa triggered SOS!'), findsOneWidget);

    // Advance past 3-second countdown so SOS enters active phase
    await tester.pump(const Duration(seconds: 4));

    // Switch to Admin (Desktop) -> Admin SOS Escalation popup appears
    await tester.ensureVisible(find.text('Admin (Desktop)'));
    await tester.tap(find.text('Admin (Desktop)'));
    await tester.pumpAndSettle();
    expect(find.text('Ward 12 SOS Escalation: Narayanan'), findsOneWidget);
    expect(find.text('Dispatch Volunteer Escort Now'), findsOneWidget);

    await tester.ensureVisible(find.text('Dispatch Volunteer Escort Now'));
    await tester.tap(find.text('Dispatch Volunteer Escort Now'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Escort Assigned'), findsOneWidget);

    await tester.ensureVisible(find.text('Mark Resolved').last);
    await tester.tap(find.text('Mark Resolved').last);
    await tester.pumpAndSettle();
    expect(repo.sosPhase, SosPhase.idle);
    expect(find.text('Ward 12 SOS Escalation: Narayanan'), findsNothing);
  });

  testWidgets(
      'SOS routes push notification & alarm strictly to Family/Admin, not Senior',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final notifications = LocalMedicineNotificationService(
      enablePlatformPlugin: false,
    );
    final alarmRinger = AlarmRingerService(enableNativeAudio: false);
    final repo = EcosystemRepository(
      startAuthenticated: true,
      medicineNotifications: notifications,
      alarmRinger: alarmRinger,
    );
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    // Senior clicks SOS -> Senior phone does NOT fire Family push notification or alarm
    await tester.ensureVisible(find.text('NEED HELP NOW'));
    await tester.tap(find.text('NEED HELP NOW'));
    await tester.pump();
    expect(notifications.sosNotificationSentCount, 0);
    expect(alarmRinger.sosAlarmStartCount, 0);

    // Switch to Family account -> Meera gets SOS push notification + alarm ring
    await tester.tap(find.text('Family (Mobile)'));
    await tester.pumpAndSettle();
    expect(notifications.sosNotificationSentCount, 1);
    expect(alarmRinger.sosAlarmStartCount, 1);
    expect(repo.isSosAlarmRinging, isTrue);

    await tester.ensureVisible(find.text('Silence Family Alarm Ring'));
    await tester.tap(find.text('Silence Family Alarm Ring'));
    await tester.pumpAndSettle();
    expect(repo.isSosAlarmRinging, isFalse);

    repo.resolveSos();
    await tester.pumpAndSettle();
  });

  testWidgets(
      'How are you feeling today mood buttons persist locally and update UI',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    final repo = EcosystemRepository(prefs: prefs, startAuthenticated: true);
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Okay'));
    await tester.tap(find.text('Okay'));
    await tester.pumpAndSettle();

    expect(repo.mood, MoodOption.okay);
    expect(find.textContaining('Saved (OKAY)'), findsOneWidget);
    expect(prefs.getString('wecare_mood'), 'okay');

    await tester.ensureVisible(find.text('Lonely'));
    await tester.tap(find.text('Lonely'));
    await tester.pumpAndSettle();
    expect(repo.mood, MoodOption.lonely);
    expect(prefs.getString('wecare_mood'), 'lonely');
  });

  testWidgets(
      'Family adds, edits time/frequency, removes medicine syncing to Senior & alarm rings',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final notifications = LocalMedicineNotificationService(
      enablePlatformPlugin: false,
    );
    final alarmRinger = AlarmRingerService(enableNativeAudio: false);
    final repo = EcosystemRepository(
      startAuthenticated: true,
      medicineNotifications: notifications,
      alarmRinger: alarmRinger,
    );
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    // Family adds medicine with frequency Twice daily
    await tester.tap(find.text('Family (Mobile)'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('+ Add / Update Medicine Remotely'));
    await tester.tap(find.text('+ Add / Update Medicine Remotely'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Atorvastatin 10mg');
    await tester.ensureVisible(find.text('Twice daily'));
    await tester.tap(find.text('Twice daily'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save & Sync Alarm'));
    await tester.tap(find.text('Save & Sync Alarm'));
    await tester.pumpAndSettle();

    expect(find.text('Atorvastatin 10mg'), findsOneWidget);
    expect(find.textContaining('Twice daily'), findsOneWidget);

    // Edit time & frequency from Family dashboard
    await tester.ensureVisible(find.text('Edit').last);
    await tester.tap(find.text('Edit').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(2), '9:30 PM');
    await tester.ensureVisible(find.text('Three times daily'));
    await tester.tap(find.text('Three times daily'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & Sync Alarm'));
    await tester.pumpAndSettle();

    expect(find.textContaining('9:30 PM • Three times daily'), findsOneWidget);

    // Switch to Senior Intermediate -> MedicinesScreen shows updated medicine
    await tester.ensureVisible(find.text('Senior (Mobile)'));
    await tester.tap(find.text('Senior (Mobile)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View: Simple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Intermediate Mode (Guided Cards)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('My Medicines & Health'));
    await tester.tap(find.text('My Medicines & Health'));
    await tester.pumpAndSettle();

    expect(find.text('Atorvastatin 10mg'), findsOneWidget);
    expect(find.text('9:30 PM • Three times daily'), findsOneWidget);

    // Ring medicine alarm on Senior & mark taken to stop alarm
    await tester.ensureVisible(find.text('Test Medicine Alarm Ring'));
    await tester.tap(find.text('Test Medicine Alarm Ring'));
    await tester.pumpAndSettle();
    expect(alarmRinger.medicineAlarmStartCount, 1);
    expect(find.textContaining('MEDICINE ALARM:'), findsOneWidget);

    await tester.tap(find.text('Take Now & Stop Alarm'));
    await tester.pumpAndSettle();
    expect(alarmRinger.isRinging, isFalse);

    // Family removes Atorvastatin 10mg -> disappears on Senior list too
    await tester.ensureVisible(find.text('Family (Mobile)'));
    await tester.tap(find.text('Family (Mobile)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Remove').last);
    await tester.tap(find.text('Remove').last);
    await tester.pumpAndSettle();

    expect(
      repo.medicines.any((m) => m.name == 'Atorvastatin 10mg'),
      isFalse,
    );
  });
}
