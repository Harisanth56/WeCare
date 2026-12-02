import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wecare/data/services/scam_detector_service.dart';
import 'package:wecare/data/services/voice_intent_service.dart';
import 'package:wecare/domain/models/wecare_models.dart';

/// Single reactive source of truth connecting Senior, Child, Volunteer,
/// Zero-App Linked Neighbours, and Ward 12 RWA + City Impact Portal.
class EcosystemRepository extends ChangeNotifier {
  EcosystemRepository({
    SharedPreferences? prefs,
    ScamDetectorService scamDetector = const ScamDetectorService(),
  })  : _prefs = prefs,
        _scamDetector = scamDetector {
    _hydrateFromPrefs();
  }

  final SharedPreferences? _prefs;
  final ScamDetectorService _scamDetector;

  static const String _keyViewMode = 'wecare_view_mode';
  static const String _keyModeLocked = 'wecare_mode_locked';
  static const String _keyLocaleCode = 'wecare_locale';
  static const String _keyRestingToday = 'wecare_resting_today';
  static const String _keyCheckedInToday = 'wecare_checked_in_today';

  AppRole _activeRole = AppRole.senior;
  SeniorViewMode _seniorViewMode = SeniorViewMode.simple;
  SeniorSubRoute _seniorSubRoute = SeniorSubRoute.home;
  bool _isModeLocked = false;
  bool _extraLargeText = false;
  String _localeCode = 'en';

  bool _checkedInToday = false;
  String _checkInTimeLabel = 'Pending morning check-in';
  bool _missedCheckInAlertActive = false;
  MoodOption _mood = MoodOption.happy;
  bool _restingToday = false;

  SosPhase _sosPhase = SosPhase.idle;
  int _sosSecondsRemaining = 3;
  bool _sirenMuted = false;
  bool _neighbourWhatsAppDispatched = false;
  Timer? _sosTimer;

  String _activeScamRuleBanner =
      'Pattern #408: "Digital Arrest & Fake Electricity Cut" active across 24 wards.';
  ScamAnalysisResult? _lastScamAnalysis;
  final List<String> _scamAlertLog = <String>[
    'Yesterday, 4:20 PM — Blocked fake "Bank KYC Blocked" SMS (bit.ly/kyc-99).',
  ];

  int _upiPracticeCompletedCount = 0;
  int _cityScamsPrevented = 1294;
  int _weeklyWisdomExchanges = 14;

  final MedicalCardInfo _medicalCard = const MedicalCardInfo(
    seniorName: 'Narayanan',
    age: 72,
    bloodGroup: 'O+ Positive',
    conditions: 'Hypertension (BP) & Type 2 Diabetes',
    allergies: 'Penicillin (Severe)',
    address: 'House #14, 2nd Cross, Green Park, Indiranagar Ward 12',
    emergencyContactName: 'Meera (Daughter — Bengaluru)',
    emergencyContactPhone: '+91 98450 11223',
  );

  final List<MedicineItem> _medicines = <MedicineItem>[
    const MedicineItem(
      id: 'med_bp',
      name: 'Morning BP Tablet (Amlodipine)',
      dosage: '5 mg • After Breakfast',
      slotLabel: '8:00 AM',
      taken: false,
    ),
    const MedicineItem(
      id: 'med_vitd',
      name: 'Vitamin D3 Supplement',
      dosage: '1 Capsule • After Lunch',
      slotLabel: '1:00 PM',
      taken: false,
    ),
    const MedicineItem(
      id: 'med_sugar',
      name: 'Evening Sugar Pill (Metformin)',
      dosage: '500 mg • After Dinner',
      slotLabel: '8:30 PM',
      taken: false,
    ),
  ];

  final List<LinkedNeighbour> _linkedNeighbours = <LinkedNeighbour>[
    const LinkedNeighbour(
      id: 'nbr_rajesh',
      name: 'Rajesh (Next Door)',
      phone: '+91 98450 78219',
      distanceLabel: '180m away',
      houseLabel: 'House #12',
      isPrimary: true,
    ),
    const LinkedNeighbour(
      id: 'nbr_anitha',
      name: 'Anitha (Backup)',
      phone: '+91 97312 44102',
      distanceLabel: '220m away',
      houseLabel: 'House #16',
      isPrimary: false,
    ),
  ];

