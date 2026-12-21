import assert from 'node:assert/strict';
import test from 'node:test';
import { createCuratedPoseBatch } from './avatarGeneration.js';
import { getCandidateRevealDelays } from './onboardingState.js';
import { getPreparedPhotos, preparedPetPhotos } from './preparedPhotos.js';

test('prepared photo catalog exposes five generated breed identities', () => {
  assert.equal(preparedPetPhotos.length, 5);
  assert.equal(getPreparedPhotos('cat').length, 2);
  assert.equal(getPreparedPhotos('dog').length, 3);
  assert.ok(preparedPetPhotos.every((photo) => !photo.src.startsWith('http')));
  assert.ok(preparedPetPhotos.every((photo) => photo.source === 'openai-imagegen'));
  assert.equal(new Set(preparedPetPhotos.map((photo) => photo.breed)).size, 5);
  assert.equal(new Set(preparedPetPhotos.map((photo) => photo.characterKey)).size, 5);
});

test('every prepared identity maps to its own three complete pose candidates', () => {
  const batches = preparedPetPhotos.map((preparedPhoto) => createCuratedPoseBatch({
    photo: preparedPhoto.src,
    pet: { species: preparedPhoto.species },
    characterKey: preparedPhoto.characterKey,
    batchId: 7,
  }));
  for (const batch of batches) {
    assert.deepEqual(batch.map((candidate) => candidate.direction), ['natural', 'playful', 'accessory']);
    assert.ok(batch.every((candidate) => candidate.hero && candidate.drawerEdge));
  }
  assert.equal(new Set(batches.map((batch) => batch[0].hero)).size, 5);
});

test('candidate reveal sequencing spans about 1.2 seconds and collapses for reduced motion', () => {
  assert.deepEqual(getCandidateRevealDelays(false), [400, 800, 1200]);
  assert.deepEqual(getCandidateRevealDelays(true), [0, 0, 0]);
});
