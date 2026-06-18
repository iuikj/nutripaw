import 'dart:async';

import 'package:flutter/material.dart';

import 'nutripaw_button.dart';
import 'nutripaw_colors.dart';
import 'nutripaw_theme.dart';

enum NutriToastVariant { success, error, info, loading, action }

class NutriToastAction {
  const NutriToastAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}

abstract interface class NutriToastController {
  String show(
    String message, {
    String? title,
    NutriToastVariant variant,
    Duration? duration,
    NutriToastAction? action,
    String? id,
  });

  void dismiss(String id);

  void dismissAll();
}

abstract final class NutriToast {
  static NutriToastController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_NutriToastScope>();
    if (scope == null) {
      throw FlutterError('NutriToastHost is missing above this context.');
    }
    return scope.controller;
  }

  static String show(
    BuildContext context,
    String message, {
    String? title,
    NutriToastVariant variant = NutriToastVariant.info,
    Duration? duration,
    NutriToastAction? action,
    String? id,
  }) {
    return of(context).show(
      message,
      title: title,
      variant: variant,
      duration: duration,
      action: action,
      id: id,
    );
  }
}

class NutriToastHost extends StatefulWidget {
  const NutriToastHost({required this.child, this.maxVisible = 3, super.key});

  final Widget child;
  final int maxVisible;

  @override
  State<NutriToastHost> createState() => _NutriToastHostState();
}

