import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'nutripaw_colors.dart';
import 'nutripaw_theme.dart';

enum NutriFieldDensity { standard, compact }

class NutriField extends StatelessWidget {
  const NutriField({
    required this.child,
    this.label,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.density = NutriFieldDensity.standard,
    super.key,
  });

  final Widget child;
  final String? label;
  final String? helperText;
  final String? errorText;
  final bool required;
  final bool enabled;
  final NutriFieldDensity density;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      color: enabled
          ? NutriPawColors.textMainFor(theme.brightness)
          : NutriPawColors.textMutedFor(theme.brightness),
      fontWeight: FontWeight.w700,
    );
    final supportText = errorText ?? helperText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          Row(
            children: [
              Flexible(child: Text(label!, style: labelStyle)),
              if (required)
                Text(
                  ' *',
                  style: labelStyle?.copyWith(
                    color: NutriPawColors.destructive,
                  ),
                ),
            ],
          ),
          SizedBox(
            height: density == NutriFieldDensity.compact
                ? NutriPawSpacing.xs
                : NutriPawSpacing.sm,
          ),
        ],
        child,
        if (supportText != null) ...[
          const SizedBox(height: NutriPawSpacing.xs),
          Text(
            supportText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: errorText != null
                  ? NutriPawColors.destructive
                  : NutriPawColors.textMutedFor(theme.brightness),
            ),
          ),
        ],
      ],
    );
  }
}

