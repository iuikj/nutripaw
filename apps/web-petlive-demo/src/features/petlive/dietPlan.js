const DEFAULT_CAPACITY_GRAMS = 2400;

const localized = (locale, value) => value[locale] || value.en;

// 2026 demo pricing anchors. China prices use June Ministry of Agriculture
// wholesale observations plus the supplied supermarket reference ranges. US
// prices use May BLS retail observations plus the supplied supermarket ranges.
// Values are normalized to one kilogram so every recipe cost is derived from
// its actual ingredient weight instead of a decorative fixed number.
const ingredientMarketPrices = {
  chickenThigh: { cn: 26, us: 9.2 },
  pumpkin: { cn: 6, us: 4.4 },
  brownRice: { cn: 12, us: 4.2 },
  eggYolk: { cn: 18, us: 7.2 },
  turkeyBreast: { cn: 58, us: 13.2 },
  salmon: { cn: 180, us: 22 },
  quinoa: { cn: 30, us: 10 },
  rabbitLoin: { cn: 84, us: 36 },
  atlanticSalmon: { cn: 180, us: 22 },
  butternutSquash: { cn: 9, us: 5 },
  blueberry: { cn: 48, us: 11 },
  egg: { cn: 12, us: 6.4 },
  sweetPotato: { cn: 8, us: 4.2 },
};

const marketMetadata = {
  cn: {
    currency: 'CNY',
    symbol: '¥',
    label: { en: 'Mainland China', 'zh-CN': '中国大陆' },
    updatedAt: '2026.06',
    source: { en: 'MOA market monitor + common retail ranges', 'zh-CN': '农业农村部监测 + 常见零售区间' },
    sourceUrl: 'https://scs.moa.gov.cn/jcyj/202606/t20260618_6485109.htm',
  },
  us: {
    currency: 'USD',
    symbol: '$',
    label: { en: 'United States', 'zh-CN': '美国' },
    updatedAt: '2026.05',
    source: { en: 'USDA ERS / BLS + supermarket ranges', 'zh-CN': 'USDA ERS / BLS + 超市零售区间' },
    sourceUrl: 'https://www.ers.usda.gov/data-products/meat-price-spreads',
  },
};

const supplementUnitCost = {
  essential: { cn: 1.2, us: 0.35 },
  select: { cn: 1.6, us: 0.55 },
  premium: { cn: 2.4, us: 0.85 },
};

const supplementFixtures = {
  essential: {
    name: { en: 'Daily Balance 01', 'zh-CN': '每日均衡 01' },
    formula: { en: 'Calcium · taurine · mineral base', 'zh-CN': '钙磷平衡 · 牛磺酸 · 基础矿物质' },
    tone: 'oat',
  },
  select: {
    name: { en: 'Coat & Gut 02', 'zh-CN': '毛发肠胃 02' },
    formula: { en: 'Omega-3 · taurine · probiotics', 'zh-CN': 'Omega-3 · 牛磺酸 · 益生元' },
    tone: 'sage',
  },
  premium: {
    name: { en: 'Vitality Plus 03', 'zh-CN': '活力进阶 03' },
    formula: { en: 'Krill oil · CoQ10 · trace minerals', 'zh-CN': '磷虾油 · 辅酶 Q10 · 微量矿物质' },
    tone: 'terracotta',
  },
};

const ingredientNames = {
  chickenThigh: { en: 'Chicken thigh', 'zh-CN': '鸡腿肉' },
  pumpkin: { en: 'Pumpkin', 'zh-CN': '南瓜' },
  brownRice: { en: 'Brown rice', 'zh-CN': '糙米' },
  eggYolk: { en: 'Egg yolk', 'zh-CN': '蛋黄' },
  turkeyBreast: { en: 'Turkey breast', 'zh-CN': '火鸡胸肉' },
  salmon: { en: 'Salmon', 'zh-CN': '三文鱼' },
  quinoa: { en: 'Quinoa', 'zh-CN': '藜麦' },
  rabbitLoin: { en: 'Rabbit loin', 'zh-CN': '兔里脊' },
  atlanticSalmon: { en: 'Atlantic salmon', 'zh-CN': '大西洋三文鱼' },
  butternutSquash: { en: 'Butternut squash', 'zh-CN': '奶油南瓜' },
  blueberry: { en: 'Blueberry', 'zh-CN': '蓝莓' },
  egg: { en: 'Egg', 'zh-CN': '鸡蛋' },
  sweetPotato: { en: 'Sweet potato', 'zh-CN': '红薯' },
};

