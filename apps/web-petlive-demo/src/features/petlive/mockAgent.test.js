import assert from 'node:assert/strict';
import test from 'node:test';
import { getAgentSuggestions, resolveMockAgent } from './mockAgent.js';

const pet = { id: 'peter', name: 'Peter', breed: 'Ragdoll', weight: 5.8 };

test('guided prompts expose the five deterministic scenario families', () => {
  const suggestions = getAgentSuggestions('zh-CN', pet);
  assert.equal(suggestions.length, 5);
  assert.ok(suggestions.some((text) => text.includes('饮食计划')));
  assert.ok(suggestions.some((text) => text.includes('刚来家')));
});

test('diet keywords create a typed customization handoff', () => {
  const response = resolveMockAgent('请制定本月饮食计划', { locale: 'zh-CN', pet });
  assert.equal(response.intent, 'diet');
  assert.equal(response.action.type, 'start-diet-plan');
  assert.doesNotMatch(response.text, /详细|Detailed/);
});

test('water amount creates a confirmation action and unknown text falls back safely', () => {
  const water = resolveMockAgent('今天喝了 180ml 水', { locale: 'zh-CN', pet });
  assert.deepEqual(water.action, { type: 'confirm-water', amount: 180 });
  assert.equal(resolveMockAgent('量子火箭', { locale: 'zh-CN', pet }).intent, 'fallback');
});
