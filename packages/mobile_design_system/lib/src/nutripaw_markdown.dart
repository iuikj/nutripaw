import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import 'nutripaw_colors.dart';
import 'nutripaw_theme.dart';

class NutriMarkdown extends StatelessWidget {
  const NutriMarkdown({
    required this.data,
    this.onTapUri,
    this.selectable = false,
    super.key,
  });

  final String data;
  final ValueChanged<Uri>? onTapUri;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final muted = NutriPawColors.textMutedFor(brightness);
    final border = NutriPawColors.borderFor(brightness);
    final surface = NutriPawColors.surfaceFor(brightness);

    return MarkdownBody(
      data: data,
      selectable: selectable,
      onTapLink: (_, href, _) {
        final uri = href == null ? null : Uri.tryParse(href);
        if (uri != null) {
          onTapUri?.call(uri);
        }
      },
      sizedImageBuilder: (config) {
        return _MarkdownImagePlaceholder(alt: config.alt);
      },
      styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
        p: theme.textTheme.bodyMedium?.copyWith(
          height: 1.55,
          color: NutriPawColors.textMainFor(brightness),
        ),
        h1: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w900,
          height: 1.18,
        ),
        h2: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w900,
          height: 1.22,
        ),
        h3: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          height: 1.25,
        ),
        strong: const TextStyle(fontWeight: FontWeight.w800),
        em: const TextStyle(fontStyle: FontStyle.italic),
        a: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
          decorationColor: theme.colorScheme.primary.withValues(alpha: 0.55),
        ),
        listBullet: theme.textTheme.bodyMedium?.copyWith(
          height: 1.45,
          color: muted,
          fontWeight: FontWeight.w800,
        ),
        code: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.10),
        ),
        codeblockDecoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(NutriPawRadius.lg),
          border: Border.all(color: border),
        ),
        blockquote: theme.textTheme.bodyMedium?.copyWith(
          color: muted,
          height: 1.5,
        ),
        blockquoteDecoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.08),
          border: Border(
            left: BorderSide(color: theme.colorScheme.primary, width: 4),
          ),
          borderRadius: BorderRadius.circular(NutriPawRadius.sm),
        ),
        horizontalRuleDecoration: BoxDecoration(
          border: Border(top: BorderSide(color: border)),
        ),
      ),
    );
  }
}

class _MarkdownImagePlaceholder extends StatelessWidget {
  const _MarkdownImagePlaceholder({this.alt});

  final String? alt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.55,
        ),
        borderRadius: BorderRadius.circular(NutriPawRadius.lg),
        border: Border.all(color: NutriPawColors.borderFor(theme.brightness)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(NutriPawSpacing.lg),
        child: Row(
          children: [
            Icon(
              Icons.image_not_supported_rounded,
              color: NutriPawColors.textMutedFor(theme.brightness),
            ),
            const SizedBox(width: NutriPawSpacing.sm),
            Expanded(
              child: Text(
                alt?.trim().isNotEmpty == true
                    ? alt!.trim()
                    : 'Markdown image omitted',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: NutriPawColors.textMutedFor(theme.brightness),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