const recipeIngredient = (key, grams) => ({ key, name: ingredientNames[key], grams });

const planFixtures = {
  peter: {
    dailyCalories: 434,
    dailyServingGrams: 80,
    standard: 'AAFCO Adult Maintenance',
    defaultPreset: 'coat',
    tiers: {
      essential: { preparedDailyCost: { cn: 20, us: 2.8 } },
      select: { preparedDailyCost: { cn: 30, us: 4.2 } },
      premium: { preparedDailyCost: { cn: 49, us: 6.9 } },
    },
    presets: {
      digestion: {
        planName: { en: 'Digestive Support Plan', 'zh-CN': '温和消化计划' },
        goal: { en: 'Comfortable digestion and regular stools', 'zh-CN': '温和消化与规律排便' },
        supportLabel: { en: 'Digestive comfort', 'zh-CN': '肠胃舒适' },
        recommendation: {
          en: 'A simple protein-and-fiber combination keeps the first transition easy to observe. Pumpkin and measured starch support regular stools without making the bowl too rich.',
          'zh-CN': '采用单一主蛋白搭配南瓜与适量易消化碳水，减少初次换食的负担，也便于观察便便与食欲变化。',
        },
        caution: {
          en: 'Transition over 7 days. Pause the change and contact a veterinarian if vomiting, diarrhea or appetite loss continues.',
          'zh-CN': '建议用 7 天逐步换食；如持续呕吐、腹泻或食欲下降，请暂停换食并咨询兽医。',
        },
        supplementName: { en: 'Digestive Balance 01', 'zh-CN': '肠胃均衡 01' },
        supplementFormula: { en: 'Taurine · prebiotics · calcium balance', 'zh-CN': '牛磺酸 · 益生元 · 钙磷平衡' },
        tiers: {
          essential: [recipeIngredient('chickenThigh', 36), recipeIngredient('pumpkin', 22), recipeIngredient('brownRice', 14), recipeIngredient('eggYolk', 8)],
          select: [recipeIngredient('turkeyBreast', 34), recipeIngredient('pumpkin', 22), recipeIngredient('sweetPotato', 16), recipeIngredient('egg', 8)],
          premium: [recipeIngredient('rabbitLoin', 32), recipeIngredient('butternutSquash', 20), recipeIngredient('quinoa', 18), recipeIngredient('egg', 10)],
        },
      },
      weight: {
        planName: { en: 'Lean Body Plan', 'zh-CN': '轻盈体态计划' },
        goal: { en: 'Steady weight and satisfying portions', 'zh-CN': '稳定体重与保持饱腹' },
        supportLabel: { en: 'Weight care', 'zh-CN': '体态管理' },
        recommendation: {
          en: 'Lean animal protein keeps the portion satisfying while pumpkin and whole grains add measured fiber. The daily serving stays fixed so weight trends remain easy to track.',
          'zh-CN': '以偏瘦动物蛋白维持饱腹感，搭配南瓜和全谷物补充适量纤维；每日定量喂食，便于持续观察体重趋势。',
        },
        caution: {
          en: 'Weigh the daily portion before serving and review body weight every 2 weeks. Adjust only after a stable trend is visible.',
          'zh-CN': '每日按克数称量，并每 2 周记录一次体重；确认趋势后再调整份量，避免频繁增减。',
        },
        supplementName: { en: 'Lean Support 02', 'zh-CN': '轻盈支持 02' },
        supplementFormula: { en: 'L-carnitine · taurine · mineral base', 'zh-CN': '左旋肉碱 · 牛磺酸 · 基础矿物质' },
        tiers: {
          essential: [recipeIngredient('turkeyBreast', 40), recipeIngredient('pumpkin', 18), recipeIngredient('brownRice', 14), recipeIngredient('eggYolk', 8)],
          select: [recipeIngredient('chickenThigh', 36), recipeIngredient('salmon', 18), recipeIngredient('pumpkin', 18), recipeIngredient('quinoa', 8)],
          premium: [recipeIngredient('rabbitLoin', 34), recipeIngredient('atlanticSalmon', 18), recipeIngredient('butternutSquash', 20), recipeIngredient('blueberry', 8)],
        },
      },
      coat: {
        planName: { en: 'Coat Support Plan', 'zh-CN': '皮毛支持计划' },
        goal: { en: 'Healthy skin and a glossy coat', 'zh-CN': '皮肤健康与毛发亮泽' },
        supportLabel: { en: 'Skin & coat', 'zh-CN': '皮肤毛发' },
        recommendation: {
          en: 'For an adult long-haired cat with a stable weight trend, the plan pairs high-quality animal protein with salmon-derived Omega-3 to support the skin barrier and coat condition.',
          'zh-CN': '近期体重趋势平稳，结合成年长毛猫的日常需要，建议维持高质量动物蛋白，并加入三文鱼来源的 Omega-3 支持皮肤屏障与毛发状态。',
        },
        caution: {
          en: 'Brush regularly and note any new redness, dandruff or excessive shedding. Persistent skin changes should be checked by a veterinarian.',
          'zh-CN': '配合规律梳毛，并留意新出现的泛红、皮屑或异常掉毛；如持续加重，请及时咨询兽医。',
        },
        supplementName: { en: 'Coat Support 02', 'zh-CN': '皮毛支持 02' },
        supplementFormula: { en: 'Omega-3 · taurine · zinc', 'zh-CN': 'Omega-3 · 牛磺酸 · 锌' },
        tiers: {
          essential: [recipeIngredient('chickenThigh', 38), recipeIngredient('pumpkin', 18), recipeIngredient('brownRice', 16), recipeIngredient('eggYolk', 8)],
          select: [recipeIngredient('turkeyBreast', 35), recipeIngredient('salmon', 20), recipeIngredient('pumpkin', 15), recipeIngredient('quinoa', 10)],
          premium: [recipeIngredient('rabbitLoin', 34), recipeIngredient('atlanticSalmon', 24), recipeIngredient('butternutSquash', 14), recipeIngredient('blueberry', 8)],
        },
      },
      hydration: {
        planName: { en: 'Daily Hydration Plan', 'zh-CN': '日常补水计划' },
        goal: { en: 'Higher meal moisture and steady hydration', 'zh-CN': '提升餐食含水与稳定补水' },
        supportLabel: { en: 'Hydration', 'zh-CN': '日常补水' },
        recommendation: {
          en: 'Moisture-rich squash and sweet potato are paired with familiar animal protein to increase water intake through meals while keeping the recipe easy to portion.',
          'zh-CN': '以含水较高的南瓜和薯类搭配熟悉的动物蛋白，在不明显增加份量的前提下，从每日餐食中补充更多水分。',
        },
        caution: {
          en: 'Keep fresh drinking water available and watch litter-box frequency. Sudden thirst or urinary changes need veterinary advice.',
          'zh-CN': '仍需全天提供清洁饮水，并留意饮水量和排尿频率；如突然明显增加或排尿异常，请咨询兽医。',
        },
        supplementName: { en: 'Hydration Support 03', 'zh-CN': '补水支持 03' },
        supplementFormula: { en: 'Potassium · taurine · trace minerals', 'zh-CN': '钾 · 牛磺酸 · 微量矿物质' },
        tiers: {
          essential: [recipeIngredient('chickenThigh', 32), recipeIngredient('pumpkin', 24), recipeIngredient('sweetPotato', 16), recipeIngredient('egg', 8)],
          select: [recipeIngredient('salmon', 28), recipeIngredient('turkeyBreast', 28), recipeIngredient('butternutSquash', 16), recipeIngredient('quinoa', 8)],
          premium: [recipeIngredient('atlanticSalmon', 30), recipeIngredient('rabbitLoin', 24), recipeIngredient('butternutSquash', 18), recipeIngredient('blueberry', 8)],
        },
      },
    },
  },
  xiaojimao: {
    dailyCalories: 1066,
    dailyServingGrams: 340,
    standard: 'AAFCO Adult Maintenance',
    defaultPreset: 'weight',
    tiers: {
      essential: { preparedDailyCost: { cn: 42, us: 5.9 } },
      select: { preparedDailyCost: { cn: 60, us: 8.4 } },
      premium: { preparedDailyCost: { cn: 90, us: 12.6 } },
    },
    presets: {
      digestion: {
        planName: { en: 'Digestive Support Plan', 'zh-CN': '温和消化计划' },
        goal: { en: 'Comfortable digestion and regular stools', 'zh-CN': '温和消化与规律排便' },
        supportLabel: { en: 'Digestive comfort', 'zh-CN': '肠胃舒适' },
        recommendation: {
          en: 'A moderate-fat protein base with pumpkin and easy-to-digest carbohydrates keeps the bowl familiar and makes stool changes easier to monitor during transition.',
          'zh-CN': '选择脂肪适中的动物蛋白，搭配南瓜和易消化碳水，换食过程更温和，也便于观察大型犬的排便变化。',
        },
        caution: {
          en: 'Transition over 7 days and divide the daily serving into at least 2 meals. Persistent bloating, vomiting or diarrhea needs veterinary care.',
          'zh-CN': '建议用 7 天逐步换食，并将每日份量分成至少 2 餐；如持续腹胀、呕吐或腹泻，请咨询兽医。',
        },
        supplementName: { en: 'Digestive Balance 01', 'zh-CN': '肠胃均衡 01' },
        supplementFormula: { en: 'Prebiotics · mineral base · calcium balance', 'zh-CN': '益生元 · 基础矿物质 · 钙磷平衡' },
        tiers: {
          essential: [recipeIngredient('chickenThigh', 150), recipeIngredient('pumpkin', 90), recipeIngredient('brownRice', 65), recipeIngredient('egg', 35)],
          select: [recipeIngredient('turkeyBreast', 145), recipeIngredient('pumpkin', 90), recipeIngredient('sweetPotato', 70), recipeIngredient('egg', 35)],
          premium: [recipeIngredient('rabbitLoin', 135), recipeIngredient('butternutSquash', 85), recipeIngredient('quinoa', 75), recipeIngredient('egg', 45)],
        },
      },
      weight: {
        planName: { en: 'Lean Body Plan', 'zh-CN': '轻盈体态计划' },
        goal: { en: 'Steady weight and active-day recovery', 'zh-CN': '稳定体重与活动后恢复' },
        supportLabel: { en: 'Weight care', 'zh-CN': '体态管理' },
        recommendation: {
          en: 'The current serving favors lean animal protein and measured fiber to maintain fullness without concentrating calories. Fixed portions make fortnightly weight trends easier to compare.',
          'zh-CN': '当前份量以偏瘦动物蛋白为主，并加入适量纤维增加饱腹感；固定每日克数，方便每两周对比体重和体态变化。',
        },
        caution: {
          en: 'Measure treats as part of the daily intake and record weight every 2 weeks. Reduce activity intensity if recovery becomes slower than usual.',
          'zh-CN': '零食也应计入每日总量，并每 2 周记录体重；如活动后恢复明显变慢，请先降低运动强度。',
        },
        supplementName: { en: 'Lean Support 02', 'zh-CN': '轻盈支持 02' },
        supplementFormula: { en: 'L-carnitine · CoQ10 · mineral base', 'zh-CN': '左旋肉碱 · 辅酶 Q10 · 基础矿物质' },
        tiers: {
          essential: [recipeIngredient('turkeyBreast', 170), recipeIngredient('pumpkin', 70), recipeIngredient('brownRice', 65), recipeIngredient('egg', 35)],
          select: [recipeIngredient('chickenThigh', 155), recipeIngredient('salmon', 75), recipeIngredient('pumpkin', 75), recipeIngredient('quinoa', 35)],
          premium: [recipeIngredient('rabbitLoin', 145), recipeIngredient('atlanticSalmon', 75), recipeIngredient('butternutSquash', 85), recipeIngredient('blueberry', 35)],
        },
      },
      coat: {
        planName: { en: 'Coat Support Plan', 'zh-CN': '皮毛支持计划' },
        goal: { en: 'Healthy skin and a glossy coat', 'zh-CN': '皮肤健康与毛发亮泽' },
        supportLabel: { en: 'Skin & coat', 'zh-CN': '皮肤毛发' },
        recommendation: {
          en: 'High-quality animal protein supports coat renewal while salmon-derived Omega-3 supplies essential fatty acids for the skin barrier after active days.',
          'zh-CN': '高质量动物蛋白帮助维持毛发生长，三文鱼来源的 Omega-3 补充必需脂肪酸，适合活动量较高时的日常皮肤毛发支持。',
        },
        caution: {
          en: 'Check paws, ears and skin weekly. New redness, odor or persistent scratching should be assessed by a veterinarian.',
          'zh-CN': '建议每周检查脚掌、耳部和皮肤；如出现持续抓挠、泛红或异味，请咨询兽医。',
        },
        supplementName: { en: 'Coat Support 02', 'zh-CN': '皮毛支持 02' },
        supplementFormula: { en: 'Omega-3 · zinc · vitamin E', 'zh-CN': 'Omega-3 · 锌 · 维生素 E' },
        tiers: {
          essential: [recipeIngredient('chickenThigh', 145), recipeIngredient('egg', 70), recipeIngredient('brownRice', 85), recipeIngredient('blueberry', 40)],
          select: [recipeIngredient('turkeyBreast', 145), recipeIngredient('salmon', 100), recipeIngredient('pumpkin', 55), recipeIngredient('quinoa', 40)],
          premium: [recipeIngredient('rabbitLoin', 130), recipeIngredient('atlanticSalmon', 115), recipeIngredient('sweetPotato', 60), recipeIngredient('blueberry', 35)],
        },
      },
      hydration: {
        planName: { en: 'Daily Hydration Plan', 'zh-CN': '日常补水计划' },
        goal: { en: 'Higher meal moisture and steady hydration', 'zh-CN': '提升餐食含水与稳定补水' },
        supportLabel: { en: 'Hydration', 'zh-CN': '日常补水' },
        recommendation: {
          en: 'Moisture-rich vegetables increase water intake through meals, while the protein portion remains adequate for an active adult dog.',
          'zh-CN': '通过含水较高的蔬菜增加餐食水分，同时保留足量动物蛋白，更适合活动后的日常补水与恢复。',
        },
        caution: {
          en: 'Offer water before and after activity and watch drinking and urination patterns. Sudden changes need veterinary advice.',
          'zh-CN': '活动前后都应提供清洁饮水，并留意饮水与排尿变化；如突然明显增多或减少，请咨询兽医。',
        },
        supplementName: { en: 'Hydration Support 03', 'zh-CN': '补水支持 03' },
        supplementFormula: { en: 'Potassium · CoQ10 · trace minerals', 'zh-CN': '钾 · 辅酶 Q10 · 微量矿物质' },
        tiers: {
          essential: [recipeIngredient('chickenThigh', 135), recipeIngredient('pumpkin', 100), recipeIngredient('sweetPotato', 70), recipeIngredient('egg', 35)],
          select: [recipeIngredient('salmon', 120), recipeIngredient('turkeyBreast', 120), recipeIngredient('butternutSquash', 70), recipeIngredient('quinoa', 30)],
          premium: [recipeIngredient('atlanticSalmon', 130), recipeIngredient('rabbitLoin', 100), recipeIngredient('butternutSquash', 75), recipeIngredient('blueberry', 35)],
        },
      },
    },
  },
};

