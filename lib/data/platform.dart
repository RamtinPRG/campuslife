import 'package:flutter/services.dart';

import 'models.dart';

abstract final class CampusPlatform {
  static const _channel = MethodChannel('campuslife/device');

  static Future<bool> sync(List<Json> values) async {
    try {
      await _channel.invokeMethod<void>('syncReminders', values);
      return true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return false;
    }
  }

  static Future<bool> requestAlerts() async =>
      await _channel.invokeMethod<bool>('requestAlerts') ?? false;
  static Future<bool> saveBackup(String value) async =>
      await _channel.invokeMethod<bool>('saveBackup', value) ?? false;
  static Future<String?> openBackup() =>
      _channel.invokeMethod<String>('openBackup');
  static Future<bool> secure(String operation, [String? pin]) async {
    try {
      return await _channel.invokeMethod<bool>(operation, pin) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