class NutriTextField extends StatelessWidget {
  const NutriTextField({
    this.controller,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.obscureText = false,
    this.enabled = true,
    this.loading = false,
    this.required = false,
    this.density = NutriFieldDensity.standard,
    this.visualVariant,
    this.maxLength,
    super.key,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool obscureText;
  final bool enabled;
  final bool loading;
  final bool required;
  final NutriFieldDensity density;
  final NutriPawVisualVariant? visualVariant;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final isEnabled = enabled && !loading;
    final hasError = errorText != null;

    return NutriField(
      label: label,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: isEnabled,
      density: density,
      child: _InputSurface(
        enabled: isEnabled,
        error: hasError,
        density: density,
        visualVariant: visualVariant,
        child: TextField(
          controller: controller,
          decoration: nutriInputDecoration(
            context,
            hintText: hintText,
            error: hasError,
            prefixIcon: prefixIcon,
            suffixIcon: loading ? const _FieldSpinner() : suffixIcon,
            density: density,
            visualVariant: visualVariant,
          ),
          enabled: isEnabled,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          maxLength: maxLength,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
        ),
      ),
    );
  }
}

class NutriTextarea extends StatelessWidget {
  const NutriTextarea({
    this.controller,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.enabled = true,
    this.loading = false,
    this.required = false,
    this.density = NutriFieldDensity.standard,
    this.visualVariant,
    this.minLines = 3,
    this.maxLines = 6,
    super.key,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool loading;
  final bool required;
  final NutriFieldDensity density;
  final NutriPawVisualVariant? visualVariant;
  final int minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final isEnabled = enabled && !loading;
    final hasError = errorText != null;

    return NutriField(
      label: label,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: isEnabled,
      density: density,
      child: _InputSurface(
        enabled: isEnabled,
        error: hasError,
        density: density,
        visualVariant: visualVariant,
        radius: NutriPawRadius.lg,
        child: TextField(
          controller: controller,
          decoration: nutriInputDecoration(
            context,
            hintText: hintText,
            error: hasError,
            suffixIcon: loading ? const _FieldSpinner() : null,
            density: density,
            visualVariant: visualVariant,
          ),
          enabled: isEnabled,
          minLines: minLines,
          maxLines: maxLines,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class NutriSelectOption<T> {
  const NutriSelectOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool enabled;
}

class NutriSelect<T> extends StatelessWidget {
  const NutriSelect({
    required this.options,
    this.value,
    this.onChanged,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.loading = false,
    this.required = false,
    this.density = NutriFieldDensity.standard,
    this.visualVariant,
    super.key,
  });

  final List<NutriSelectOption<T>> options;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final bool loading;
  final bool required;
  final NutriFieldDensity density;
  final NutriPawVisualVariant? visualVariant;

  @override
  Widget build(BuildContext context) {
    final isEnabled = enabled && !loading;
    final hasError = errorText != null;

    return NutriField(
      label: label,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: isEnabled,
      density: density,
      child: _InputSurface(
        enabled: isEnabled,
        error: hasError,
        density: density,
        visualVariant: visualVariant,
        child: InputDecorator(
          decoration:
              nutriInputDecoration(
                context,
                error: hasError,
                suffixIcon: loading ? const _FieldSpinner() : null,
                density: density,
                visualVariant: visualVariant,
              ).copyWith(
                contentPadding: density == NutriFieldDensity.compact
                    ? const EdgeInsets.only(left: 12, right: 10)
                    : const EdgeInsets.only(left: 18, right: 12),
              ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: _containsValue ? value : null,
              isExpanded: true,
              hint: hintText == null ? null : Text(hintText!),
              icon: loading
                  ? const SizedBox.shrink()
                  : const Icon(Icons.keyboard_arrow_down_rounded),
              items: [
                for (final option in options)
                  DropdownMenuItem<T>(
                    value: option.value,
                    enabled: option.enabled,
                    child: Row(
                      children: [
                        if (option.icon != null) ...[
                          Icon(option.icon, size: 18),
                          const SizedBox(width: NutriPawSpacing.sm),
                        ],
                        Flexible(child: Text(option.label)),
                      ],
                    ),
                  ),
              ],
              onChanged: isEnabled ? onChanged : null,
            ),
          ),
        ),
      ),
    );
  }

  bool get _containsValue {
    if (value == null) {
      return false;
    }
    return options.any((option) => option.value == value);
  }
}

class NutriOtpField extends StatefulWidget {
  const NutriOtpField({
    required this.length,
    this.value = '',
    this.onChanged,
    this.label,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.required = false,
    super.key,
  }) : assert(length > 0);

  final int length;
  final String value;
  final ValueChanged<String>? onChanged;
  final String? label;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final bool required;

  @override
  State<NutriOtpField> createState() => _NutriOtpFieldState();
}

class _NutriOtpFieldState extends State<NutriOtpField> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
    _syncFromValue(widget.value);
  }

  @override
  void didUpdateWidget(covariant NutriOtpField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.length != widget.length) {
      throw FlutterError('NutriOtpField length cannot change after creation.');
    }
    if (oldWidget.value != widget.value && widget.value != _currentValue) {
      _syncFromValue(widget.value);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NutriField(
      label: widget.label,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: widget.enabled,
      child: Row(
        children: [
          for (var index = 0; index < widget.length; index++) ...[
            Expanded(
              child: TextField(
                controller: _controllers[index],
                focusNode: _focusNodes[index],
                enabled: widget.enabled,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                textInputAction: index == widget.length - 1
                    ? TextInputAction.done
                    : TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                decoration: nutriInputDecoration(
                  context,
                  error: widget.errorText != null,
                ),
                onChanged: (value) => _handleChanged(index, value),
              ),
            ),
            if (index != widget.length - 1)
              const SizedBox(width: NutriPawSpacing.sm),
          ],
        ],
      ),
    );
  }

  void _handleChanged(int index, String rawValue) {
    if (_syncing) {
      return;
    }

    final value = rawValue.trim();
    if (value.length > 1) {
      _syncFromValue(value);
      _focusFirstEmptyOrLast();
      widget.onChanged?.call(_currentValue);
      return;
    }

    if (value.isEmpty) {
      _controllers[index].clear();
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    } else {
      _setText(index, value[value.length - 1]);
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }

    widget.onChanged?.call(_currentValue);
  }

  void _syncFromValue(String value) {
    _syncing = true;
    final digits = value.replaceAll(RegExp(r'\D'), '');
    for (var index = 0; index < widget.length; index++) {
      _setText(index, index < digits.length ? digits[index] : '');
    }
    _syncing = false;
  }

  void _setText(int index, String value) {
    final controller = _controllers[index];
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _focusFirstEmptyOrLast() {
    final emptyIndex = _controllers.indexWhere(
      (controller) => controller.text.isEmpty,
    );
    final nextIndex = emptyIndex == -1 ? widget.length - 1 : emptyIndex;
    _focusNodes[nextIndex].requestFocus();
  }

  String get _currentValue {
    return _controllers.map((controller) => controller.text).join();
  }
}

class _InputSurface extends StatelessWidget {
  const _InputSurface({
    required this.child,
    required this.enabled,
    required this.error,
    this.density = NutriFieldDensity.standard,
    this.visualVariant,
    this.radius = NutriPawRadius.xxl,
  });

  final Widget child;
  final bool enabled;
  final bool error;
  final NutriFieldDensity density;
  final NutriPawVisualVariant? visualVariant;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final fill = brightness == Brightness.dark
        ? NutriPawColors.surfaceDark
        : NutriPawColors.surfaceLight;
    final borderColor = error
        ? NutriPawColors.destructive
        : NutriPawColors.borderFor(brightness).withValues(alpha: 0.35);
    final resolvedVariant =
        visualVariant ?? NutriPawVisualVariantScope.of(context);
    final resolvedRadius =
        density == NutriFieldDensity.compact ||
            resolvedVariant == NutriPawVisualVariant.webParity
        ? NutriPawRadius.md
        : radius;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: enabled ? fill : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(resolvedRadius),
        border: Border.all(color: borderColor),
        boxShadow: enabled ? NutriPawShadows.soft(context) : const [],
      ),
      child: child,
    );
  }
}

InputDecoration nutriInputDecoration(
  BuildContext context, {
  String? hintText,
  bool error = false,
  Widget? prefixIcon,
  Widget? suffixIcon,
  NutriFieldDensity density = NutriFieldDensity.standard,
  NutriPawVisualVariant? visualVariant,
}) {
  final theme = Theme.of(context);
  final focusedColor = error
      ? NutriPawColors.destructive
      : NutriPawColors.primary;

  final resolvedVariant =
      visualVariant ?? NutriPawVisualVariantScope.of(context);
  final radius =
      density == NutriFieldDensity.compact ||
          resolvedVariant == NutriPawVisualVariant.webParity
      ? NutriPawRadius.md
      : NutriPawRadius.xxl;

  OutlineInputBorder border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    hintText: hintText,
    hintStyle: theme.textTheme.bodyMedium?.copyWith(
      color: NutriPawColors.textMutedFor(theme.brightness),
    ),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    prefixIconColor: NutriPawColors.textMutedFor(theme.brightness),
    suffixIconColor: NutriPawColors.textMutedFor(theme.brightness),
    filled: true,
    fillColor: Colors.transparent,
    contentPadding: density == NutriFieldDensity.compact
        ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
        : const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    counterText: '',
    enabledBorder: border(Colors.transparent),
    disabledBorder: border(Colors.transparent),
    focusedBorder: border(focusedColor, width: 1.5),
    errorBorder: border(Colors.transparent),
    focusedErrorBorder: border(NutriPawColors.destructive, width: 1.5),
  );
}

class _FieldSpinner extends StatelessWidget {
  const _FieldSpinner();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(13),
      child: SizedBox.square(
        dimension: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}
