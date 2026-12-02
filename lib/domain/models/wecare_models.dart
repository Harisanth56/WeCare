// Core immutable domain models for the WeCare ecosystem.

enum AppRole {
  senior,
  child,
  volunteer,
  admin,
  splitDemo,
}

enum SeniorViewMode {
  simple,
  intermediate,
}

enum SeniorSubRoute {
  home,
  medicines,
  services,
  silverWisdom,
  safeDigitalHelper,
}

enum MoodOption {
  happy,
  okay,
  lonely,
}

enum SosPhase {
  idle,
  countdown,
  active,
}

enum ScamVerdict {
  danger,
  caution,
  noRedFlags,
}

enum PaymentOption {
  cashOnDelivery,
  childPaysRemotely,
}

class MedicineItem {
  const MedicineItem({
    required this.id,
    required this.name,
    required this.dosage,
    required this.slotLabel,
    required this.taken,
    this.refillRequested = false,
  });

  final String id;
  final String name;
  final String dosage;
  final String slotLabel;
  final bool taken;
  final bool refillRequested;

  MedicineItem copyWith({
    bool? taken,
    bool? refillRequested,
  }) {
    return MedicineItem(
      id: id,
      name: name,
      dosage: dosage,
      slotLabel: slotLabel,
      taken: taken ?? this.taken,
      refillRequested: refillRequested ?? this.refillRequested,
    );
  }
}

class MedicalCardInfo {
  const MedicalCardInfo({
    required this.seniorName,
    required this.age,
    required this.bloodGroup,
    required this.conditions,
    required this.allergies,
    required this.address,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
  });

  final String seniorName;
  final int age;
  final String bloodGroup;
  final String conditions;
  final String allergies;
  final String address;
  final String emergencyContactName;
  final String emergencyContactPhone;
}

class LinkedNeighbour {
  const LinkedNeighbour({
    required this.id,
    required this.name,
    required this.phone,
    required this.distanceLabel,
    required this.houseLabel,
    required this.isPrimary,
  });

  final String id;
  final String name;
  final String phone;
  final String distanceLabel;
  final String houseLabel;
  final bool isPrimary;
}

class ServicePartner {
  const ServicePartner({
    required this.id,
    required this.name,
    required this.category,
    required this.fixedRateLabel,
    required this.fixedFeeInr,
    required this.phone,
    required this.verifiedByRwa,
  });

  final String id;
  final String name;
  final String category;
  final String fixedRateLabel;
  final int fixedFeeInr;
  final String phone;
  final bool verifiedByRwa;
}

class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.title,
    required this.partnerName,
    required this.feeInr,
    required this.paymentOption,
    required this.escortRequested,
    required this.escortAcceptedBy,
    required this.paidByChild,
    required this.statusLabel,
    required this.createdAtLabel,
  });

  final String id;
  final String title;
  final String partnerName;
  final int feeInr;
  final PaymentOption paymentOption;
  final bool escortRequested;
  final String? escortAcceptedBy;
  final bool paidByChild;
  final String statusLabel;
  final String createdAtLabel;

  ServiceRequest copyWith({
    String? escortAcceptedBy,
    bool? paidByChild,
    String? statusLabel,
  }) {
    return ServiceRequest(
      id: id,
      title: title,
      partnerName: partnerName,
      feeInr: feeInr,
      paymentOption: paymentOption,
      escortRequested: escortRequested,
      escortAcceptedBy: escortAcceptedBy ?? this.escortAcceptedBy,
      paidByChild: paidByChild ?? this.paidByChild,
      statusLabel: statusLabel ?? this.statusLabel,
      createdAtLabel: createdAtLabel,
    );
  }
}

class SilverWisdomOffer {
  const SilverWisdomOffer({
    required this.id,
    required this.title,
    required this.description,
    required this.directionLabel,
    required this.isSeniorToCommunity,
    required this.isActive,
  });

  final String id;
  final String title;
  final String description;
  final String directionLabel;
  final bool isSeniorToCommunity;
  final bool isActive;

  SilverWisdomOffer copyWith({bool? isActive}) {
    return SilverWisdomOffer(
      id: id,
      title: title,
      description: description,
      directionLabel: directionLabel,
      isSeniorToCommunity: isSeniorToCommunity,
      isActive: isActive ?? this.isActive,
    );
  }
}

class WisdomExchangeSession {
  const WisdomExchangeSession({
    required this.id,
    required this.title,
    required this.partnerName,
    required this.scheduleLabel,
    required this.isSeniorTeaching,
    required this.accepted,
  });

  final String id;
  final String title;
  final String partnerName;
  final String scheduleLabel;
  final bool isSeniorTeaching;
  final bool accepted;

  WisdomExchangeSession copyWith({bool? accepted}) {
    return WisdomExchangeSession(
      id: id,
      title: title,
      partnerName: partnerName,
      scheduleLabel: scheduleLabel,
      isSeniorTeaching: isSeniorTeaching,
      accepted: accepted ?? this.accepted,
    );
  }
}

class GratitudeNote {
  const GratitudeNote({
    required this.id,
    required this.fromName,
    required this.message,
    required this.timeLabel,
  });

  final String id;
  final String fromName;
  final String message;
  final String timeLabel;
}

class VolunteerKycCandidate {
  const VolunteerKycCandidate({
    required this.id,
    required this.name,
    required this.roleLabel,
    required this.addressLabel,
    required this.verificationSummary,
    required this.approved,
  });

  final String id;
  final String name;
  final String roleLabel;
  final String addressLabel;
  final String verificationSummary;
  final bool approved;

  VolunteerKycCandidate copyWith({bool? approved}) {
    return VolunteerKycCandidate(
      id: id,
      name: name,
      roleLabel: roleLabel,
      addressLabel: addressLabel,
      verificationSummary: verificationSummary,
      approved: approved ?? this.approved,
    );
  }
}

class ScamAnalysisResult {
  const ScamAnalysisResult({
    required this.verdict,
    required this.headline,
    required this.advice,
    required this.matchedPhrases,
    required this.inputText,
  });

  final ScamVerdict verdict;
  final String headline;
  final String advice;
  final List<String> matchedPhrases;
  final String inputText;
}

class WardSummary {
  const WardSummary({
    required this.wardName,
    required this.seniorsCount,
    required this.verifiedVolunteers,
    required this.status,
  });

  final String wardName;
  final int seniorsCount;
  final int verifiedVolunteers;
  final String status;
}
