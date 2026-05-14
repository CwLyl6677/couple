// lib/services/storage_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static String? get token => _prefs.getString('token');
  static String? get uid => _prefs.getString('uid');
  static String? get nickname => _prefs.getString('nickname');
  static String? get avatar => _prefs.getString('avatar');
  static String? get coupleCode => _prefs.getString('coupleCode');

  static Future<void> saveUser({
    required String token,
    required String uid,
    required String nickname,
    String avatar = '',
    String coupleCode = '',
  }) async {
    await _prefs.setString('token', token);
    await _prefs.setString('uid', uid);
    await _prefs.setString('nickname', nickname);
    await _prefs.setString('avatar', avatar);
    await _prefs.setString('coupleCode', coupleCode);
  }

  static Future<void> updateNickname(String v) => _prefs.setString('nickname', v);
  static Future<void> updateAvatar(String v) => _prefs.setString('avatar', v);
  static Future<void> updateCoupleCode(String v) => _prefs.setString('coupleCode', v);

  static Future<void> clear() => _prefs.clear();

  static bool get isLoggedIn => token != null && token!.isNotEmpty;
}
