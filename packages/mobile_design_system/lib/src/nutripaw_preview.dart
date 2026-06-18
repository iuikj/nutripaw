import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

import 'nutripaw_theme.dart';

class NutriPreviewApp extends StatelessWidget {
  const NutriPreviewApp({
    required this.child,
    this.maxWidth = 390,
    this.padding = const EdgeInsets.all(NutriPawSpacing.lg),
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: NutriPawTheme.light(),
      darkTheme: NutriPawTheme.dark(),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

PreviewThemeData nutriPreviewTheme() {
  return PreviewThemeData(
    materialLight: NutriPawTheme.light(),
    materialDark: NutriPawTheme.dark(),
  );
}

Widget nutriPreviewWrapper(Widget child) {
  return NutriPreviewApp(child: child);
}
