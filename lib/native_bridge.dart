import 'package:flutter/services.dart';

/// Bridges Flutter to lightweight native Android APIs in MainActivity.kt
/// without fragile third-party Gradle plugin version conflicts.
class NativeBridge {
  static const MethodChannel _channel = MethodChannel('com.snapquote/native');

  static Future<void> saveState(String json) async {
    try {
      await _channel.invokeMethod<bool>('saveState', {'json': json});
    } catch (_) {
      // Non-Android / widget-test fallback.
    }
  }

  static Future<String?> loadState() async {
    try {
      return await _channel.invokeMethod<String?>('loadState');
    } catch (_) {
      return null;
    }
  }

  static Future<bool> shareText(String text, {String subject = 'SnapQuote'}) async {
    try {
      return await _channel.invokeMethod<bool>(
            'shareText',
            {'text': text, 'subject': subject},
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openUrl(String url) async {
    try {
      return await _channel.invokeMethod<bool>('openUrl', {'url': url}) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> printHtml(String html, String jobName) async {
    try {
      return await _channel.invokeMethod<bool>(
            'printHtml',
            {'html': html, 'jobName': jobName},
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// Launches Android's built-in SpeechRecognizer intent.
  /// Returns null if unavailable on device/emulator.
  static Future<String?> startVoiceDictation() async {
    try {
      final result = await _channel.invokeMethod<String>('startVoice');
      return result;
    } on PlatformException {
      return null;
    } catch (_) {
      return null;
    }
  }
}
