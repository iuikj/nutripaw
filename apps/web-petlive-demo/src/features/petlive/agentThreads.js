import { MOCK_AGENT_STREAM_STATUS } from './mockAgentStream.js';

export const AGENT_THREADS_STORAGE_KEY = 'petlive_agent_threads_v1';

const validRoles = new Set(['user', 'assistant']);
const validStatuses = new Set(Object.values(MOCK_AGENT_STREAM_STATUS));

export function getAgentGreetingId(petId) {
  return `${petId}-message-greeting`;
}

export function createAgentGreeting(petId, greeting) {
  return {
    id: getAgentGreetingId(petId),
    petId,
    role: 'assistant',
    status: MOCK_AGENT_STREAM_STATUS.completed,
    text: String(greeting || ''),
  };
}

export function localizeAgentGreeting(messages, petId, greeting) {
  const greetingId = getAgentGreetingId(petId);
  return messages.map((message) => (message.id === greetingId
    ? { ...message, text: String(greeting || '') }
    : message));
}

function normalizeMessage(message, petId) {
  if (!message || typeof message !== 'object') return null;
  if (!message.id || message.petId !== petId || !validRoles.has(message.role)) return null;
  if (message.action && (
    typeof message.action !== 'object'
    || typeof message.action.type !== 'string'
    || message.action.petId !== petId
  )) return null;
  const status = validStatuses.has(message.status)
    ? message.status
    : MOCK_AGENT_STREAM_STATUS.completed;
  return {
    ...message,
    id: String(message.id),
    petId,
    role: message.role,
    status: status === MOCK_AGENT_STREAM_STATUS.pending || status === MOCK_AGENT_STREAM_STATUS.streaming
      ? MOCK_AGENT_STREAM_STATUS.stopped
      : status,
    text: String(message.text || ''),
    ...(message.action && typeof message.action === 'object'
      ? { action: { ...message.action, petId } }
      : {}),
  };
}

export function normalizeAgentThread(value, { petId, greeting }) {
  const sourceMessages = Array.isArray(value?.messages) ? value.messages : [];
  const messages = sourceMessages.map((message) => normalizeMessage(message, petId));
  const hasValidTranscript = messages.length > 0
    && messages.length === sourceMessages.length
    && messages.every((message) => message?.petId === petId);
  const nextMessageSequence = Number(value?.nextMessageSequence);
  return {
    messages: hasValidTranscript ? messages : [createAgentGreeting(petId, greeting)],
    status: MOCK_AGENT_STREAM_STATUS.idle,
    nextMessageSequence: Number.isInteger(nextMessageSequence) && nextMessageSequence > 0
      ? nextMessageSequence
      : 1,
    hasUserMessages: hasValidTranscript
      ? messages.some((message) => message.role === 'user')
      : false,
  };
}

export function normalizeAgentThreads(value, pets, greetingForPet) {
  const source = value && typeof value === 'object' ? value : {};
  return Object.fromEntries(pets.map((pet) => [
    pet.id,
    normalizeAgentThread(source[pet.id], { petId: pet.id, greeting: greetingForPet(pet) }),
  ]));
}

export function updateAgentThread(threads, petId, updater) {
  const current = threads[petId];
  if (!current) return threads;
  const next = updater(current);
  return next === current ? threads : { ...threads, [petId]: next };
}

export function resolveAgentActionOwner(message, validPetIds) {
  const petId = message?.petId;
  return validPetIds.includes(petId) && message?.action?.petId === petId ? petId : null;
}

export function readAgentThreads() {
  if (typeof window === 'undefined') return {};
  try {
    return JSON.parse(window.sessionStorage.getItem(AGENT_THREADS_STORAGE_KEY) || '{}');
  } catch {
    return {};
  }
}

export function writeAgentThreads(threads) {
  if (typeof window !== 'undefined') {
    window.sessionStorage.setItem(AGENT_THREADS_STORAGE_KEY, JSON.stringify(threads));
  }
}

export function clearAgentThreads() {
  if (typeof window !== 'undefined') window.sessionStorage.removeItem(AGENT_THREADS_STORAGE_KEY);
}
