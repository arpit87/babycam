import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends ChangeNotifier {
  SettingsService._();
  static final SettingsService instance = SettingsService._();

  late SharedPreferences _prefs;

  // sound sensitivity 0..100; threshold above which an alert fires
  double soundSensitivity = 55;
  // motion sensitivity 0..100
  double motionSensitivity = 50;
  // night mode (low light enhancement on baby station preview)
  bool nightMode = true;
  // keep screen dimmed on baby station
  bool dimScreen = true;
  // notify on events
  bool notifyOnSound = true;
  bool notifyOnMotion = true;
  // server port for baby station MJPEG/control
  int serverPort = 8088;
  // baby name
  String babyName = 'Baby';

  Future<void> load(SharedPreferences prefs) async {
    _prefs = prefs;
    soundSensitivity = prefs.getDouble('soundSensitivity') ?? soundSensitivity;
    motionSensitivity = prefs.getDouble('motionSensitivity') ?? motionSensitivity;
    nightMode = prefs.getBool('nightMode') ?? nightMode;
    dimScreen = prefs.getBool('dimScreen') ?? dimScreen;
    notifyOnSound = prefs.getBool('notifyOnSound') ?? notifyOnSound;
    notifyOnMotion = prefs.getBool('notifyOnMotion') ?? notifyOnMotion;
    serverPort = prefs.getInt('serverPort') ?? serverPort;
    babyName = prefs.getString('babyName') ?? babyName;
  }

  Future<void> update({
    double? soundSensitivity,
    double? motionSensitivity,
    bool? nightMode,
    bool? dimScreen,
    bool? notifyOnSound,
    bool? notifyOnMotion,
    int? serverPort,
    String? babyName,
  }) async {
    if (soundSensitivity != null) {
      this.soundSensitivity = soundSensitivity;
      await _prefs.setDouble('soundSensitivity', soundSensitivity);
    }
    if (motionSensitivity != null) {
      this.motionSensitivity = motionSensitivity;
      await _prefs.setDouble('motionSensitivity', motionSensitivity);
    }
    if (nightMode != null) {
      this.nightMode = nightMode;
      await _prefs.setBool('nightMode', nightMode);
    }
    if (dimScreen != null) {
      this.dimScreen = dimScreen;
      await _prefs.setBool('dimScreen', dimScreen);
    }
    if (notifyOnSound != null) {
      this.notifyOnSound = notifyOnSound;
      await _prefs.setBool('notifyOnSound', notifyOnSound);
    }
    if (notifyOnMotion != null) {
      this.notifyOnMotion = notifyOnMotion;
      await _prefs.setBool('notifyOnMotion', notifyOnMotion);
    }
    if (serverPort != null) {
      this.serverPort = serverPort;
      await _prefs.setInt('serverPort', serverPort);
    }
    if (babyName != null) {
      this.babyName = babyName;
      await _prefs.setString('babyName', babyName);
    }
    notifyListeners();
  }
}
