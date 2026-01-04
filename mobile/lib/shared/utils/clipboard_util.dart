/// Clipboard utility.
/// Provides quick access to clipboard operations with feedback.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'snackbar_util.dart';

class ClipboardUtil {
  ClipboardUtil._();

  static Future<void> copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }

  static Future<void> copyToClipboard(BuildContext context, String text, String message) async {
    await copy(text);
    if (context.mounted) {
      SnackbarUtil.showSuccess(context, message);
    }
  }
}