  final List<ServicePartner> _partners = const <ServicePartner>[
    ServicePartner(
      id: 'partner_pharmacy',
      name: 'Sree Krishna Pharmacy',
      category: 'Medicines & Refills',
      fixedRateLabel: 'Free Delivery',
      fixedFeeInr: 0,
      phone: '+91 98451 22340',
      verifiedByRwa: true,
    ),
    ServicePartner(
      id: 'partner_plumber',
      name: 'Fixed-Rate Plumber Rajesh',
      category: 'Home Repair (Plumber / Electrician)',
      fixedRateLabel: '₹150 Fixed Visit',
      fixedFeeInr: 150,
      phone: '+91 98452 33410',
      verifiedByRwa: true,
    ),
    ServicePartner(
      id: 'partner_groceries',
      name: 'Green Park Kirana & Tiffin',
      category: 'Groceries & Home Meals',
      fixedRateLabel: '₹90 / Meal • Free Drop',
      fixedFeeInr: 90,
      phone: '+91 98453 44510',
      verifiedByRwa: true,
    ),
    ServicePartner(
      id: 'partner_auto',
      name: 'Colony Auto Stand (Ramesh)',
      category: 'Senior Travel & Clinic Auto',
      fixedRateLabel: 'Meter + ₹0 Fee',
      fixedFeeInr: 0,
      phone: '+91 98454 55610',
      verifiedByRwa: true,
    ),
  ];

  final List<ServiceRequest> _serviceRequests = <ServiceRequest>[
    const ServiceRequest(
      id: 'req_initial_plumber',
      title: 'Kitchen Tap Leak Repair',
      partnerName: 'Fixed-Rate Plumber Rajesh',
      feeInr: 150,
      paymentOption: PaymentOption.childPaysRemotely,
      escortRequested: true,
      escortAcceptedBy: null,
      paidByChild: false,
      statusLabel: 'Confirmed — Waiting for Child Payment / Visit',
      createdAtLabel: 'Today, 10:15 AM',
    ),
  ];

  final List<SilverWisdomOffer> _wisdomOffers = <SilverWisdomOffer>[
    const SilverWisdomOffer(
      id: 'wis_math',
      title: 'Math & Study Tutoring',
      description: 'Help a colony student with geometry or arithmetic (15 mins).',
      directionLabel: 'Senior → Community',
      isSeniorToCommunity: true,
      isActive: true,
    ),
    const SilverWisdomOffer(
      id: 'wis_cooking',
      title: 'Traditional Cooking & Recipes',
      description: 'Share family rasam & festival recipes via 2-min voice note.',
      directionLabel: 'Senior → Community',
      isSeniorToCommunity: true,
      isActive: true,
    ),
    const SilverWisdomOffer(
      id: 'wis_wood',
      title: 'Basic Woodworking Tips',
      description: 'Guide beginners on safe hand-tool care & small home fixes.',
      directionLabel: 'Senior → Community',
      isSeniorToCommunity: true,
      isActive: false,
    ),
    const SilverWisdomOffer(
      id: 'wis_stories',
      title: 'Bedtime Stories (Audio)',
      description: 'Record calm folklore stories for neighbourhood children.',
      directionLabel: 'Senior → Community',
      isSeniorToCommunity: true,
      isActive: true,
    ),
    const SilverWisdomOffer(
      id: 'wis_garden',
      title: 'Gardening Tips & 5-Min Peer Call',
      description: 'Balcony plant advice & friendly calls for older neighbours.',
      directionLabel: 'Senior → Community',
      isSeniorToCommunity: true,
      isActive: false,
    ),
    const SilverWisdomOffer(
      id: 'wis_upi_help',
      title: 'Practice ₹0 Digital Payments & UPI Safety',
      description:
          'RWA-Verified Youth Volunteer Aarav guides you safely with zero real money.',
      directionLabel: 'Youth Volunteer → Senior',
      isSeniorToCommunity: false,
      isActive: false,
    ),
    const SilverWisdomOffer(
      id: 'wis_tech_help',
      title: 'Phone & Video Call Setup',
      description: 'Clear loud volume setup & WhatsApp video call practice.',
      directionLabel: 'Youth Volunteer → Senior',
      isSeniorToCommunity: false,
      isActive: false,
    ),
  ];

