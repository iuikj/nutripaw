import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

void main() {
  test('builds light and dark Material themes', () {
    final light = NutriPawTheme.light();
    final dark = NutriPawTheme.dark();

    expect(light.useMaterial3, isTrue);
    expect(dark.useMaterial3, isTrue);
    expect(light.colorScheme.primary, NutriPawColors.primary);
    expect(dark.colorScheme.brightness, Brightness.dark);
  });

  test('applies optional app font family to text theme', () {
    final theme = NutriPawTheme.light(fontFamily: 'NutriPawCjk');

    expect(theme.textTheme.bodyMedium?.fontFamily, 'NutriPawCjk');
    expect(theme.textTheme.titleLarge?.fontFamily, 'NutriPawCjk');
  });
}
