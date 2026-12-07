import 'dart:async';
import 'package:flutter/services.dart';

class ClipboardClearService {
  static Timer? _timer;

  static void scheduleClean(int seconds) {
    _timer?.cancel();
    if (seconds <= 0) return;
    _timer = Timer(Duration(seconds: seconds), () {
      Clipboard.setData(const ClipboardData(text: ''));
    });
  }

  static void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
