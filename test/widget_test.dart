import 'package:flutter_test/flutter_test.dart';
import 'package:wecare/data/repositories/ecosystem_repository.dart';
import 'package:wecare/data/services/external_launch_service.dart';
import 'package:wecare/data/services/voice_intent_service.dart';
import 'package:wecare/data/services/voice_speech_service.dart';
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
  testWidgets('Simple vs Intermediate mode switch requires confirmation',
      (WidgetTester tester) async {
    final repo = EcosystemRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    // Starts in Simple Mode
    expect(find.text('View: Simple'), findsOneWidget);
    expect(find.text('NEED HELP NOW'), findsOneWidget);

    // Open mode picker and tap Keep Current View -> stays Simple
    await tester.tap(find.text('View: Simple'));
    await tester.pumpAndSettle();
    expect(find.text('Choose Your Screen View'), findsOneWidget);
    await tester.tap(find.text('Keep Current View'));
    await tester.pumpAndSettle();
    expect(find.text('View: Simple'), findsOneWidget);

    // Open mode picker and confirm Intermediate Mode
    await tester.tap(find.text('View: Simple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Intermediate Mode (Guided Cards)'));
    await tester.pumpAndSettle();
    expect(find.text('View: Intermediate'), findsOneWidget);
    expect(find.text('My Medicines & Health'), findsOneWidget);
  });

  testWidgets('SOS 3-second countdown can be safely cancelled or dispatched',
      (WidgetTester tester) async {
    final repo = EcosystemRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    // Tap SOS banner
    await tester.tap(find.text('NEED HELP NOW'));
    await tester.pump();
    expect(find.text('Sending Emergency Alert'), findsOneWidget);

    // Cancel safely
    await tester.tap(find.text('I Am Safe — Cancel Alert'));
    await tester.pumpAndSettle();
    expect(find.text('NEED HELP NOW'), findsOneWidget);

    // Trigger SOS and let 3s countdown complete
    await tester.tap(find.text('NEED HELP NOW'));
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Help Is On The Way'), findsOneWidget);
    expect(
      find.text('Just-In-Time Shared Medical Card (SOS Only)'),
      findsOneWidget,
    );

    // Resolve alert
    await tester.ensureVisible(find.text('Mark Safe & Close Alert'));
    await tester.tap(find.text('Mark Safe & Close Alert'));
    await tester.pumpAndSettle();
    expect(find.text('NEED HELP NOW'), findsOneWidget);
  });

  testWidgets('Plumber + Child Pays Remotely + UPI Trap Rejection flow',
      (WidgetTester tester) async {
    final repo = EcosystemRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    // Switch to Family (Child) role and pay pending plumber ₹150 bill
    await tester.tap(find.text('Family'));
    await tester.pumpAndSettle();
    expect(find.text('Remote Family Care — Meera (Bengaluru)'), findsOneWidget);

    await tester.ensureVisible(find.text('Pay ₹150 Safely via UPI'));
    await tester.tap(find.text('Pay ₹150 Safely via UPI'));
    await tester.pumpAndSettle();
    expect(find.text('All verified RWA bills are settled! ✓'), findsOneWidget);

    // Switch back to Senior Intermediate Mode and test Safe Digital Helper UPI Trap
    await tester.tap(find.text('Senior'));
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

  testWidgets('Silver Wisdom Two-Way Exchange & Resting Today toggle',
      (WidgetTester tester) async {
    final repo = EcosystemRepository();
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
    expect(
      find.text('Practice ₹0 Digital Payments & UPI Safety'),
      findsOneWidget,
    );
    expect(find.text('Gratitude Wall'), findsOneWidget);

    await tester.tap(find.text('Resting Today'));
    await tester.pumpAndSettle();
    expect(find.text('Paused (Resting Today)'), findsWidgets);
  });

  testWidgets('Senior Simple Mode meets automated accessibility guidelines',
      (WidgetTester tester) async {
    final handle = tester.ensureSemantics();
    final repo = EcosystemRepository();
    addTearDown(repo.dispose);

    await tester.pumpWidget(_buildTestApp(repo));
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
