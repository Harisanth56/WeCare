// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'WeCare';

  @override
  String get appTagline => 'सम्मान के साथ जीवन';

  @override
  String get backToHome => 'होम पर वापस जाएँ';

  @override
  String get tapToSpeak => 'बोलें (वॉइस सहायक)';

  @override
  String get readAloud => 'सुनें';

  @override
  String get roleSenior => 'वरिष्ठ जन';

  @override
  String get roleBuddy => 'पड़ोसी मित्र';

  @override
  String get roleFamily => 'परिवार';

  @override
  String get roleSplitDemo => 'लाइव स्प्लिट व्यू';

  @override
  String get goodMorning => 'सुप्रभात';

  @override
  String get goodAfternoon => 'नमस्कार';

  @override
  String get goodEvening => 'शुभ संध्या';

  @override
  String get sosBannerTitle => 'तुरंत मदद चाहिए';

  @override
  String get sosBannerSubtitle => 'पड़ोसी, परिवार और एम्बुलेंस को सूचना भेजें';

  @override
  String get sosCountdownTitle => 'आपातकालीन संदेश भेजा जा रहा है';

  @override
  String get sosCountdownHint => 'अगर गलती से दबा है, तो नीचे हरा बटन दबाएँ';

  @override
  String get sosCancelButton => 'मैं सुरक्षित हूँ — रद्द करें';

  @override
  String get sosActiveTitle => 'मदद आ रही है';

  @override
  String get sosDispatchedTo =>
      'पड़ोसी राजेश (180 मीटर दूर) और बेटी मीरा को सूचना व मेडिकल कार्ड भेजा गया।';

  @override
  String get sosResolvedButton => 'अब सुरक्षित हूँ — अलर्ट बंद करें';

  @override
  String get imGoodButton => 'मैं आज बिल्कुल ठीक हूँ';

  @override
  String get imGoodDone => 'आज की सूचना परिवार को भेज दी गई';

  @override
  String get moodPrompt => 'आज आपका मन कैसा है?';

  @override
  String get moodHappy => 'खुश';

  @override
  String get moodOkay => 'ठीक';

  @override
  String get moodLonely => 'अकेला';

  @override
  String get tileMedicines => 'मेरी दवाइयाँ और स्वास्थ्य';

  @override
  String get tileMedicinesSub => 'दवाई समय, याद दिलाना और मेडिकल कार्ड';

  @override
  String get tileServices => 'पड़ोसी मदद और सेवाएँ';

  @override
  String get tileServicesSub => 'राशन, दवाई, ऑटो और स्थानीय नंबर';

  @override
  String get tileCommunity => 'बातचीत और मिलन';

  @override
  String get tileCommunitySub => 'मित्र से बात करें, समूह और अनुभव साझा करें';

  @override
  String get tileSafety => 'सुरक्षित डिजिटल सहायक';

  @override
  String get tileSafetySub => 'धोखाधड़ी जाँचें और सुरक्षित UPI अभ्यास करें';

  @override
  String medsDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दवाइयाँ आज बाकी हैं',
      one: '1 दवाई अभी लेनी है',
      zero: 'आज की सभी दवाइयाँ हो गईं!',
    );
    return '$_temp0';
  }

  @override
  String get medTakeButton => 'मैंने दवाई ली';

  @override
  String get medTakenLabel => 'ले ली गई';

  @override
  String get medRefillButton => 'पड़ोसी से नई दवाई मँगवाएँ';

  @override
  String get medRefillSent => 'अनुरोध भेजा गया';

  @override
  String get myMedicalCard => 'मेरा मेडिकल कार्ड';

  @override
  String get errandRequestTitle => 'आज आपको किस मदद की ज़रूरत है?';

  @override
  String get errandMedicine => 'दवाई लाना';

  @override
  String get errandGrocery => 'राशन / सब्ज़ी';

  @override
  String get errandRide => 'ऑटो / सवारी';

  @override
  String get errandBank => 'बैंक / सरकारी मदद';

  @override
  String get verifiedDirectory => 'भरोसेमंद स्थानीय नंबर';

  @override
  String get callNow => 'कॉल करें';

  @override
  String get buddyTitle => 'आपके पड़ोसी मित्र';

  @override
  String get circleTitle => 'मोहल्ला मिलन समूह';

  @override
  String get dignityTitle => 'मैं पड़ोसियों की क्या मदद कर सकता हूँ';

  @override
  String get dignitySubtitle => 'अपना अनुभव, कहानियाँ या समय साझा करें';

  @override
  String get scamShieldTitle => 'क्या यह संदेश सुरक्षित है?';

  @override
  String get scamCheckButton => 'संदेश जाँचें';

  @override
  String get upiSandboxTitle => 'सुरक्षित UPI अभ्यास';

  @override
  String get upiSandboxNote => 'अभ्यास मोड — कोई असली पैसा नहीं कटेगा';

  @override
  String get roleVolunteer => 'स्वयंसेवक';

  @override
  String get roleAdmin => 'RWA एडमिन';

  @override
  String get viewSimple => 'सरल';

  @override
  String get viewIntermediate => 'मध्यम';

  @override
  String get chooseViewTitle => 'अपनी स्क्रीन का रूप चुनें';

  @override
  String get keepCurrentView => 'वर्तमान व्यू रखें';

  @override
  String get modeLockedNote => 'आपकी सुविधा के लिए मीरा ने स्क्रीन लॉक की है।';

  @override
  String get silverWisdomTitle => 'सिल्वर विज़डम आदान-प्रदान';

  @override
  String get silverWisdomSub => 'अपना ज्ञान बाँटें और डिजिटल मदद पाएं';

  @override
  String get restingToday => 'आज आराम कर रहे हैं';

  @override
  String get restingTodaySub => 'बिना झिझक अनुरोध रोकें';

  @override
  String get gratitudeWall => 'आभार दीवार';

  @override
  String get qrHandshakeTitle => 'बिना पासवर्ड QR सेटअप';

  @override
  String get linkedNeighboursTitle => 'जुड़े हुए नज़दीकी पड़ोसी';

  @override
  String get zeroAppNote => 'किसी ऐप की ज़रूरत नहीं — सीधे कॉल और WhatsApp';
}
