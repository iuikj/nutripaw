import assert from 'node:assert/strict';
import test from 'node:test';
import { chunkMockAgentText, createMockAgentTurn } from './mockAgentStream.js';

const pet = { id: 'xiaojimao', name: '小鸡毛', breed: 'Golden Retriever', weight: 28.5 };

test('agent chunks preserve the exact localized response text', () => {
  for (const text of [
    'My latest weight is 28.5 kg and the seven-day trend is steady.',
    '我最近的体重是 28.5 kg，七天趋势整体平稳。',
  ]) {
    const chunks = chunkMockAgentText(text, 12);
    assert.ok(chunks.length > 1);
    assert.equal(chunks.join(''), text);
  }
});

test('agent turn resolves one deterministic action before streaming begins', () => {
  const turn = createMockAgentTurn('请制定本月饮食计划', { locale: 'zh-CN', pet });
  assert.equal(turn.response.intent, 'diet');
  assert.equal(turn.response.action.type, 'start-diet-plan');
  assert.equal(turn.chunks.join(''), turn.response.text);
});

test('blank agent input does not create a turn', () => {
  assert.equal(createMockAgentTurn('   ', { locale: 'en', pet }), null);
});

