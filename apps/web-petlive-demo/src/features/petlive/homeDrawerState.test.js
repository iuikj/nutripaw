import assert from 'node:assert/strict';
import test from 'node:test';
import { HOME_DRAWER_SNAPS, normalizeHomeDrawerSnap } from './homeDrawerState.js';

test('Home exposes only half and full snaps', () => {
  assert.deepEqual(HOME_DRAWER_SNAPS, [0.42, 1]);
});

test('legacy, malformed and absent Home snaps migrate to half', () => {
  for (const value of [168, '168', 0.42, '0.42', null, undefined, 'broken', 0]) {
    assert.equal(normalizeHomeDrawerSnap(value), 0.42);
  }
  assert.equal(normalizeHomeDrawerSnap(1), 1);
  assert.equal(normalizeHomeDrawerSnap('1'), 1);
});