export function calculateCoverageDays(capacityGrams, dailyServingGrams) {
  const capacity = Number(capacityGrams);
  const serving = Number(dailyServingGrams);
  if (!Number.isFinite(capacity) || !Number.isFinite(serving) || capacity <= 0 || serving <= 0) return 0;
  return Math.max(1, Math.floor(capacity / serving));
}

const roundMoney = (value) => Math.round(value * 100) / 100;

const formatMoney = (value, market) => {
  const { symbol } = marketMetadata[market];
  const digits = value >= 10 ? 1 : 2;
  return `${symbol}${value.toFixed(digits).replace(/\.00$/, '').replace(/(\.\d)0$/, '$1')}`;
};

function createMarketEstimate({ ingredients, dailyServingGrams, locale, tier, market, preparedDailyCost }) {
  const scale = Math.max(1, dailyServingGrams / 170);
  const supplementCost = roundMoney(supplementUnitCost[tier][market] * scale);
  const breakdown = ingredients.map((ingredient) => {
    const unitPrice = ingredientMarketPrices[ingredient.key][market];
    const dailyCost = roundMoney((ingredient.grams / 1000) * unitPrice);
    return {
      key: ingredient.key,
      name: localized(locale, ingredient.name),
      dailyGrams: ingredient.grams,
      unitPrice,
      unitPriceLabel: formatMoney(unitPrice / 2, market),
      dailyCost,
      dailyCostLabel: formatMoney(dailyCost, market),
    };
  });
  const ingredientCost = roundMoney(breakdown.reduce((total, ingredient) => total + ingredient.dailyCost, 0));
  const dailyCost = roundMoney(ingredientCost + supplementCost);
  const monthlyCost = roundMoney(dailyCost * 30);
  const savingsPercent = Math.max(0, Math.round((1 - dailyCost / preparedDailyCost) * 100));
  const metadata = marketMetadata[market];
  return {
    market,
    currency: metadata.currency,
    label: localized(locale, metadata.label),
    updatedAt: metadata.updatedAt,
    source: localized(locale, metadata.source),
    sourceUrl: metadata.sourceUrl,
    ingredientCost,
    supplementCost,
    dailyCost,
    dailyCostLabel: formatMoney(dailyCost, market),
    monthlyCost,
    monthlyCostLabel: formatMoney(monthlyCost, market),
    preparedDailyCost,
    preparedDailyCostLabel: formatMoney(preparedDailyCost, market),
    savingsPercent,
    breakdown,
  };
}

