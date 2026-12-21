import assert from 'node:assert/strict';
import test from 'node:test';
import {
  calculateCoverageDays,
  createDietPlanResult,
  createDietRunInput,
  createPreviewFrames,
  resolveDietPreset,
} from './dietPlan.js';
import { createPetLiveFixture } from './demoFixtures.js';

const device = { id: 'freshcook-01', name: 'FreshCook 01', usableCapacityGrams: 2400 };

test('capacity coverage distinguishes the curated cat and dog plans', () => {
  assert.equal(calculateCoverageDays(2400, 80), 30);
  assert.equal(calculateCoverageDays(2400, 340), 7);
  assert.equal(calculateCoverageDays(0, 80), 0);
});

test('diet result derives receipt quantities from daily servings and capacity', () => {
  const result = createDietPlanResult({
    pet: { id: 'peter', name: 'Peter', species: 'cat', breed: 'Ragdoll', weight: 5.8 },
    device,
    locale: 'en',
  });
  assert.equal(result.coverageDays, 30);
  assert.equal(result.batchGrams, 2400);
  assert.equal(result.ingredients.reduce((sum, item) => sum + item.purchaseGrams, 0), 2400);
});

test('market estimates are derived from ingredient grams in both regions', () => {
  const result = createDietPlanResult({
    pet: { id: 'peter', name: 'Peter', species: 'cat', breed: 'Ragdoll', weight: 5.8 },
    device,
    locale: 'zh-CN',
    tier: 'select',
  });

  assert.deepEqual(Object.keys(result.markets), ['cn', 'us']);
  assert.equal(result.markets.cn.breakdown.length, result.ingredients.length);
  assert.equal(result.markets.cn.breakdown[1].dailyCost, 3.6);
  assert.equal(result.markets.cn.dailyCost, 7.62);
  assert.equal(result.markets.cn.monthlyCost, 228.6);
  assert.ok(result.markets.cn.savingsPercent > 70);
  assert.ok(result.markets.us.dailyCost < result.markets.us.preparedDailyCost);
  assert.equal(result.supplement.tone, 'sage');
});

test('each focus option resolves to a distinct recipe preset for every pet', () => {
  const fixture = createPetLiveFixture();
  const focusCases = [
    ['dietFocusDigestion', 'digestion'],
    ['dietFocusWeight', 'weight'],
    ['dietFocusCoat', 'coat'],
    ['dietFocusHydration', 'hydration'],
  ];

  for (const pet of fixture.pets) {
    const plans = focusCases.map(([tag, presetId]) => {
      const run = createDietRunInput({ pet, device, locale: 'zh-CN', selectedTags: [tag] });
      assert.equal(run.presetId, presetId);
      assert.equal(run.result.presetId, presetId);
      assert.ok(run.result.planName.length > 4);
      assert.ok(run.result.recommendation.length > 20);
      assert.ok(run.result.caution.length > 20);
      assert.equal(run.result.ingredients.reduce((sum, item) => sum + item.dailyGrams, 0), run.result.dailyServingGrams);
      return run.result;
    });

    assert.equal(new Set(plans.map((plan) => plan.planName)).size, focusCases.length);
    assert.equal(new Set(plans.map((plan) => plan.recommendation)).size, focusCases.length);
    assert.equal(new Set(plans.map((plan) => plan.ingredients.map((item) => `${item.key}:${item.dailyGrams}`).join('|'))).size, focusCases.length);
  }
});

test('custom goals select the matching preset and tier changes preserve it', () => {
  assert.equal(resolveDietPreset({ petId: 'peter', goal: '最近想改善肠胃和软便' }), 'digestion');
  assert.equal(resolveDietPreset({ petId: 'peter', goal: 'Increase daily hydration' }), 'hydration');
  assert.equal(resolveDietPreset({ petId: 'xiaojimao', goal: '皮肤毛发支持' }), 'coat');

  const pet = createPetLiveFixture().pets[0];
  const selectPlan = createDietPlanResult({ pet, device, locale: 'en', presetId: 'hydration', tier: 'select' });
  const premiumPlan = createDietPlanResult({ pet, device, locale: 'en', presetId: selectPlan.presetId, tier: 'premium' });
  assert.equal(premiumPlan.presetId, 'hydration');
  assert.equal(premiumPlan.planName, selectPlan.planName);
  assert.notDeepEqual(premiumPlan.ingredients, selectPlan.ingredients);
});

test('Preview frames are monotonic, stable, unique and complete', () => {
  const pet = createPetLiveFixture().pets[0];
  const run = createDietRunInput({ pet, device, locale: 'en', goal: 'Gentle digestion' });
  const frames = createPreviewFrames({
    locale: run.locale,
    pet: run.pet,
    plan: run.result,
    requirement: run.requirement,
  });

  assert.ok(frames.length >= 8);
  assert.deepEqual(frames.map((frame) => frame.progress), [...frames.map((frame) => frame.progress)].sort((a, b) => a - b));
  assert.equal(new Set(frames.map((frame) => frame.id)).size, frames.length);
  assert.equal(frames.at(-1).completed, true);
  assert.equal(frames.at(-1).progress, 100);
});

test('both pets and locales remain isolated in frozen Preview copy', () => {
  const fixture = createPetLiveFixture();
  for (const pet of fixture.pets) {
    const otherPet = fixture.pets.find((candidate) => candidate.id !== pet.id);
    for (const locale of ['en', 'zh-CN']) {
      const run = createDietRunInput({ pet, device, locale });
      const rendered = JSON.stringify(createPreviewFrames({
        locale,
        pet: run.pet,
        plan: run.result,
        requirement: run.requirement,
      }));
      assert.match(rendered, new RegExp(pet.name));
      assert.match(rendered, new RegExp(pet.breed));
      assert.doesNotMatch(rendered, new RegExp(otherPet.name));
      assert.doesNotMatch(rendered, new RegExp(otherPet.breed));
    }
  }
});