  final List<WisdomExchangeSession> _volunteerSessions = <WisdomExchangeSession>[
    const WisdomExchangeSession(
      id: 'ses_upi',
      title: 'Guide Narayanan (72) on ₹0 UPI Practice & Safe Payments',
      partnerName: 'Narayanan (House #14)',
      scheduleLabel: 'Tomorrow, 4:00 PM • 15 mins',
      isSeniorTeaching: false,
      accepted: false,
    ),
    const WisdomExchangeSession(
      id: 'ses_wood',
      title: 'Learn Basic Woodworking & Traditional Cooking Tips',
      partnerName: 'Narayanan (House #14)',
      scheduleLabel: 'Saturday, 5:00 PM • 15 mins',
      isSeniorTeaching: true,
      accepted: false,
    ),
    const WisdomExchangeSession(
      id: 'ses_math',
      title: 'Class 10 Geometry Mentoring',
      partnerName: 'Retired Teacher Lakshmi (House #22)',
      scheduleLabel: 'Sunday, 11:00 AM • Voice Call',
      isSeniorTeaching: true,
      accepted: true,
    ),
  ];

  final List<GratitudeNote> _gratitudeWall = <GratitudeNote>[
    const GratitudeNote(
      id: 'grat_1',
      fromName: 'Riya (Class 9, Flat #8)',
      message: 'Thank you for the geometry trick, Uncle! Scored 24/25 today.',
      timeLabel: '2 days ago',
    ),
    const GratitudeNote(
      id: 'grat_2',
      fromName: 'Karthik (Flat #5)',
      message: 'Your voice recipe for pepper rasam saved our family dinner!',
      timeLabel: '4 days ago',
    ),
  ];

  final List<VolunteerKycCandidate> _kycCandidates = <VolunteerKycCandidate>[
    const VolunteerKycCandidate(
      id: 'kyc_aarav',
      name: 'Aarav Sharma',
      roleLabel: 'Youth Volunteer • ₹0 UPI & Escort Companion',
      addressLabel: 'Green Park Block C, Flat 402',
      verificationSummary: 'Aadhaar & Police Clearance Verified',
      approved: true,
    ),
    const VolunteerKycCandidate(
      id: 'kyc_vikram',
      name: 'Vikram Hegde',
      roleLabel: 'Colony Electrician • Fixed ₹120/visit Cap',
      addressLabel: '4th Cross Main, Ward 12',
      verificationSummary: 'Aadhaar Verified • Resident for 9 years',
      approved: false,
    ),
    const VolunteerKycCandidate(
      id: 'kyc_kavya',
      name: 'Kavya Nair',
      roleLabel: 'Youth Volunteer • Digital Payments & Banking Escort',
      addressLabel: 'House #21, Green Park',
      verificationSummary: 'College ID & 2 RWA References Verified',
      approved: false,
    ),
  ];

  final List<WardSummary> _wardSummaries = const <WardSummary>[
    WardSummary(
      wardName: 'Indiranagar Ward 12',
      seniorsCount: 312,
      verifiedVolunteers: 48,
      status: 'Live',
    ),
    WardSummary(
      wardName: 'Jayanagar Block 4',
      seniorsCount: 428,
      verifiedVolunteers: 61,
      status: 'Live',
    ),
    WardSummary(
      wardName: 'Malleshwaram East',
      seniorsCount: 190,
      verifiedVolunteers: 19,
      status: 'KYC Review',
    ),
  ];

  // Getters
  AppRole get activeRole => _activeRole;
  SeniorViewMode get seniorViewMode => _seniorViewMode;
  SeniorSubRoute get seniorSubRoute => _seniorSubRoute;
  bool get isModeLocked => _isModeLocked;
  bool get extraLargeText => _extraLargeText;
  String get localeCode => _localeCode;

  bool get checkedInToday => _checkedInToday;
  String get checkInTimeLabel => _checkInTimeLabel;
  bool get missedCheckInAlertActive => _missedCheckInAlertActive;
  MoodOption get mood => _mood;
  bool get restingToday => _restingToday;

  SosPhase get sosPhase => _sosPhase;
  int get sosSecondsRemaining => _sosSecondsRemaining;
  bool get sirenMuted => _sirenMuted;
  bool get neighbourWhatsAppDispatched => _neighbourWhatsAppDispatched;

  String get activeScamRuleBanner => _activeScamRuleBanner;
  ScamAnalysisResult? get lastScamAnalysis => _lastScamAnalysis;
  List<String> get scamAlertLog => List.unmodifiable(_scamAlertLog);

  int get upiPracticeCompletedCount => _upiPracticeCompletedCount;
  int get cityScamsPrevented => _cityScamsPrevented;
  int get weeklyWisdomExchanges => _weeklyWisdomExchanges;