const focusPresetMap = {
  dietFocusDigestion: 'digestion',
  dietFocusWeight: 'weight',
  dietFocusCoat: 'coat',
  dietFocusHydration: 'hydration',
};

const goalPresetPatterns = [
  ['digestion', /消化|肠胃|软便|腹泻|digestion|stomach|stool/i],
  ['weight', /体重|体态|减重|控重|weight|lean/i],
  ['coat', /皮肤|毛发|掉毛|亮毛|coat|skin|fur/i],
  ['hydration', /补水|饮水|泌尿|排尿|hydration|water|urinary/i],
];

export function resolveDietPreset({ petId = 'peter', selectedTags = [], goal = '' } = {}) {
  const fixture = planFixtures[petId] || planFixtures[peterFallbackId()];
  const selectedPreset = selectedTags.map((tag) => focusPresetMap[tag]).find(Boolean);
  if (selectedPreset && fixture.presets[selectedPreset]) return selectedPreset;

  const normalizedGoal = String(goal || '').trim();
  const matchedPreset = goalPresetPatterns.find(([, pattern]) => pattern.test(normalizedGoal))?.[0];
  return matchedPreset && fixture.presets[matchedPreset] ? matchedPreset : fixture.defaultPreset;
}

export function createDietPlanResult({ pet, device, locale = 'en', tier = 'select', presetId }) {
  const fixture = planFixtures[pet.id] || planFixtures[peterFallbackId()];
  const activeTier = fixture.tiers[tier] ? tier : 'select';
  const activePresetId = fixture.presets[presetId] ? presetId : fixture.defaultPreset;
  const preset = fixture.presets[activePresetId];
  const tierFixture = fixture.tiers[activeTier];
  const ingredients = preset.tiers[activeTier] || preset.tiers.select;
  const capacityGrams = Number(device?.usableCapacityGrams) || DEFAULT_CAPACITY_GRAMS;
  const coverageDays = calculateCoverageDays(capacityGrams, fixture.dailyServingGrams);
  const batchGrams = fixture.dailyServingGrams * coverageDays;
  const markets = Object.fromEntries(['cn', 'us'].map((market) => [market, createMarketEstimate({
    ingredients,
    dailyServingGrams: fixture.dailyServingGrams,
    locale,
    market,
    preparedDailyCost: tierFixture.preparedDailyCost[market],
    tier: activeTier,
  })]));
  const activeMarket = locale === 'zh-CN' ? 'cn' : 'us';
  const supplement = supplementFixtures[activeTier] || supplementFixtures.select;

  return {
    petId: pet.id,
    petName: pet.name,
    species: pet.species,
    breed: pet.breed,
    weight: pet.weight,
    tier: activeTier,
    presetId: activePresetId,
    planName: localized(locale, preset.planName),
    supportLabel: localized(locale, preset.supportLabel),
    recommendation: localized(locale, preset.recommendation),
    caution: localized(locale, preset.caution),
    standard: fixture.standard,
    goal: localized(locale, preset.goal),
    dailyCalories: fixture.dailyCalories,
    dailyServingGrams: fixture.dailyServingGrams,
    dailyCost: markets[activeMarket].dailyCostLabel,
    markets,
    supplement: {
      name: localized(locale, preset.supplementName || supplement.name),
      formula: localized(locale, preset.supplementFormula || supplement.formula),
      tone: supplement.tone,
    },
    deviceId: device?.id || 'freshcook-01',
    deviceName: device?.name || 'PetLive FreshCook 01',
    usableCapacityGrams: capacityGrams,
    coverageDays,
    batchGrams,
    ingredients: ingredients.map((ingredient) => ({
      key: ingredient.key,
      name: localized(locale, ingredient.name),
      dailyGrams: ingredient.grams,
      purchaseGrams: ingredient.grams * coverageDays,
    })),
  };
}

