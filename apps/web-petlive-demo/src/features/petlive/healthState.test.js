import assert from 'node:assert/strict';
import test from 'node:test';
import { createPetLiveFixture } from './demoFixtures.js';
import {
  addWeightRecordToState,
  latestWeightRecord,
  migratePetLiveState,
  removeWeightRecordFromState,
  toggleDietRecordInState,
  validateWeightRecordInput,
} from './healthState.js';

test('migrates version-1 numeric weights without losing other demo state', () => {
  const fallback = createPetLiveFixture();
  const stored = {
    ...fallback,
    version: 1,
    weights: { peter: [5.4, 5.5], xiaojimao: [29.1, 28.9] },
    weightRecords: undefined,
    dietRecords: {
      ...fallback.dietRecords,
      peter: fallback.dietRecords.peter.map((meal, index) => index === 0 ? { ...meal, name: 'stale name', isCompleted: false } : meal),
    },
    community: { liked: ['post-1'], saved: [] },
    pets: fallback.pets.map((pet) => pet.id === 'peter' ? {
      ...pet,
      photo: '/assets/stale-peter.png',
      poseSets: pet.poseSets.map((pose) => ({ ...pose, hero: `/assets/stale-${pose.id}.png` })),
    } : pet),
  };
  const migrated = migratePetLiveState(stored, fallback);

  assert.equal(migrated.version, 4);
  assert.deepEqual(migrated.weightRecords.peter.map((record) => record.weight), [5.4, 5.5]);
  assert.equal(migrated.pets.find((pet) => pet.id === 'peter').weight, 5.5);
  assert.deepEqual(migrated.community.liked, ['post-1']);
  assert.equal('weights' in migrated, false);
  assert.equal(migrated.pets.find((pet) => pet.id === 'peter').photo, fallback.pets.find((pet) => pet.id === 'peter').photo);
  assert.deepEqual(migrated.dietRecords.peter[0].name, fallback.dietRecords.peter[0].name);
  assert.equal(migrated.dietRecords.peter[0].isCompleted, false);
  assert.equal(migrated.devices[0].usableCapacityGrams, 2400);
});

test('repairs malformed onboarding fields without discarding valid identity data', () => {
  const fallback = createPetLiveFixture();
  const migrated = migratePetLiveState({
    ...fallback,
    version: 3,
    onboardingDraft: {
      identity: { name: 'Mochi', species: 'cat' },
      health: { personality: 'gentle' },
      photo: 42,
      candidates: [{ id: 'broken' }],
      selectedCandidateId: 'missing',
    },
  }, fallback);

  assert.equal(migrated.onboardingDraft.identity.name, 'Mochi');
  assert.deepEqual(migrated.onboardingDraft.health.personality, []);
  assert.equal(migrated.onboardingDraft.photo, null);
  assert.deepEqual(migrated.onboardingDraft.candidates, []);
  assert.equal(migrated.onboardingDraft.selectedCandidateId, null);
});

test('adds and removes weight records for only the targeted pet', () => {
  const fixture = createPetLiveFixture();
  const added = addWeightRecordToState(fixture, {
    petId: 'peter',
    id: 'peter-manual',
    weight: 6.1,
    recorded_date: '2026-07-12',
    notes: 'Evening',
    source: 'manual',
  });

  assert.equal(latestWeightRecord(added.weightRecords.peter).weight, 6.1);
  assert.equal(added.pets.find((pet) => pet.id === 'peter').weight, 6.1);
  assert.deepEqual(added.weightRecords.xiaojimao, fixture.weightRecords.xiaojimao);

  const removed = removeWeightRecordFromState(added, { petId: 'peter', recordId: 'peter-manual' });
  assert.equal(removed.pets.find((pet) => pet.id === 'peter').weight, 5.8);
  assert.equal(removed.weightRecords.peter.some((record) => record.id === 'peter-manual'), false);
});

test('toggles diet completion and derives Home progress independently per pet', () => {
  const fixture = createPetLiveFixture();
  const updated = toggleDietRecordInState(fixture, { petId: 'peter', recordId: 'peter-lunch' });

  assert.equal(updated.dietRecords.peter.find((record) => record.id === 'peter-lunch').isCompleted, true);
  assert.equal(updated.pets.find((pet) => pet.id === 'peter').mealProgress, 3);
  assert.equal(updated.pets.find((pet) => pet.id === 'xiaojimao').mealProgress, 3);
});

test('rejects invalid weight boundaries', () => {
  assert.equal(validateWeightRecordInput({ weight: 0, recorded_date: '2026-07-12' }).success, false);
  assert.equal(validateWeightRecordInput({ weight: 5.8, recorded_date: '12/07/2026' }).success, false);
  assert.equal(validateWeightRecordInput({ weight: 5.8, recorded_date: '2026-07-12' }).success, true);
});
