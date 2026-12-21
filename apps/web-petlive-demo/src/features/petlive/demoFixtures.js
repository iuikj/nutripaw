import { petCharacterPoseSets } from './characterAssets.js';
import { preparedPetPortraits } from './preparedPhotos.js';

export const PETLIVE_STATE_VERSION = 4;

export const createPetLiveFixture = () => ({
  version: PETLIVE_STATE_VERSION,
  selectedPetId: 'peter',
  pets: [
    {
      id: 'peter',
      name: 'Peter',
      species: 'cat',
      breed: 'Ragdoll',
      sex: 'male',
      birthDate: '2023-01-12',
      ageMonths: 42,
      weight: 5.8,
      profileWeight: 5.8,
      personality: ['gentle', 'curious'],
      photo: preparedPetPortraits.peter,
      poseSets: petCharacterPoseSets.peter,
      selectedPoseSetId: 'peter-natural',
      mealProgress: 2,
      mealGoal: 3,
      healthSummary: 'water-and-meal',
    },
    {
      id: 'xiaojimao',
      name: '小鸡毛',
      species: 'dog',
      breed: 'Golden Retriever',
      sex: 'male',
      birthDate: '2023-07-12',
      ageMonths: 36,
      weight: 28.5,
      profileWeight: 28.5,
      personality: ['sunny', 'loyal'],
      photo: preparedPetPortraits.xiaojimao,
      poseSets: petCharacterPoseSets.xiaojimao,
      selectedPoseSetId: 'xiaojimao-playful',
      mealProgress: 3,
      mealGoal: 3,
      healthSummary: 'weight-and-activity',
    },
  ],
  waterRecords: {
    peter: [
      { id: 'peter-water-1', date: '2026-07-05', amount: 180, source: 'fixture' },
      { id: 'peter-water-2', date: '2026-07-06', amount: 210, source: 'fixture' },
      { id: 'peter-water-3', date: '2026-07-07', amount: 240, source: 'fixture' },
      { id: 'peter-water-4', date: '2026-07-08', amount: 230, source: 'fixture' },
      { id: 'peter-water-5', date: '2026-07-09', amount: 260, source: 'fixture' },
      { id: 'peter-water-6', date: '2026-07-10', amount: 250, source: 'fixture' },
      { id: 'peter-water-7', date: '2026-07-11', amount: 220, source: 'fixture' },
    ],
    xiaojimao: [
      { id: 'dog-water-1', date: '2026-07-05', amount: 1150, source: 'fixture' },
      { id: 'dog-water-2', date: '2026-07-06', amount: 1220, source: 'fixture' },
      { id: 'dog-water-3', date: '2026-07-07', amount: 1180, source: 'fixture' },
      { id: 'dog-water-4', date: '2026-07-08', amount: 1300, source: 'fixture' },
      { id: 'dog-water-5', date: '2026-07-09', amount: 1250, source: 'fixture' },
      { id: 'dog-water-6', date: '2026-07-10', amount: 1280, source: 'fixture' },
      { id: 'dog-water-7', date: '2026-07-11', amount: 920, source: 'fixture' },
    ],
  },
  weightRecords: {
    peter: [5.6, 5.7, 5.7, 5.8, 5.8, 5.8, 5.8].map((weight, index) => ({
      id: `peter-weight-${index + 1}`,
      recorded_date: `2026-07-${String(index + 5).padStart(2, '0')}`,
      weight,
      notes: '',
      source: 'fixture',
    })),
    xiaojimao: [29.2, 29, 28.9, 28.8, 28.7, 28.6, 28.5].map((weight, index) => ({
      id: `xiaojimao-weight-${index + 1}`,
      recorded_date: `2026-07-${String(index + 5).padStart(2, '0')}`,
      weight,
      notes: '',
      source: 'fixture',
    })),
  },
  dietRecords: {
    peter: [
      createMeal('peter-breakfast', 'breakfast', '08:10', 168, true, {
        en: 'Turkey & pumpkin breakfast', 'zh-CN': '火鸡南瓜早餐',
      }, {
        en: 'Gentle protein with soluble fibre', 'zh-CN': '温和蛋白搭配可溶性纤维',
      }, [['Turkey', '火鸡肉', '62 g'], ['Pumpkin', '南瓜', '24 g'], ['Quinoa', '藜麦', '14 g']]),
      createMeal('peter-lunch', 'lunch', '12:30', 74, false, {
        en: 'Hydration topper', 'zh-CN': '补水加餐',
      }, {
        en: 'A light moisture-rich midday portion', 'zh-CN': '含水量更高的轻量午间加餐',
      }, [['Chicken broth', '鸡肉汤', '60 ml'], ['Salmon', '三文鱼', '12 g']]),
      createMeal('peter-dinner', 'dinner', '18:35', 192, true, {
        en: 'Salmon evening bowl', 'zh-CN': '三文鱼晚餐',
      }, {
        en: 'Complete evening portion with taurine support', 'zh-CN': '完整晚餐份量，搭配牛磺酸支持',
      }, [['Salmon', '三文鱼', '46 g'], ['Turkey', '火鸡肉', '38 g'], ['Carrot', '胡萝卜', '16 g']]),
    ],
    xiaojimao: [
      createMeal('xiaojimao-breakfast', 'breakfast', '07:40', 436, true, {
        en: 'Turkey activity breakfast', 'zh-CN': '火鸡活力早餐',
      }, {
        en: 'Lean morning fuel for a steady activity day', 'zh-CN': '为稳定活动量准备的低脂晨间能量',
      }, [['Turkey', '火鸡肉', '148 g'], ['Pumpkin', '南瓜', '42 g'], ['Brown rice', '糙米', '38 g']]),
      createMeal('xiaojimao-lunch', 'lunch', '12:20', 212, true, {
        en: 'Salmon training bowl', 'zh-CN': '三文鱼训练餐',
      }, {
        en: 'A measured portion after light training', 'zh-CN': '轻量训练后的定量餐食',
      }, [['Salmon', '三文鱼', '58 g'], ['Sweet potato', '红薯', '44 g']]),
      createMeal('xiaojimao-dinner', 'dinner', '18:10', 418, true, {
        en: 'Chicken recovery dinner', 'zh-CN': '鸡肉恢复晚餐',
      }, {
        en: 'Balanced protein and fibre for overnight recovery', 'zh-CN': '均衡蛋白与纤维，支持夜间恢复',
      }, [['Chicken', '鸡肉', '152 g'], ['Quinoa', '藜麦', '46 g'], ['Broccoli', '西兰花', '28 g']]),
    ],
  },
  devices: [
    { id: 'freshcook-01', name: 'PetLive FreshCook 01', online: true, status: 'ready', mode: 'gentle', remaining: 0, usableCapacityGrams: 2400 },
  ],
  community: {
    liked: [],
    saved: [],
  },
  onboardingDraft: {
    step: 1,
    identity: {},
    health: { personality: [] },
    photo: null,
    photoSourceId: null,
    candidates: [],
    selectedCandidateId: null,
  },
});

function createMeal(id, type, time, calories, isCompleted, name, description, ingredients) {
  return {
    id,
    type,
    time,
    calories,
    isCompleted,
    name,
    description,
    details: {
      nutrition: {
        fat: type === 'lunch'
          ? { en: 'Fat 6 g', 'zh-CN': '脂肪 6 g' }
          : { en: 'Fat 11 g', 'zh-CN': '脂肪 11 g' },
        protein: type === 'lunch'
          ? { en: 'Protein 18 g', 'zh-CN': '蛋白质 18 g' }
          : { en: 'Protein 31 g', 'zh-CN': '蛋白质 31 g' },
      },
      ingredients: ingredients.map(([en, zh, amount], index) => ({
        name: { en, 'zh-CN': zh },
        amount,
        color: ['bg-[#e6ddd2]', 'bg-[#dfe7e2]', 'bg-[#e8e3d7]'][index % 3],
      })),
      aiTip: {
        en: 'This portion and ingredient balance follows the current PetLive nutrition plan.',
        'zh-CN': '该份量与食材配比遵循当前的 PetLive 营养计划。',
      },
    },
  };
}
