import assert from 'node:assert/strict';
import test from 'node:test';
import { formatPetLiveDate, petLiveCopy, translate } from './copy.js';

test('English and Chinese dictionaries expose the same product keys', () => {
  assert.deepEqual(Object.keys(petLiveCopy.en).sort(), Object.keys(petLiveCopy['zh-CN']).sort());
});

test('translate resolves localized values and variables', () => {
  assert.equal(translate('zh-CN', 'daysRemaining', { count: 24 }), '剩余 24 天');
  assert.equal(translate('en', 'agentGreeting', { name: 'Peter' }), 'I’m Peter. I can help remember today’s water, weight and meals with you.');
});

test('formatPetLiveDate preserves the calendar date in both locales', () => {
  assert.match(formatPetLiveDate('2026-07-12', 'en', { dateStyle: 'medium' }), /Jul 12, 2026/);
  assert.match(formatPetLiveDate('2026-07-12', 'zh-CN', { dateStyle: 'medium' }), /2026年7月12日/);
  assert.equal(formatPetLiveDate('not-a-date', 'en'), 'not-a-date');
});