  MedicalCardInfo get medicalCard => _medicalCard;
  List<MedicineItem> get medicines => List.unmodifiable(_medicines);
  int get takenMedicinesCount => _medicines.where((m) => m.taken).length;
  int get dueMedicinesCount => _medicines.where((m) => !m.taken).length;
  MedicineItem get nextDueMedicine => _medicines.firstWhere(
        (m) => !m.taken,
        orElse: () => _medicines.first,
      );

  List<LinkedNeighbour> get linkedNeighbours =>
      List.unmodifiable(_linkedNeighbours);
  LinkedNeighbour get primaryNeighbour => _linkedNeighbours.first;

  List<ServicePartner> get partners => List.unmodifiable(_partners);
  List<ServiceRequest> get serviceRequests =>
      List.unmodifiable(_serviceRequests);
  List<ServiceRequest> get unpaidChildBills => _serviceRequests
      .where(
        (r) =>
            r.paymentOption == PaymentOption.childPaysRemotely && !r.paidByChild,
      )
      .toList();

  List<SilverWisdomOffer> get wisdomOffers => List.unmodifiable(_wisdomOffers);
  List<WisdomExchangeSession> get volunteerSessions =>
      List.unmodifiable(_volunteerSessions);
  List<GratitudeNote> get gratitudeWall => List.unmodifiable(_gratitudeWall);
  List<VolunteerKycCandidate> get kycCandidates =>
      List.unmodifiable(_kycCandidates);
  List<WardSummary> get wardSummaries => List.unmodifiable(_wardSummaries);

  void _hydrateFromPrefs() {
    final prefs = _prefs;
    if (prefs == null) return;
    final modeStr = prefs.getString(_keyViewMode);
    if (modeStr == 'intermediate') {
      _seniorViewMode = SeniorViewMode.intermediate;
    } else if (modeStr == 'simple') {
      _seniorViewMode = SeniorViewMode.simple;
    }
    _isModeLocked = prefs.getBool(_keyModeLocked) ?? false;
    _localeCode = prefs.getString(_keyLocaleCode) ?? 'en';
    _restingToday = prefs.getBool(_keyRestingToday) ?? false;
    _checkedInToday = prefs.getBool(_keyCheckedInToday) ?? false;
    if (_checkedInToday) {
      _checkInTimeLabel = 'Checked in today at 8:15 AM';
    }
  }

  void setActiveRole(AppRole role) {
    if (_activeRole == role) return;
    _activeRole = role;
    if (role == AppRole.senior) {
      _seniorSubRoute = SeniorSubRoute.home;
    }
    notifyListeners();
  }

  void setSeniorSubRoute(SeniorSubRoute route) {
    if (_seniorSubRoute == route) return;
    _seniorSubRoute = route;
    notifyListeners();
  }

  /// Sets senior mode directly (e.g. by Child/Admin or confirmed Senior switch).
  Future<void> setSeniorViewMode(
    SeniorViewMode mode, {
    bool bypassLock = false,
  }) async {
    if (_isModeLocked && !bypassLock) return;
    _seniorViewMode = mode;
    _seniorSubRoute = SeniorSubRoute.home;
    notifyListeners();
    await _prefs?.setString(_keyViewMode, mode.name);
  }

  Future<void> setModeLocked(bool locked) async {
    _isModeLocked = locked;
    notifyListeners();
    await _prefs?.setBool(_keyModeLocked, locked);
  }

  void setExtraLargeText(bool enabled) {
    _extraLargeText = enabled;
    notifyListeners();
  }

  Future<void> setLocaleCode(String code) async {
    if (!const ['en', 'hi', 'ml', 'ta'].contains(code)) return;
    _localeCode = code;
    notifyListeners();
    await _prefs?.setString(_keyLocaleCode, code);
  }

  Future<void> logWellnessGood() async {
    _checkedInToday = true;
    _missedCheckInAlertActive = false;
    _checkInTimeLabel = 'Checked in today — Family notified';
    notifyListeners();
    await _prefs?.setBool(_keyCheckedInToday, true);
  }

  void setMood(MoodOption option) {
    _mood = option;
    notifyListeners();
  }

  void simulateMissedCheckIn() {
    _checkedInToday = false;
    _missedCheckInAlertActive = true;
    _checkInTimeLabel = 'Missed 10:30 AM cutoff — Neighbour & Child alerted';
    notifyListeners();
  }

  void toggleMedicineTaken(String medicineId) {
    final index = _medicines.indexWhere((m) => m.id == medicineId);
    if (index == -1) return;
    final current = _medicines[index];
    _medicines[index] = current.copyWith(taken: !current.taken);
    notifyListeners();
  }

