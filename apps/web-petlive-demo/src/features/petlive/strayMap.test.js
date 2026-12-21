import assert from 'node:assert/strict';
import test from 'node:test';
import { getStrayMapPoints, strayMapPoints } from './strayMap.js';

test('Shenzhen mock map points use unique IDs and valid coordinates', () => {
  assert.equal(new Set(strayMapPoints.map(({ id }) => id)).size, strayMapPoints.length);
  assert.ok(strayMapPoints.length >= 8);
  strayMapPoints.forEach(({ position }) => {
    assert.ok(position[0] >= 22.4 && position[0] <= 22.9);
    assert.ok(position[1] >= 113.7 && position[1] <= 114.7);
  });
});

test('Shenzhen mock map filters by species and urgent status', () => {
  assert.ok(getStrayMapPoints('cat').every(({ species }) => species === 'cat'));
  assert.ok(getStrayMapPoints('dog').every(({ species }) => species === 'dog'));
  assert.ok(getStrayMapPoints('urgent').every(({ status }) => status === 'urgent'));
  assert.equal(getStrayMapPoints('all').length, strayMapPoints.length);
});
