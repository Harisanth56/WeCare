// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'WeCare';

  @override
  String get appTagline => 'അന്തസ്സോടെ വാർദ്ധക്യം';

  @override
  String get backToHome => 'ഹോമിലേക്ക് മടങ്ങുക';

  @override
  String get tapToSpeak => 'സംസാരിക്കുക (വോയ്‌സ് സഹായി)';

  @override
  String get readAloud => 'വായിച്ചു കേൾപ്പിക്കുക';

  @override
  String get roleSenior => 'മുതിർന്നവർ';

  @override
  String get roleBuddy => 'അയൽക്കാരൻ';

  @override
  String get roleFamily => 'കുടുംബം';

  @override
  String get roleSplitDemo => 'ലൈവ് സ്പ്ലിറ്റ് വ്യൂ';

  @override
  String get goodMorning => 'സുപ്രഭാതം';

  @override
  String get goodAfternoon => 'നമസ്കാരം';

  @override
  String get goodEvening => 'ശുഭ സന്ധ്യ';

  @override
  String get sosBannerTitle => 'അടിയന്തര സഹായം വേണം';

  @override
  String get sosBannerSubtitle =>
      'അയൽക്കാരെയും കുടുംബത്തെയും ആംബുലൻസിനെയും അറിയിക്കും';

  @override
  String get sosCountdownTitle => 'അടിയന്തര സന്ദേശം അയയ്ക്കുന്നു';

  @override
  String get sosCountdownHint =>
      'അബദ്ധത്തിൽ അമർത്തിയതാണെങ്കിൽ പച്ച ബട്ടൺ അമർത്തുക';

  @override
  String get sosCancelButton => 'ഞാൻ സുരക്ഷിതനാണ് — റദ്ദാക്കുക';

  @override
  String get sosActiveTitle => 'സഹായം ഉടൻ എത്തും';

  @override
  String get sosDispatchedTo =>
      'അയൽക്കാരൻ രാജേഷിനെയും (180 മീ.) മകൾ മീരയെയും മെഡിക്കൽ കാർഡ് സഹിതം അറിയിച്ചു.';

  @override
  String get sosResolvedButton => 'സുരക്ഷിതനായി — അലേർട്ട് നിർത്തുക';

  @override
  String get imGoodButton => 'ഞാൻ ഇന്ന് സുഖമായിരിക്കുന്നു';

  @override
  String get imGoodDone => 'ഇന്നത്തെ വിവരം കുടുംബത്തെ അറിയിച്ചു';

  @override
  String get moodPrompt => 'ഇന്ന് നിങ്ങൾക്ക് എങ്ങനെ തോന്നുന്നു?';

  @override
  String get moodHappy => 'സന്തോഷം';

  @override
  String get moodOkay => 'സാധാരണം';

  @override
  String get moodLonely => 'ഏകാന്തത';

  @override
  String get tileMedicines => 'മരുന്നുകളും ആരോഗ്യവും';

  @override
  String get tileMedicinesSub =>
      'മരുന്ന് സമയം, ഓർമ്മപ്പെടുത്തൽ, മെഡിക്കൽ കാർഡ്';

  @override
  String get tileServices => 'അയൽസഹായവും സേവനങ്ങളും';

  @override
  String get tileServicesSub => 'പലചരക്ക്, മരുന്ന്, ഓട്ടോ, പ്രധാന നമ്പറുകൾ';

  @override
  String get tileCommunity => 'സംസാരിക്കാം, ഒത്തുചേരാം';

  @override
  String get tileCommunitySub => 'കൂട്ടുകാരനെ വിളിക്കാം, അറിവുകൾ പങ്കിടാം';

  @override
  String get tileSafety => 'സുരക്ഷിത ഡിജിറ്റൽ സഹായി';

  @override
  String get tileSafetySub => 'തട്ടിപ്പ് സന്ദേശങ്ങൾ പരിശോധിക്കാം, UPI പഠിക്കാം';

  @override
  String medsDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മരുന്നുകൾ ഇന്ന് ബാക്കിയുണ്ട്',
      one: '1 മരുന്ന് ഇപ്പോൾ കഴിക്കാനുണ്ട്',
      zero: 'ഇന്നത്തെ എല്ലാ മരുന്നുകളും കഴിച്ചു!',
    );
    return '$_temp0';
  }

  @override
  String get medTakeButton => 'ഞാൻ കഴിച്ചു';

  @override
  String get medTakenLabel => 'കഴിച്ചു';

  @override
  String get medRefillButton => 'മരുന്ന് വാങ്ങാൻ അയൽക്കാരനോട് പറയുക';

  @override
  String get medRefillSent => 'ആവശ്യം അറിയിച്ചു';

  @override
  String get myMedicalCard => 'എന്റെ മെഡിക്കൽ കാർഡ്';

  @override
  String get errandRequestTitle => 'ഇന്ന് എന്ത് സഹായമാണ് വേണ്ടത്?';

  @override
  String get errandMedicine => 'മരുന്ന് വാങ്ങാൻ';

  @override
  String get errandGrocery => 'പലചരക്ക് സാധനങ്ങൾ';

  @override
  String get errandRide => 'ഓട്ടോ / യാത്ര';

  @override
  String get errandBank => 'ബാങ്ക് / സർക്കാർ സഹായം';

  @override
  String get verifiedDirectory => 'വിശ്വസനീയമായ പ്രാദേശിക നമ്പറുകൾ';

  @override
  String get callNow => 'വിളിക്കുക';

  @override
  String get buddyTitle => 'നിങ്ങളുടെ അയൽക്കൂട്ടുകാരൻ';

  @override
  String get circleTitle => 'അയൽക്കൂട്ട പരിപാടികൾ';

  @override
  String get dignityTitle => 'അയൽക്കാർക്ക് എനിക്ക് ചെയ്യാവുന്ന സഹായം';

  @override
  String get dignitySubtitle => 'നിങ്ങളുടെ അറിവും കഥകളും അനുഭവവും പങ്കുവെക്കാം';

  @override
  String get scamShieldTitle => 'ഈ സന്ദേശം സുരക്ഷിതമാണോ?';

  @override
  String get scamCheckButton => 'സന്ദേശം പരിശോധിക്കുക';

  @override
  String get upiSandboxTitle => 'സുരക്ഷിത UPI പരിശീലനം';

  @override
  String get upiSandboxNote => 'പരിശീലന മോഡ് — പണമൊന്നും നഷ്ടപ്പെടില്ല';

  @override
  String get roleVolunteer => 'സന്നദ്ധപ്രവർത്തകൻ';

  @override
  String get roleAdmin => 'RWA അഡ്മിൻ';

  @override
  String get viewSimple => 'ലളിതം';

  @override
  String get viewIntermediate => 'പൂർണ്ണം';

  @override
  String get chooseViewTitle => 'സ്ക്രീൻ രീതി തിരഞ്ഞെടുക്കുക';

  @override
  String get keepCurrentView => 'ഇപ്പോഴത്തെ രീതി തുടരുക';

  @override
  String get modeLockedNote =>
      'നിങ്ങളുടെ സൗകര്യത്തിനായി മീര സ്ക്രീൻ ലോക്ക് ചെയ്തിരിക്കുന്നു.';

  @override
  String get silverWisdomTitle => 'സിൽവർ വിസ്ഡം കൈമാറ്റം';

  @override
  String get silverWisdomSub => 'നിങ്ങളുടെ അറിവ് പങ്കിടൂ, ഡിജിറ്റൽ സഹായം നേടൂ';

  @override
  String get restingToday => 'ഇന്ന് വിശ്രമിക്കുന്നു';

  @override
  String get restingTodaySub => 'ആവശ്യങ്ങൾ താൽക്കാലികമായി നിർത്തുക';

  @override
  String get gratitudeWall => 'നന്ദി ചുവർ';

  @override
  String get qrHandshakeTitle => 'പാസ്‌വേഡ് ഇല്ലാത്ത QR സെറ്റപ്പ്';

  @override
  String get linkedNeighboursTitle => 'ചേർത്ത അയൽക്കാർ';

  @override
  String get zeroAppNote => 'ആപ്പ് ആവശ്യമില്ല — ഫോൺ കോളും WhatsApp-ഉം മാത്രം';
}
