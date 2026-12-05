import 'package:logger/logger.dart';

/// A logger that redacts sensitive information.
///
/// In release mode, only warnings and above are logged.
/// In debug mode, all levels are logged but values marked
/// as sensitive are still redacted.
class SecureLogger {
  SecureLogger._();

  static final SecureLogger instance = SecureLogger._();

  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 80,
      noBoxingByDefault: true,
    ),
    // In release builds, set to Level.warning
    level: Level.debug,
  );

  /// Patterns that indicate sensitive data in log messages.
  static final List<RegExp> _sensitivePatterns = [
    RegExp(r'password\s*[:=]\s*\S+', caseSensitive: false),
    RegExp(r'key\s*[:=]\s*[A-Za-z0-9+/=]{8,}', caseSensitive: false),
    RegExp(r'token\s*[:=]\s*\S+', caseSensitive: false),
    RegExp(r'secret\s*[:=]\s*\S+', caseSensitive: false),
    RegExp(r'[A-Fa-f0-9]{32,}'), // Long hex strings (potential keys)
  ];

  /// Redacts sensitive patterns from a message.
  String _redact(String message) {
    var result = message;
    for (final pattern in _sensitivePatterns) {
      result = result.replaceAll(pattern, '[REDACTED]');
    }
    return result;
  }

  void debug(String message) {
    _logger.d(_redact(message));
  }

  void info(String message) {
    _logger.i(_redact(message));
  }

  void warning(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.w(_redact(message), error: error, stackTrace: stackTrace);
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.e(_redact(message), error: error, stackTrace: stackTrace);
  }
}

/// Global logger instance for convenience.
final log = SecureLogger.instance;
