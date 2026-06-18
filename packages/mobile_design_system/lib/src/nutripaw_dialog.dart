import 'dart:async';

import 'package:flutter/material.dart';

import 'nutripaw_button.dart';
import 'nutripaw_colors.dart';
import 'nutripaw_theme.dart';

typedef NutriConfirmCallback = FutureOr<bool> Function();

Future<void> showNutriAlertDialog({
  required BuildContext context,
  required String title,
  required String message,
  String actionLabel = 'OK',
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NutriPawRadius.xl),
        ),
        title: Text(title),
        content: Text(message),
        actions: [
          NutriButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(actionLabel),
          ),
        ],
      );
    },
  );
}

Future<bool> showNutriConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  NutriConfirmCallback? onConfirm,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: onConfirm == null,
    builder: (dialogContext) {
      return NutriConfirmDialog(
        title: title,
        message: message,
        onConfirm: onConfirm,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
      );
    },
  );

  return result ?? false;
}

class NutriConfirmDialog extends StatefulWidget {
  const NutriConfirmDialog({
    required this.title,
    required this.message,
    this.onConfirm,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.destructive = false,
    super.key,
  });

  final String title;
  final String message;
  final NutriConfirmCallback? onConfirm;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  @override
  State<NutriConfirmDialog> createState() => _NutriConfirmDialogState();
}

class _NutriConfirmDialogState extends State<NutriConfirmDialog> {
  var _pending = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_pending,
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NutriPawRadius.xl),
          side: BorderSide(color: NutriPawColors.borderFor(theme.brightness)),
        ),
        title: Text(
          widget.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(widget.message),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          NutriButton(
            variant: NutriButtonVariant.ghost,
            onPressed: _pending ? null : () => Navigator.of(context).pop(false),
            child: Text(widget.cancelLabel),
          ),
          NutriButton(
            variant: widget.destructive
                ? NutriButtonVariant.destructive
                : NutriButtonVariant.primary,
            isLoading: _pending,
            onPressed: _pending ? null : _confirm,
            child: Text(widget.confirmLabel),
          ),
        ],
      ),
    );
  }

  Future<void> _confirm() async {
    if (widget.onConfirm == null) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() => _pending = true);
    final shouldClose = await widget.onConfirm!();
    if (!mounted) {
      return;
    }
    setState(() => _pending = false);
    if (shouldClose) {
      Navigator.of(context).pop(true);
    }
  }
}
