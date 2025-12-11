import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String _keyShopCode = 'shop_code';

  static Future<void> saveShopCode(String shopCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyShopCode, shopCode);
  }

  static Future<String?> getShopCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyShopCode);
  }

  static const String _keyToken = 'auth_token';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  static const String _keyShopName = 'shop_name';

  static Future<void> saveShopName(String shopName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyShopName, shopName);
  }

  static Future<String?> getShopName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyShopName);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyShopCode);
    await prefs.remove(_keyShopName);
    await prefs.remove(_keyToken);
  }
}
