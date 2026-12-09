import 'package:flutter/material.dart';

/// Shows a short message with an optional action, replacing any snackbar
/// that is already up so messages never queue behind each other.
void showNoticeSnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        // Snackbars with an action stay up by default; these should not.
        persist: false,
        duration: const Duration(seconds: 5),
        action: actionLabel == null || onAction == null
            ? null
            : SnackBarAction(
                label: actionLabel.toUpperCase(),
                onPressed: onAction,
              ),
      ),
    );
}
