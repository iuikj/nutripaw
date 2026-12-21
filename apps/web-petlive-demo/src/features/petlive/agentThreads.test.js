import assert from 'node:assert/strict';
import test from 'node:test';
import {
  localizeAgentGreeting,
  normalizeAgentThread,
  normalizeAgentThreads,
  resolveAgentActionOwner,
  updateAgentThread,
} from './agentThreads.js';
import { createPetLiveFixture } from './demoFixtures.js';
import { MOCK_AGENT_STREAM_STATUS } from './mockAgentStream.js';

test('Agent threads remain isolated by pet ID', () => {
  const pets = createPetLiveFixture().pets;
  const threads = normalizeAgentThreads({}, pets, (pet) => `Hello ${pet.name}`);
  const updated = updateAgentThread(threads, 'peter', (thread) => ({
    ...thread,
    hasUserMessages: true,
    messages: [...thread.messages, {
      id: 'peter-message-1',
      petId: 'peter',
      role: 'user',
      status: MOCK_AGENT_STREAM_STATUS.completed,
      text: 'Water',
    }],
  }));
  assert.equal(updated.peter.messages.length, 2);
  assert.equal(updated.xiaojimao.messages.length, 1);
  assert.equal(updated.xiaojimao.hasUserMessages, false);
});

test('hydration stops partial streams and rejects malformed cross-pet actions', () => {
  const stopped = normalizeAgentThread({
    messages: [{
      id: 'peter-message-2',
      petId: 'peter',
      role: 'assistant',
      status: MOCK_AGENT_STREAM_STATUS.streaming,
      text: 'Partial',
    }],
  }, { petId: 'peter', greeting: 'Hello Peter' });
  assert.equal(stopped.messages[0].status, MOCK_AGENT_STREAM_STATUS.stopped);

  const malformed = normalizeAgentThread({
    messages: [{
      id: 'peter-message-3',
      petId: 'peter',
      role: 'assistant',
      status: MOCK_AGENT_STREAM_STATUS.completed,
      text: 'Wrong owner',
      action: { type: 'confirm-water', petId: 'xiaojimao', amount: 120 },
    }],
  }, { petId: 'peter', greeting: 'Hello Peter' });
  assert.equal(malformed.messages.length, 1);
  assert.equal(malformed.messages[0].id, 'peter-message-greeting');
});

test('Agent action ownership never falls back to the mutable selected pet', () => {
  const message = { petId: 'peter', action: { type: 'confirm-water', petId: 'peter', amount: 120 } };
  assert.equal(resolveAgentActionOwner(message, ['peter', 'xiaojimao']), 'peter');
  assert.equal(resolveAgentActionOwner({ ...message, action: { ...message.action, petId: 'xiaojimao' } }, ['peter', 'xiaojimao']), null);
});

test('the generated greeting follows locale changes without rewriting conversation history', () => {
  const messages = [
    {
      id: 'peter-message-greeting',
      petId: 'peter',
      role: 'assistant',
      status: MOCK_AGENT_STREAM_STATUS.completed,
      text: 'Hello Peter',
    },
    {
      id: 'peter-message-1',
      petId: 'peter',
      role: 'user',
      status: MOCK_AGENT_STREAM_STATUS.completed,
      text: 'Keep this original text',
    },
  ];
  const localized = localizeAgentGreeting(messages, 'peter', '你好，Peter');
  assert.equal(localized[0].text, '你好，Peter');
  assert.equal(localized[1].text, 'Keep this original text');
});