  void markNextMedicineTaken() {
    final next = nextDueMedicine;
    if (!next.taken) {
      toggleMedicineTaken(next.id);
    }
  }

  void requestMedicineRefill(String medicineId) {
    final index = _medicines.indexWhere((m) => m.id == medicineId);
    if (index == -1) return;
    _medicines[index] = _medicines[index].copyWith(refillRequested: true);
    _serviceRequests.insert(
      0,
      ServiceRequest(
        id: 'req_refill_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Medicine Refill: ${_medicines[index].name}',
        partnerName: 'Sree Krishna Pharmacy',
        feeInr: 220,
        paymentOption: PaymentOption.childPaysRemotely,
        escortRequested: false,
        escortAcceptedBy: null,
        paidByChild: false,
        statusLabel: 'Refill sent to Sree Krishna Pharmacy',
        createdAtLabel: 'Just now',
      ),
    );
    notifyListeners();
  }

  // SOS 3-second Safe-Cancel Cascade
  void triggerSosCountdown() {
    _sosTimer?.cancel();
    _sosPhase = SosPhase.countdown;
    _sosSecondsRemaining = 3;
    _sirenMuted = false;
    _neighbourWhatsAppDispatched = false;
    notifyListeners();

    _sosTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sosPhase != SosPhase.countdown) {
        timer.cancel();
        return;
      }
      if (_sosSecondsRemaining <= 1) {
        timer.cancel();
        dispatchSosNow();
      } else {
        _sosSecondsRemaining -= 1;
        notifyListeners();
      }
    });
  }

  void dispatchSosNow() {
    _sosTimer?.cancel();
    _sosPhase = SosPhase.active;
    _sosSecondsRemaining = 0;
    notifyListeners();
  }

  void cancelSos() {
    _sosTimer?.cancel();
    _sosPhase = SosPhase.idle;
    _sosSecondsRemaining = 3;
    notifyListeners();
  }

  void resolveSos() {
    _sosTimer?.cancel();
    _sosPhase = SosPhase.idle;
    _sosSecondsRemaining = 3;
    _missedCheckInAlertActive = false;
    notifyListeners();
  }

  void toggleSirenMuted() {
    _sirenMuted = !_sirenMuted;
    notifyListeners();
  }

  void markNeighbourWhatsAppDispatched() {
    _neighbourWhatsAppDispatched = true;
    notifyListeners();
  }

  // Services & Child Pays Remotely
  void requestService({
    required String title,
    required ServicePartner partner,
    required PaymentOption paymentOption,
    required bool escortRequested,
  }) {
    _serviceRequests.insert(
      0,
      ServiceRequest(
        id: 'req_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        partnerName: partner.name,
        feeInr: partner.fixedFeeInr,
        paymentOption: paymentOption,
        escortRequested: escortRequested,
        escortAcceptedBy: null,
        paidByChild: paymentOption == PaymentOption.cashOnDelivery,
        statusLabel: paymentOption == PaymentOption.childPaysRemotely
            ? 'Sent to Ward 12 RWA • Waiting for Child payment'
            : 'Sent to ${partner.name} (Cash on Delivery)',
        createdAtLabel: 'Just now',
      ),
    );
    notifyListeners();
  }

  void payServiceRemotely(String requestId) {
    final index = _serviceRequests.indexWhere((r) => r.id == requestId);
    if (index == -1) return;
    _serviceRequests[index] = _serviceRequests[index].copyWith(
      paidByChild: true,
      statusLabel: 'Paid Remotely by Meera ✓ • Partner Dispatched',
    );
    notifyListeners();
  }

  void acceptVolunteerEscort(String requestId, String volunteerName) {
    final index = _serviceRequests.indexWhere((r) => r.id == requestId);
    if (index == -1) return;
    _serviceRequests[index] = _serviceRequests[index].copyWith(
      escortAcceptedBy: volunteerName,
      statusLabel: 'Escort Confirmed: $volunteerName will be present',
    );
    notifyListeners();
  }

  void addLinkedNeighbour({
    required String name,
    required String phone,
    required String houseLabel,
  }) {
    _linkedNeighbours.add(
      LinkedNeighbour(
        id: 'nbr_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        phone: phone,
        distanceLabel: 'Nearby',
        houseLabel: houseLabel,
        isPrimary: false,
      ),
    );
    notifyListeners();
  }

  // Silver Wisdom Two-Way Dignity Exchange
  Future<void> toggleRestingToday() async {
    _restingToday = !_restingToday;
    notifyListeners();
    await _prefs?.setBool(_keyRestingToday, _restingToday);
  }

  void toggleWisdomOffer(String offerId) {
    final index = _wisdomOffers.indexWhere((w) => w.id == offerId);
    if (index == -1) return;
    final nextActive = !_wisdomOffers[index].isActive;
    _wisdomOffers[index] = _wisdomOffers[index].copyWith(isActive: nextActive);
    if (nextActive) {
      _weeklyWisdomExchanges += 1;
    }
    notifyListeners();
  }

  void acceptVolunteerSession(String sessionId) {
    final index = _volunteerSessions.indexWhere((s) => s.id == sessionId);
    if (index == -1) return;
    _volunteerSessions[index] =
        _volunteerSessions[index].copyWith(accepted: true);
    _weeklyWisdomExchanges += 1;
    _gratitudeWall.insert(
      0,
      GratitudeNote(
        id: 'grat_${DateTime.now().millisecondsSinceEpoch}',
        fromName: 'Aarav (Youth Volunteer)',
        message: 'Confirmed session: ${_volunteerSessions[index].title}',
        timeLabel: 'Just now',
      ),
    );
    notifyListeners();
  }

  // Scam Shield & UPI Sandbox
  ScamAnalysisResult runScamAnalysis(String input) {
    final result = _scamDetector.analyze(input);
    _lastScamAnalysis = result;
    if (result.verdict == ScamVerdict.danger) {
      _cityScamsPrevented += 1;
      _scamAlertLog.insert(
        0,
        'Just now — Flagged danger: "${result.inputText.length > 48 ? '${result.inputText.substring(0, 48)}...' : result.inputText}"',
      );
    }
    notifyListeners();
    return result;
  }

  void recordUpiPracticeSuccess() {
    _upiPracticeCompletedCount += 1;
    notifyListeners();
  }

  // Admin KYC & City Rule Push
  void approveKycCandidate(String candidateId) {
    final index = _kycCandidates.indexWhere((c) => c.id == candidateId);
    if (index == -1) return;
    _kycCandidates[index] = _kycCandidates[index].copyWith(approved: true);
    notifyListeners();
  }

  void pushCityScamRule(String ruleText) {
    _activeScamRuleBanner = ruleText;
    notifyListeners();
  }

  /// Executes low-risk Voice Mitr actions directly, or returns false if the
  /// plan requires explicit 1-step confirmation in the UI first.
  Future<void> executeConfirmedVoicePlan(VoiceIntentPlan plan) async {
    switch (plan.actionType) {
      case VoiceActionType.none:
        return;
      case VoiceActionType.openMedicalCard:
        setActiveRole(AppRole.senior);
        setSeniorSubRoute(SeniorSubRoute.medicines);
        return;
      case VoiceActionType.openScamShield:
        setActiveRole(AppRole.senior);
        setSeniorSubRoute(SeniorSubRoute.safeDigitalHelper);
        return;
      case VoiceActionType.openSilverWisdom:
        setActiveRole(AppRole.senior);
        setSeniorSubRoute(SeniorSubRoute.silverWisdom);
        return;
      case VoiceActionType.openServices:
        setActiveRole(AppRole.senior);
        setSeniorSubRoute(SeniorSubRoute.services);
        return;
      case VoiceActionType.markMorningMedicineTaken:
        markNextMedicineTaken();
        return;
      case VoiceActionType.logWellnessGood:
        await logWellnessGood();
        return;
      case VoiceActionType.switchLanguage:
        if (plan.targetLocaleCode != null) {
          await setLocaleCode(plan.targetLocaleCode!);
        }
        return;
      case VoiceActionType.switchMode:
        if (plan.targetViewMode != null) {
          await setSeniorViewMode(plan.targetViewMode!, bypassLock: true);
        }
        return;
      case VoiceActionType.requestPlumberConfirm:
        final plumber = _partners.firstWhere(
          (p) => p.id == 'partner_plumber',
          orElse: () => _partners.first,
        );
        requestService(
          title: 'Kitchen Tap Leak Repair (Voice Mitr)',
          partner: plumber,
          paymentOption: PaymentOption.childPaysRemotely,
          escortRequested: true,
        );
        return;
      case VoiceActionType.triggerSos:
        triggerSosCountdown();
        return;
    }
  }

  @override
  void dispose() {
    _sosTimer?.cancel();
    super.dispose();
  }
}
