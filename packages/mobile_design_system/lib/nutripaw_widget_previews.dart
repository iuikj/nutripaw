import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

import 'mobile_design_system.dart';

@Preview(
  name: 'Primary Button',
  group: 'NutriPaw Buttons',
  size: Size(390, 180),
  theme: nutriPreviewTheme,
  wrapper: nutriPreviewWrapper,
)
Widget nutriPrimaryButtonPreview() {
  return NutriButton(
    icon: Icons.save_rounded,
    onPressed: () {},
    child: const Text('Save meal'),
  );
}
