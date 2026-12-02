// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'WeCare';

  @override
  String get appTagline => 'கண்ணியத்துடன் முதுமை';

  @override
  String get backToHome => 'முகப்புக்குத் திரும்பு';

  @override
  String get tapToSpeak => 'பேசவும் (குரல் உதவியாளர்)';

  @override
  String get readAloud => 'படித்துக் காட்டு';

  @override
  String get roleSenior => 'மூத்தவர்';

  @override
  String get roleBuddy => 'அண்டை நண்பர்';

  @override
  String get roleFamily => 'குடும்பம்';

  @override
  String get roleSplitDemo => 'நேரடி பிரிவு காட்சி';

  @override
  String get goodMorning => 'காலை வணக்கம்';

  @override
  String get goodAfternoon => 'மதிய வணக்கம்';

  @override
  String get goodEvening => 'மாலை வணக்கம்';

  @override
  String get sosBannerTitle => 'உடனடி உதவி தேவை';

  @override
  String get sosBannerSubtitle =>
      'அண்டை வீட்டார், குடும்பம் மற்றும் ஆம்புலன்ஸுக்கு தகவல்';

  @override
  String get sosCountdownTitle => 'அவசர உதவிச் செய்தி அனுப்பப்படுகிறது';

  @override
  String get sosCountdownHint =>
      'தவறுதலாக அழுத்தியிருந்தால் பச்சை பொத்தானை அழுத்தவும்';

  @override
  String get sosCancelButton => 'நான் பாதுகாப்பாக இருக்கிறேன் — ரத்து செய்';

  @override
  String get sosActiveTitle => 'உதவி வந்து கொண்டிருக்கிறது';

  @override
  String get sosDispatchedTo =>
      'அண்டை நண்பர் ராஜேஷ் (180 மீ) மற்றும் மகள் மீராவுக்கு மருத்துவ அட்டையுடன் தகவல் அனுப்பப்பட்டது.';

  @override
  String get sosResolvedButton => 'பாதுகாப்பாக உள்ளேன் — எச்சரிக்கையை நிறுத்து';

  @override
  String get imGoodButton => 'இன்று நான் நலமாக இருக்கிறேன்';

  @override
  String get imGoodDone => 'இன்றைய நலம் குடும்பத்துக்குத் தெரிவிக்கப்பட்டது';

  @override
  String get moodPrompt => 'இன்று உங்கள் மனம் எப்படி உள்ளது?';

  @override
  String get moodHappy => 'மகிழ்ச்சி';

  @override
  String get moodOkay => 'சரி';

  @override
  String get moodLonely => 'தனிமை';

  @override
  String get tileMedicines => 'என் மருந்துகள் & நலம்';

  @override
  String get tileMedicinesSub => 'மாத்திரை நேரம், நினைவூட்டல், மருத்துவ அட்டை';

  @override
  String get tileServices => 'அண்டை உதவி & சேவைகள்';

  @override
  String get tileServicesSub => 'மளிகை, மருந்து, ஆட்டோ மற்றும் உள்ளூர் எண்கள்';

  @override
  String get tileCommunity => 'பேச & இணைய';

  @override
  String get tileCommunitySub => 'நண்பருடன் பேச, நிகழ்வுகள், அனுபவம் பகிர';

  @override
  String get tileSafety => 'பாதுகாப்பான டிஜிட்டல் உதவி';

  @override
  String get tileSafetySub => 'மோசடி செய்திகளை சரிபார்க்க & UPI பயிற்சி';

  @override
  String medsDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count மருந்துகள் இன்று உள்ளன',
      one: '1 மருந்து இப்போது எடுக்க வேண்டும்',
      zero: 'இன்றைய அனைத்து மருந்துகளும் எடுத்துக்கொண்டீர்கள்!',
    );
    return '$_temp0';
  }

  @override
  String get medTakeButton => 'எடுத்துக்கொண்டேன்';

  @override
  String get medTakenLabel => 'எடுத்தாச்சு';

  @override
  String get medRefillButton => 'அண்டை நண்பரிடம் மருந்து கேட்கவும்';

  @override
  String get medRefillSent => 'கோரிக்கை அனுப்பப்பட்டது';

  @override
  String get myMedicalCard => 'என் மருத்துவ அட்டை';

  @override
  String get errandRequestTitle => 'இன்று உங்களுக்கு என்ன உதவி தேவை?';

  @override
  String get errandMedicine => 'மருந்து வாங்க';

  @override
  String get errandGrocery => 'மளிகை பொருட்கள்';

  @override
  String get errandRide => 'ஆட்டோ / பயணம்';

  @override
  String get errandBank => 'வங்கி / அரசு உதவி';

  @override
  String get verifiedDirectory => 'நம்பகமான உள்ளூர் எண்கள்';

  @override
  String get callNow => 'அழைக்கவும்';

  @override
  String get buddyTitle => 'உங்கள் அண்டை நண்பர்';

  @override
  String get circleTitle => 'பகுதி நண்பர்கள் வட்டம்';

  @override
  String get dignityTitle => 'அண்டை வீட்டாருக்கு நான் செய்யக்கூடிய உதவி';

  @override
  String get dignitySubtitle =>
      'உங்கள் அனுபவம், கதைகள் அல்லது நேரத்தைப் பகிருங்கள்';

  @override
  String get scamShieldTitle => 'இந்தச் செய்தி பாதுகாப்பானதா?';

  @override
  String get scamCheckButton => 'செய்தியைச் சரிபார்க்கவும்';

  @override
  String get upiSandboxTitle => 'பாதுகாப்பான UPI பயிற்சி';

  @override
  String get upiSandboxNote => 'பயிற்சி முறை — உண்மையான பணம் செலவாகாது';

  @override
  String get roleVolunteer => 'தன்னார்வலர்';

  @override
  String get roleAdmin => 'RWA நிர்வாகி';

  @override
  String get viewSimple => 'எளியது';

  @override
  String get viewIntermediate => 'முழுமையானது';

  @override
  String get chooseViewTitle => 'திரை அமைப்பைத் தேர்ந்தெடுக்கவும்';

  @override
  String get keepCurrentView => 'தற்போதைய திரையை வைத்திரு';

  @override
  String get modeLockedNote =>
      'உங்கள் வசதிக்காக மீரா திரை அமைப்பைப் பூட்டியுள்ளார்.';

  @override
  String get silverWisdomTitle => 'சில்வர் விஸ்டம் பரிமாற்றம்';

  @override
  String get silverWisdomSub =>
      'உங்கள் அறிவைப் பகிர்ந்து டிஜிட்டல் உதவி பெறுங்கள்';

  @override
  String get restingToday => 'இன்று ஓய்வில் உள்ளேன்';

  @override
  String get restingTodaySub => 'தயக்கமின்றி அழைப்புகளை நிறுத்துங்கள்';

  @override
  String get gratitudeWall => 'நன்றிச் சுவர்';

  @override
  String get qrHandshakeTitle => 'கடவுச்சொல் இல்லாத QR அமைப்பு';

  @override
  String get linkedNeighboursTitle => 'இணைக்கப்பட்ட அண்டை வீட்டார்';

  @override
  String get zeroAppNote => 'செயலி தேவையில்லை — நேரடி அழைப்பு & WhatsApp';
}
