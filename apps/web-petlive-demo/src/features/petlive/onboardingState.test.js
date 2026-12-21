import test from 'node:test';
import assert from 'node:assert/strict';
import {
  ageMonthsFromBirthDate,
  ageFromBirth,
  birthFromAge,
  createAgeDraft,
  getOnboardingAge,
  totalAgeMonths,
} from './onboardingState.js';

const JULY_2026 = new Date(2026, 6, 12);

test('converts an age wheel selection into total months and a compatible birth month', () => {
  assert.equal(totalAgeMonths(2, 3), 27);
  assert.deepEqual(birthFromAge(2, 3, JULY_2026), { birthYear: 2024, birthMonth: 4 });
  assert.deepEqual(createAgeDraft(2, 3, JULY_2026), {
    ageYears: 2,
    ageRemainderMonths: 3,
    birthYear: 2024,
    birthMonth: 4,
  });
});

test('restores the age wheels from legacy birth fields', () => {
  const legacy = { birthYear: '2025', birthMonth: '10' };
  assert.deepEqual(ageFromBirth(legacy, JULY_2026), { ageYears: 0, ageRemainderMonths: 9 });
  assert.deepEqual(getOnboardingAge(legacy, JULY_2026), { ageYears: 0, ageRemainderMonths: 9 });
});

test('prefers explicit wheel draft values and normalizes their bounds', () => {
  assert.deepEqual(
    getOnboardingAge({ ageYears: '31', ageRemainderMonths: '14', birthYear: 2020, birthMonth: 1 }, JULY_2026),
    { ageYears: 30, ageRemainderMonths: 11 },
  );
});

test('derives completed months from an exact birthday', () => {
  assert.equal(ageMonthsFromBirthDate('2023-01-15', JULY_2026), 41);
  assert.equal(ageMonthsFromBirthDate('2023-01-12', JULY_2026), 42);
  assert.equal(ageMonthsFromBirthDate('2027-01-12', JULY_2026), null);
  assert.equal(ageMonthsFromBirthDate('12/01/2023', JULY_2026), null);
});
