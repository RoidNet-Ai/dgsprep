import 'package:shared_preferences/shared_preferences.dart';

class ProService {
  ProService._();

  static const _proKey = 'let_pro';

  static Future<void> init() async {}

  static Future<bool> isPro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_proKey) ?? false;
  }

  static Future<void> purchasePro() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_proKey, true);
  }

  static Future<void> restore() async {}
}