function peterFallbackId() {
  return 'peter';
}

export function createDietRunInput({ pet, device, locale = 'en', goal = '', selectedTags = [] }) {
  const presetId = resolveDietPreset({ petId: pet.id, selectedTags, goal });
  const result = createDietPlanResult({ pet, device, locale, presetId });
  const requirement = String(goal || '').trim() || result.goal;
  return {
    id: `${pet.id}-preview`,
    petId: pet.id,
    petName: pet.name,
    species: pet.species,
    breed: pet.breed,
    weight: pet.weight,
    locale,
    requirement,
    presetId,
    selectedTags: [...selectedTags],
    deviceId: result.deviceId,
    deviceName: result.deviceName,
    usableCapacityGrams: result.usableCapacityGrams,
    pet: { ...pet },
    device: device ? { ...device } : null,
    result,
  };
}

const previewText = {
  en: {
    steps: [
      ['Profile & nutrition basis', 'Checking breed, life stage, weight and health context'],
      ['Four-week meal structure', 'Balancing portions, ingredients and weekly variety'],
      ['Purchase & device summary', 'Converting the plan into a capacity-aware shopping list'],
    ],
    logs: [
      'Pet profile and recent health signals loaded',
      'AAFCO adult-maintenance target selected',
      'Daily energy and serving range calculated',
      'Week 1 adaptation meals drafted',
      'Week 2 ingredient variety checked',
      'Week 3 micronutrient balance verified',
      'Week 4 transition guidance prepared',
      'FreshCook usable capacity applied',
      'Purchase receipt and final plan assembled',
    ],
    weekLabels: ['Adaptation', 'Nutrition', 'Variety', 'Consolidate'],
  },
  'zh-CN': {
    steps: [
      ['档案与营养依据', '核对品种、生命阶段、体重与健康信息'],
      ['四周餐单结构', '平衡份量、食材组合与每周变化'],
      ['采购与设备摘要', '把餐单换算成匹配设备容量的采购清单'],
    ],
    logs: [
      '已读取宠物档案与近期健康信号',
      '已选择 AAFCO 成年维持营养目标',
      '已计算每日能量与建议份量',
      '第 1 周适应期餐单已生成',
      '第 2 周食材多样性已检查',
      '第 3 周微量营养平衡已验证',
      '第 4 周巩固与过渡建议已准备',
      '已纳入 FreshCook 可用容量',
      '采购小票与最终计划已汇总',
    ],
    weekLabels: ['基础适应期', '营养强化期', '多样化拓展', '巩固优化期'],
  },
};

