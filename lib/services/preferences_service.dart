import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService extends ChangeNotifier {
  PreferencesService._();
  static final PreferencesService instance = PreferencesService._();

  SharedPreferences? _prefs;

  bool talkback = false;
  bool sounds = true;
  bool vibration = true;
  bool highContrast = false;
  double fontScale = 1.0;

  bool notifOfertasCercanas = true;
  bool notifVencimiento = true;
  bool notifSonido = true;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    talkback = _prefs!.getBool('talkback') ?? false;
    sounds = _prefs!.getBool('sounds') ?? true;
    vibration = _prefs!.getBool('vibration') ?? true;
    highContrast = _prefs!.getBool('high_contrast') ?? false;
    fontScale = _prefs!.getDouble('font_scale') ?? 1.0;
    notifOfertasCercanas = _prefs!.getBool('notif_ofertas') ?? true;
    notifVencimiento = _prefs!.getBool('notif_vencimiento') ?? true;
    notifSonido = _prefs!.getBool('notif_sonido') ?? true;
    notifyListeners();
  }

  Future<void> saveAccessibility({
    required bool talkback,
    required bool sounds,
    required bool vibration,
    required bool highContrast,
    required double fontScale,
  }) async {
    this.talkback = talkback;
    this.sounds = sounds;
    this.vibration = vibration;
    this.highContrast = highContrast;
    this.fontScale = fontScale;
    await _prefs?.setBool('talkback', talkback);
    await _prefs?.setBool('sounds', sounds);
    await _prefs?.setBool('vibration', vibration);
    await _prefs?.setBool('high_contrast', highContrast);
    await _prefs?.setDouble('font_scale', fontScale);
    notifyListeners();
  }

  Future<void> saveNotificationPrefs({
    required bool ofertasCercanas,
    required bool vencimiento,
    required bool sonido,
  }) async {
    notifOfertasCercanas = ofertasCercanas;
    notifVencimiento = vencimiento;
    notifSonido = sonido;
    await _prefs?.setBool('notif_ofertas', ofertasCercanas);
    await _prefs?.setBool('notif_vencimiento', vencimiento);
    await _prefs?.setBool('notif_sonido', sonido);
    notifyListeners();
  }
}