class _NutriToastHostState extends State<NutriToastHost>
    implements NutriToastController {
  final List<_ToastRecord> _records = [];
  var _nextId = 0;

  @override
  void dispose() {
    for (final record in _records) {
      record.timer?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _records.take(widget.maxVisible).toList(growable: false);
    final hiddenCount = _records.length > visible.length
        ? _records.length - visible.length
        : 0;

    return _NutriToastScope(
      controller: this,
      child: Stack(
        children: [
          widget.child,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: IgnorePointer(
                ignoring: _records.isEmpty,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: AnimatedSize(
                        duration: NutriPawMotion.control,
                        curve: Curves.easeOutCubic,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final record in visible)
                              _ToastCard(
                                key: ValueKey(record.id),
                                record: record,
                                onDismiss: () => dismiss(record.id),
                              ),
                            if (hiddenCount > 0)
                              _CollapsedToastCount(hiddenCount: hiddenCount),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  String show(
    String message, {
    String? title,
    NutriToastVariant variant = NutriToastVariant.info,
    Duration? duration,
    NutriToastAction? action,
    String? id,
  }) {
    final dedupeId = id != null && id.isNotEmpty
        ? id
        : '$variant:$title:$message';
    final toastId = dedupeId.isEmpty ? 'toast-${_nextId++}' : dedupeId;
    final existingIndex = _records.indexWhere((record) => record.id == toastId);

    setState(() {
      if (existingIndex != -1) {
        final existing = _records.removeAt(existingIndex);
        existing
          ..title = title
          ..message = message
          ..variant = variant
          ..action = action
          ..repeatCount += 1;
        existing.timer?.cancel();
        _schedule(existing, duration);
        _records.insert(0, existing);
        return;
      }

      final record = _ToastRecord(
        id: toastId,
        title: title,
        message: message,
        variant: variant,
        action: action,
      );
      _schedule(record, duration);
      _records.insert(0, record);
    });

    return toastId;
  }

  @override
  void dismiss(String id) {
    final index = _records.indexWhere((record) => record.id == id);
    if (index == -1) {
      return;
    }
    setState(() {
      _records.removeAt(index).timer?.cancel();
    });
  }

  @override
  void dismissAll() {
    setState(() {
      for (final record in _records) {
        record.timer?.cancel();
      }
      _records.clear();
    });
  }

  void _schedule(_ToastRecord record, Duration? duration) {
    final resolvedDuration = duration ?? _defaultDuration(record.variant);
    if (resolvedDuration == null) {
      return;
    }
    record.timer = Timer(resolvedDuration, () {
      if (!mounted) {
        return;
      }
      dismiss(record.id);
    });
  }

  Duration? _defaultDuration(NutriToastVariant variant) {
    return switch (variant) {
      NutriToastVariant.loading => null,
      NutriToastVariant.action => const Duration(seconds: 6),
      _ => const Duration(seconds: 4),
    };
  }
}

class _NutriToastScope extends InheritedWidget {
  const _NutriToastScope({required this.controller, required super.child});

  final NutriToastController controller;

  @override
  bool updateShouldNotify(_NutriToastScope oldWidget) {
    return controller != oldWidget.controller;
  }
}

class _ToastRecord {
  _ToastRecord({
    required this.id,
    required this.message,
    required this.variant,
    this.title,
    this.action,
  });

  final String id;
  String? title;
  String message;
  NutriToastVariant variant;
  NutriToastAction? action;
  int repeatCount = 1;
  Timer? timer;
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({required this.record, required this.onDismiss, super.key});

  final _ToastRecord record;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = _ToastPalette.resolve(theme.brightness, record.variant);
    final title = record.title ?? _defaultTitle(record.variant);

    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: NutriPawSpacing.sm),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: BorderRadius.circular(NutriPawRadius.lg),
            border: Border.all(color: palette.border),
            boxShadow: NutriPawShadows.soft(context),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: _ToastIcon(
                    variant: record.variant,
                    color: palette.foreground,
                  ),
                ),
                const SizedBox(width: NutriPawSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: palette.foreground,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (record.repeatCount > 1) ...[
                            const SizedBox(width: NutriPawSpacing.xs),
                            _RepeatBadge(
                              count: record.repeatCount,
                              color: palette.foreground,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        record.message,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.foreground.withValues(alpha: 0.86),
                        ),
                      ),
                      if (record.action != null) ...[
                        const SizedBox(height: NutriPawSpacing.sm),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: NutriButton(
                            variant: NutriButtonVariant.ghost,
                            size: NutriButtonSize.small,
                            onPressed: record.action!.onPressed,
                            child: Text(record.action!.label),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onDismiss,
                  icon: Icon(
                    Icons.close_rounded,
                    color: palette.foreground,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _defaultTitle(NutriToastVariant variant) {
    return switch (variant) {
      NutriToastVariant.success => 'Success',
      NutriToastVariant.error => 'Error',
      NutriToastVariant.loading => 'Loading',
      NutriToastVariant.action => 'Action needed',
      NutriToastVariant.info => 'Info',
    };
  }
}

class _ToastIcon extends StatelessWidget {
  const _ToastIcon({required this.variant, required this.color});

  final NutriToastVariant variant;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (variant == NutriToastVariant.loading) {
      return SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }

    final icon = switch (variant) {
      NutriToastVariant.success => Icons.check_circle_rounded,
      NutriToastVariant.error => Icons.error_rounded,
      NutriToastVariant.action => Icons.touch_app_rounded,
      NutriToastVariant.info => Icons.info_rounded,
      NutriToastVariant.loading => Icons.hourglass_top_rounded,
    };
    return Icon(icon, color: color, size: 20);
  }
}

class _RepeatBadge extends StatelessWidget {
  const _RepeatBadge({required this.count, required this.color});

  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(NutriPawRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          'x$count',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _CollapsedToastCount extends StatelessWidget {
  const _CollapsedToastCount({required this.hiddenCount});

  final int hiddenCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(NutriPawRadius.pill),
        border: Border.all(color: NutriPawColors.borderFor(theme.brightness)),
        boxShadow: NutriPawShadows.soft(context),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          '+$hiddenCount more',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ToastPalette {
  const _ToastPalette({
    required this.background,
    required this.foreground,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final Color border;

  static _ToastPalette resolve(
    Brightness brightness,
    NutriToastVariant variant,
  ) {
    final surface = NutriPawColors.surfaceFor(brightness);
    final text = NutriPawColors.textMainFor(brightness);

    Color status;
    switch (variant) {
      case NutriToastVariant.success:
        status = NutriPawColors.success;
      case NutriToastVariant.error:
        status = NutriPawColors.destructive;
      case NutriToastVariant.loading:
        status = NutriPawColors.primary;
      case NutriToastVariant.action:
        status = NutriPawColors.warning;
      case NutriToastVariant.info:
        status = NutriPawColors.info;
    }

    return _ToastPalette(
      background: Color.alphaBlend(status.withValues(alpha: 0.10), surface),
      foreground: variant == NutriToastVariant.action ? text : status,
      border: status.withValues(alpha: 0.28),
    );
  }
}
