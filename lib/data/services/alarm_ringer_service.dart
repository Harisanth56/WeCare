import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wecare/domain/models/wecare_models.dart';

enum WeCareAlarmKind {
  sos,
  medicine,
}

/// Coordinates ringing the device's system alarm stream (`USAGE_ALARM` +
/// vibration on Android) for Family SOS alerts and Senior medicine reminders.
class AlarmRingerService extends ChangeNotifier {
  AlarmRingerService({bool enableNativeAudio = true})
      : _enableNativeAudio = enableNativeAudio;

  static const MethodChannel _channel =
      MethodChannel('com.example.wecare/assistant');

  final bool _enableNativeAudio;

  bool _isRinging = false;
  WeCareAlarmKind? _activeKind;
  MedicineItem? _activeMedicine;
  int _sosAlarmStartCount = 0;
  int _medicineAlarmStartCount = 0;

  bool get isRinging => _isRinging;
  WeCareAlarmKind? get activeKind => _activeKind;
  MedicineItem? get activeMedicine => _activeMedicine;
  int get sosAlarmStartCount => _sosAlarmStartCount;
  int get medicineAlarmStartCount => _medicineAlarmStartCount;

  Future<void> startSosAlarm() async {
    _isRinging = true;
    _activeKind = WeCareAlarmKind.sos;
    _activeMedicine = null;
    _sosAlarmStartCount += 1;
    notifyListeners();
    await _invokeNativeStart('sos');
  }

  Future<void> startMedicineAlarm(MedicineItem medicine) async {
    _isRinging = true;
    _activeKind = WeCareAlarmKind.medicine;
    _activeMedicine = medicine;
    _medicineAlarmStartCount += 1;
    notifyListeners();
    await _invokeNativeStart('medicine');
  }

  Future<void> stopAlarm() async {
    final wasRinging = _isRinging || _activeKind != null || _activeMedicine != null;
    _isRinging = false;
    _activeKind = null;
    _activeMedicine = null;
    if (wasRinging) {
      notifyListeners();
    }
    if (!_enableNativeAudio || kIsWeb) return;
    try {
      await _channel.invokeMethod<bool>('stopAlarm');
    } catch (_) {}
  }

  Future<void> _invokeNativeStart(String kind) async {
    if (!_enableNativeAudio || kIsWeb) return;
    try {
      final started = await _channel.invokeMethod<bool>(
        'startAlarm',
        <String, dynamic>{'kind': kind},
      );
      if (started != true) {
        await SystemSound.play(SystemSoundType.alert);
      }
    } catch (_) {
      try {
        await SystemSound.play(SystemSoundType.alert);
      } catch (_) {}
    }
  }
}