export function createPreviewFrames({ locale = 'en', pet, plan, requirement = '' } = {}) {
  const copy = previewText[locale] || previewText.en;
  const petName = pet?.name || plan?.petName || (locale === 'zh-CN' ? '当前宠物' : 'the selected pet');
  const frozenRequirement = String(requirement || plan?.goal || '').trim();
  const logs = [...copy.logs];
  logs[0] = locale === 'zh-CN'
    ? `已读取 ${petName} 的 ${pet?.breed || plan?.breed || ''} 档案与近期健康信号`
    : `${petName}’s ${pet?.breed || plan?.breed || ''} profile and recent health signals loaded`;
  logs[1] = locale === 'zh-CN'
    ? `已锁定需求“${frozenRequirement}”与 AAFCO 成年维持目标`
    : `Requirement “${frozenRequirement}” and the AAFCO target frozen`;
  const progressValues = [8, 18, 31, 43, 55, 67, 78, 90, 100];
  return progressValues.map((progress, index) => ({
    id: `preview-${pet?.id || plan?.petId || 'default'}-${index + 1}`,
    delay: 300 + index * 520,
    progress,
    stepIndex: progress < 35 ? 0 : progress < 82 ? 1 : 2,
    log: logs[index],
    steps: copy.steps.map(([title, description]) => ({ title, description })),
    weeks: copy.weekLabels.map((label, weekIndex) => ({
      id: weekIndex + 1,
      label,
      status: progress >= 78
        ? 'completed'
        : progress >= 40 + weekIndex * 10
          ? 'running'
          : 'pending',
    })),
    completed: progress === 100,
  }));
}
