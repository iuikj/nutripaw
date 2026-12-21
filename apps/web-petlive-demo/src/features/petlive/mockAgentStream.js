import { resolveMockAgent } from './mockAgent.js';

export const MOCK_AGENT_STREAM_STATUS = Object.freeze({
  idle: 'idle',
  pending: 'pending',
  streaming: 'streaming',
  completed: 'completed',
  stopped: 'stopped',
});

export function chunkMockAgentText(text, targetLength = 18) {
  const source = String(text || '');
  if (!source) return [''];
  const units = source.match(/\S+\s*|\s+/gu) || [source];
  const chunks = [];
  let current = '';

  for (const unit of units) {
    current += unit;
    if (current.length >= targetLength) {
      chunks.push(current);
      current = '';
    }
  }
  if (current) chunks.push(current);
  return chunks;
}

export function createMockAgentTurn(input, context) {
  const value = String(input || '').trim();
  if (!value) return null;
  const response = resolveMockAgent(value, context);
  return {
    input: value,
    response,
    chunks: chunkMockAgentText(response.text),
  };
}

