import type {
  ApiResponse,
  CreateIngredientRequest,
  Ingredient,
  IngredientCategoryItem,
  IngredientListParams,
  IngredientListResponse,
  ResolveIconsResponse,
  UpdateIngredientRequest,
} from '../../api/types';
import { mockIngredientCategories, mockIngredients } from '../data/ingredients';
import { delay, generateId, mockResponse } from '../utils';

const ingredients: Ingredient[] = JSON.parse(JSON.stringify(mockIngredients));

function matchesScope(ingredient: Ingredient, scope?: string): boolean {
  if (!scope || scope === 'all') {
    return true;
  }
  return scope === 'system' ? ingredient.is_system : !ingredient.is_system;
}

function matchesKeyword(ingredient: Ingredient, keyword?: string): boolean {
  const query = keyword?.trim().toLowerCase();
  if (!query) {
    return true;
  }
  return [ingredient.name, ingredient.category, ingredient.sub_category, ingredient.note]
    .filter(Boolean)
    .some((value) => String(value).toLowerCase().includes(query));
}

function hasNutritionData(data: CreateIngredientRequest): boolean {
  return [
    data.calories,
    data.carbohydrates,
    data.protein,
    data.fat,
    data.dietary_fiber,
    data.water,
    data.calcium,
    data.phosphorus,
    data.iron,
    data.zinc,
    data.sodium,
    data.potassium,
    data.magnesium,
    data.copper,
    data.manganese,
    data.iodine,
    data.selenium,
    data.vitamin_a,
    data.vitamin_d,
    data.vitamin_e,
    data.vitamin_b1,
    data.epa,
    data.dha,
    data.epa_dha,
    data.choline,
    data.taurine,
    data.cholesterol,
    data.bone_content,
  ].some((value) => value != null);
}

function categoriesFromIngredients(): IngredientCategoryItem[] {
  const counts = new Map<string, IngredientCategoryItem>();
  for (const item of [...mockIngredientCategories, ...ingredients]) {
    const category = 'category' in item ? item.category : '';
    const subCategory = 'sub_category' in item ? item.sub_category : '';
    if (!category || !subCategory) {
      continue;
    }
    const key = `${category}\u0000${subCategory}`;
    const current = counts.get(key);
    if (current) {
      current.count += 'count' in item ? item.count : 1;
    } else {
      counts.set(key, {
        category,
        sub_category: subCategory,
        count: 'count' in item ? item.count : 1,
      });
    }
  }
  return Array.from(counts.values());
}

function ingredientFromDraft(
  data: CreateIngredientRequest,
  previous?: Ingredient,
): Ingredient {
  const now = new Date().toISOString();
  return {
    ...previous,
    ...data,
    id: previous?.id ?? generateId(),
    name: data.name,
    category: data.category,
    sub_category: data.sub_category,
    note: data.note ?? null,
    has_nutrition_data: data.has_nutrition_data ?? hasNutritionData(data),
    user_id: 'mock-user-001',
    is_system: false,
    icon_key: data.icon_key ?? previous?.icon_key ?? null,
    created_at: previous?.created_at ?? now,
    updated_at: now,
  };
}

export const mockIngredientsApi = {
  async getIngredients(
    params: IngredientListParams = {},
  ): Promise<ApiResponse<IngredientListResponse>> {
    await delay(80);
    const filtered = ingredients.filter((ingredient) => {
      return (
        matchesKeyword(ingredient, params.keyword) &&
        matchesScope(ingredient, params.scope) &&
        (!params.category || ingredient.category === params.category) &&
        (!params.sub_category ||
          ingredient.sub_category === params.sub_category)
      );
    });
    const offset = params.offset ?? 0;
    const limit = params.limit ?? 50;
    return mockResponse({
      total: filtered.length,
      limit,
      offset,
      items: filtered.slice(offset, offset + limit),
    });
  },

  async getIngredientCategories(): Promise<ApiResponse<IngredientCategoryItem[]>> {
    await delay(80);
    return mockResponse(categoriesFromIngredients());
  },

  async getIngredient(id: string): Promise<ApiResponse<Ingredient>> {
    await delay(80);
    const ingredient = ingredients.find((item) => item.id === id);
    return ingredient
      ? mockResponse(ingredient)
      : mockResponse(null as unknown as Ingredient, 404, '食材不存在');
  },

  async createIngredient(
    data: CreateIngredientRequest,
  ): Promise<ApiResponse<Ingredient>> {
    await delay(80);
    const ingredient = ingredientFromDraft(data);
    ingredients.unshift(ingredient);
    return mockResponse(ingredient);
  },

  async updateIngredient(
    id: string,
    data: UpdateIngredientRequest,
  ): Promise<ApiResponse<Ingredient>> {
    await delay(80);
    const index = ingredients.findIndex((item) => item.id === id);
    if (index === -1 || ingredients[index].is_system) {
      return mockResponse(null as unknown as Ingredient, 404, '食材不存在');
    }
    const next = ingredientFromDraft(
      {
        name: data.name ?? ingredients[index].name,
        category: data.category ?? ingredients[index].category,
        sub_category: data.sub_category ?? ingredients[index].sub_category,
        note: data.note ?? ingredients[index].note,
        icon_key: data.icon_key ?? ingredients[index].icon_key,
        ...data,
      },
      ingredients[index],
    );
    ingredients[index] = next;
    return mockResponse(next);
  },

  async deleteIngredient(id: string): Promise<ApiResponse<{ id: string }>> {
    await delay(80);
    const index = ingredients.findIndex((item) => item.id === id);
    if (index === -1 || ingredients[index].is_system) {
      return mockResponse({ id }, 404, '食材不存在');
    }
    ingredients.splice(index, 1);
    return mockResponse({ id });
  },

  async resolveIcons(names: string[]): Promise<ApiResponse<ResolveIconsResponse>> {
    await delay(80);
    return mockResponse(
      Object.fromEntries(
        names.map((name) => {
          const ingredient = ingredients.find((item) => item.name === name);
          return [
            name,
            ingredient
              ? {
                  icon_key: ingredient.icon_key ?? null,
                  image_url: ingredient.image_url ?? null,
                }
              : null,
          ];
        }),
      ),
    );
  },
};
