/// Snackbar utility.
/// Provides quick access to show snackbar messages.
library;

import 'package:flutter/material.dart';
import '../../core/config/app_theme.dart';

class SnackbarUtil {
  SnackbarUtil._();

  static void showSuccess(BuildContext context, String message) {
    _show(context, message, AppTheme.successColor);
  }

  static void showError(BuildContext context, String message) {
    _show(context, message, AppTheme.errorColor);
  }

  static void showWarning(BuildContext context, String message) {
    _show(context, message, AppTheme.warningColor);
  }

  static void showInfo(BuildContext context, String message) {
    _show(context, message, Colors.blue);
  }

  static void _show(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
