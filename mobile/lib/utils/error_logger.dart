import 'dart:developer';

class ErrorLogger {
  static void logError(dynamic error, {StackTrace? stackTrace, String? context}) {
    final contextInfo = context != null ? '[$context] ' : '';
    log(
      '❌ ${contextInfo}Error: $error',
      name: 'ERROR',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
