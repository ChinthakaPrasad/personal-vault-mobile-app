import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

class ScreenshotBlocker {
  static const _channel = MethodChannel('com.lumizec.vault/screenshot');

  static Future<void> enable() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('enableScreenshotBlock');
    } on MissingPluginException {
      // Platform doesn't support screenshot blocking
    }
  }

  static Future<void> disable() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('disableScreenshotBlock');
    } on MissingPluginException {
      // Platform doesn't support screenshot blocking
    }
  }
}
