import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_api/mobile_api.dart';

void main() {
  test('parses ingredient page with full nutrition fields', () {
    final page = IngredientPage.fromJson(const {
      'total': 42,
      'limit': 30,
      'offset': 0,
      'items': [
        {
          'id': 'ing-1',
          'name': 'Salmon',
          'category': 'Protein',
          'sub_category': 'Fish',
          'has_nutrition_data': true,
          'is_system': false,
          'icon_key': 'emoji:fish',
          'calories': 208,
          'protein': 20,
          'fat': 13,
          'carbohydrates': 0,
          'calcium': 12,
          'epa_dha': 1.5,
        },
      ],
    });

    expect(page.total, 42);
    expect(page.limit, 30);
    expect(page.offset, 0);
    expect(page.items.single.name, 'Salmon');
    expect(page.items.single.isSystem, isFalse);
    expect(page.items.single.iconKey, 'emoji:fish');
    expect(page.items.single.calcium, 12);
    expect(page.items.single.epaDha, 1.5);
  });

  test('parses category aggregation items', () {
    final item = IngredientCategoryItem.fromJson(const {
      'category': 'Protein',
      'sub_category': 'Fish',
      'count': 8,
    });

    expect(item.category, 'Protein');
    expect(item.subCategory, 'Fish');
    expect(item.count, 8);
  });

  test('serializes full ingredient draft payload', () {
    final json = const IngredientDraft(
      name: 'Goat yogurt',
      category: 'Supplement',
      subCategory: 'Probiotic',
      note: 'small amount',
      hasNutritionData: true,
      iconKey: 'emoji:milk',
      calories: 69,
      protein: 3.6,
      fat: 4.1,
      carbohydrates: 4.5,
      calcium: 120,
      vitaminD: 0.2,
      epaDha: 0,
    ).toJson();

    expect(json['name'], 'Goat yogurt');
    expect(json['sub_category'], 'Probiotic');
    expect(json['has_nutrition_data'], isTrue);
    expect(json['icon_key'], 'emoji:milk');
    expect(json['calories'], 69);
    expect(json['calcium'], 120);
    expect(json['vitamin_d'], 0.2);
    expect(json['epa_dha'], 0);
  });

  test('serializes pet and profile drafts for secondary flows', () {
    final petJson = const PetDraft(
      name: 'Baozi',
      type: 'dog',
      breed: 'Corgi',
      age: 18,
      weight: 10.5,
      gender: 'female',
      healthStatus: 'joint support',
      specialRequirements: 'Avoid beef',
      allergens: ['beef'],
      healthIssues: ['joints'],
    ).toJson();

    expect(petJson['name'], 'Baozi');
    expect(petJson['type'], 'dog');
    expect(petJson['weight'], 10.5);
    expect(petJson['health_status'], 'joint support');
    expect(petJson['special_requirements'], 'Avoid beef');
    expect(petJson['allergens'], ['beef']);

    final profileJson = const ProfileDraft(
      nickname: 'Luna',
      phone: '13800000000',
    ).toJson();

    expect(profileJson['nickname'], 'Luna');
    expect(profileJson['phone'], '13800000000');
  });

  test('infers supported avatar upload content types', () {
    expect(
      const AvatarUploadFile(
        path: '/tmp/avatar',
        fileName: 'avatar.jpg',
      ).resolvedContentType,
      'image/jpeg',
    );
    expect(
      const AvatarUploadFile(
        path: '/tmp/avatar',
        fileName: 'avatar.png',
        contentType: 'IMAGE/PNG',
      ).resolvedContentType,
      'image/png',
    );
    expect(
      const AvatarUploadFile(
        path: '/tmp/avatar',
        fileName: 'avatar.gif',
      ).resolvedContentType,
      isNull,
    );
  });
}
