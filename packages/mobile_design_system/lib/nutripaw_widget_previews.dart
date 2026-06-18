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

@Preview(
  name: 'Field Stack',
  group: 'NutriPaw Primitives',
  size: Size(390, 360),
  theme: nutriPreviewTheme,
  wrapper: nutriPreviewWrapper,
)
Widget nutriFieldStackPreview() {
  return const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NutriTextField(
        label: 'Pet name',
        hintText: 'Momo',
        prefixIcon: Icon(Icons.pets_rounded),
        helperText: 'Field wrappers own labels, icons, and helper text.',
      ),
      SizedBox(height: NutriPawSpacing.md),
      NutriTextarea(
        label: 'Notes',
        hintText: 'Appetite, energy, or feeding context',
      ),
      SizedBox(height: NutriPawSpacing.md),
      NutriOtpField(
        length: 6,
        label: 'Verification code',
        helperText: 'Paste or type a 6 digit code.',
      ),
    ],
  );
}

@Preview(
  name: 'Product Cards',
  group: 'NutriPaw Components',
  size: Size(390, 520),
  theme: nutriPreviewTheme,
  wrapper: nutriPreviewWrapper,
)
Widget nutriProductCardsPreview() {
  return const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: NutriMetricCard(
              label: 'Calories',
              value: '428',
              icon: Icons.local_fire_department_rounded,
              progress: 0.72,
            ),
          ),
          SizedBox(width: NutriPawSpacing.sm),
          Expanded(
            child: NutriMetricCard(
              label: 'Protein',
              value: '26g',
              icon: Icons.fitness_center_rounded,
              progress: 0.54,
            ),
          ),
        ],
      ),
      SizedBox(height: NutriPawSpacing.md),
      NutriPetCard(
        pet: NutriPetOption(
          id: 'momo',
          name: 'Momo',
          subtitle: 'Adult corgi - current plan active',
        ),
        isSelected: true,
      ),
      SizedBox(height: NutriPawSpacing.md),
      NutriMealCard(
        title: 'Chicken rice bowl',
        mealType: 'Dinner',
        calories: '428 kcal',
        completed: true,
      ),
      SizedBox(height: NutriPawSpacing.md),
      NutriIngredientCard(
        name: 'Chicken breast',
        category: 'Protein',
        subtitle: 'Lean protein ingredient',
      ),
    ],
  );
}

@Preview(
  name: 'Loading States',
  group: 'NutriPaw Components',
  size: Size(390, 260),
  theme: nutriPreviewTheme,
  wrapper: nutriPreviewWrapper,
)
Widget nutriLoadingStatesPreview() {
  return const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NutriAvatarRowSkeleton(),
      SizedBox(height: NutriPawSpacing.lg),
      NutriSkeletonText(lines: 3),
      SizedBox(height: NutriPawSpacing.lg),
      Center(child: NutriLoadingSpinner(label: 'Preparing preview')),
    ],
  );
}

@Preview(
  name: 'Markdown Surface',
  group: 'NutriPaw Components',
  size: Size(390, 260),
  theme: nutriPreviewTheme,
  wrapper: nutriPreviewWrapper,
)
Widget nutriMarkdownPreview() {
  return const NutriMarkdown(
    data: '''
## Weekly plan note

Momo needs **gentle protein** with steady fiber.

- Keep chicken portions moderate
- Add `pumpkin` when appetite is low
''',
  );
}
