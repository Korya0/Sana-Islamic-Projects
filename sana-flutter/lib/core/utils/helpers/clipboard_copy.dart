import 'package:flutter/services.dart';

/// Copies [text] to the system clipboard.
///
/// Returns false when the platform clipboard is unavailable so the caller
/// can show its localized error instead of crashing the action.
Future<bool> copyTextToClipboard(String text) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  } on PlatformException {
    return false;
  }
}
