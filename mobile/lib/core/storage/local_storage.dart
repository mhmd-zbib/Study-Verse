/// Local file-based storage service.
/// Handles persistent storage of authentication data.
library;

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../config/app_config.dart';

class LocalStorage {
  LocalStorage._();
  static final LocalStorage instance = LocalStorage._();

  Future<Directory> get _directory => getApplicationDocumentsDirectory();

  static Future<void> setToken(String token) async => instance.saveToken(token);
  static Future<String?> getToken() async => instance.loadToken();
  static Future<void> setUserId(int userId) async => instance.saveUserId(userId);
  static Future<int?> getUserId() async => instance.loadUserId();
  static Future<void> setUsername(String username) async => instance.saveUsername(username);
  static Future<String?> getUsername() async => instance.loadUsername();
  static Future<void> clear() async => instance.clearAll();

  Future<void> saveToken(String token) async {
    final dir = await _directory;
    await File('${dir.path}/${AppConfig.tokenKey}').writeAsString(token);
  }

  Future<String?> loadToken() async {
    try {
      final dir = await _directory;
      final file = File('${dir.path}/${AppConfig.tokenKey}');
      if (await file.exists()) {
        return await file.readAsString();
      }
    } catch (_) {}
    return null;
  }

  Future<void> saveUserId(int userId) async {
    final dir = await _directory;
    await File('${dir.path}/${AppConfig.userIdKey}').writeAsString(userId.toString());
  }

  Future<int?> loadUserId() async {
    try {
      final dir = await _directory;
      final file = File('${dir.path}/${AppConfig.userIdKey}');
      if (await file.exists()) {
        return int.tryParse(await file.readAsString());
      }
    } catch (_) {}
    return null;
  }

  Future<void> saveUsername(String username) async {
    final dir = await _directory;
    await File('${dir.path}/${AppConfig.usernameKey}').writeAsString(username);
  }

  Future<String?> loadUsername() async {
    try {
      final dir = await _directory;
      final file = File('${dir.path}/${AppConfig.usernameKey}');
      if (await file.exists()) {
        return await file.readAsString();
      }
    } catch (_) {}
    return null;
  }

  Future<void> clearAll() async {
    final dir = await _directory;
    final keys = [AppConfig.tokenKey, AppConfig.userIdKey, AppConfig.usernameKey];
    for (final key in keys) {
      final file = File('${dir.path}/$key');
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
