import { useCallback, useEffect, useRef, useState } from 'react';
import {
  localizeAgentGreeting,
  normalizeAgentThread,
  normalizeAgentThreads,
  readAgentThreads,
  updateAgentThread,
  writeAgentThreads,
} from '../features/petlive/agentThreads';
import {
  createMockAgentTurn,
  MOCK_AGENT_STREAM_STATUS,
} from '../features/petlive/mockAgentStream';

const PENDING_DELAY_MS = 260;
const CHUNK_DELAY_MS = 72;

const isBusyStatus = (status) => status === MOCK_AGENT_STREAM_STATUS.pending
  || status === MOCK_AGENT_STREAM_STATUS.streaming;

export function useMockAgentStream({ locale, pet, pets, getGreeting, initialPrompt = '' }) {
  const [threads, setThreads] = useState(() => normalizeAgentThreads(
    readAgentThreads(),
    pets,
    getGreeting,
  ));
  const threadsRef = useRef(threads);
  const generationsRef = useRef(new Map());
  const activeMessagesRef = useRef(new Map());
  const timersRef = useRef(new Map());
  const previousPetIdRef = useRef(pet.id);
  const initialPromptStartedRef = useRef(false);

  const commitThreads = useCallback((updater) => {
    const next = updater(threadsRef.current);
    if (next === threadsRef.current) return;
    threadsRef.current = next;
    setThreads(next);
    writeAgentThreads(next);
  }, []);

  const clearTimers = useCallback((petId) => {
    const timers = timersRef.current.get(petId);
    if (!timers) return;
    for (const timer of timers) window.clearTimeout(timer);
    timersRef.current.delete(petId);
  }, []);

  const schedule = useCallback((petId, callback, delay) => {
    const timer = window.setTimeout(() => {
      timersRef.current.get(petId)?.delete(timer);
      callback();
    }, delay);
    const timers = timersRef.current.get(petId) || new Set();
    timers.add(timer);
    timersRef.current.set(petId, timers);
    return timer;
  }, []);

  const nextGeneration = useCallback((petId) => {
    const generation = (generationsRef.current.get(petId) || 0) + 1;
    generationsRef.current.set(petId, generation);
    return generation;
  }, []);

  const stopPet = useCallback((petId) => {
    nextGeneration(petId);
    clearTimers(petId);
    const activeMessageId = activeMessagesRef.current.get(petId);
    activeMessagesRef.current.delete(petId);
    if (!activeMessageId) return;
    commitThreads((current) => updateAgentThread(current, petId, (thread) => ({
      ...thread,
      status: MOCK_AGENT_STREAM_STATUS.stopped,
      messages: thread.messages.map((message) => message.id === activeMessageId
        ? { ...message, status: MOCK_AGENT_STREAM_STATUS.stopped }
        : message),
    })));
  }, [clearTimers, commitThreads, nextGeneration]);

  const send = useCallback((input) => {
    const petId = pet.id;
    const turn = createMockAgentTurn(input, { locale, pet });
    if (!turn) return false;

    stopPet(petId);
    const currentThread = threadsRef.current[petId] || normalizeAgentThread(null, {
      petId,
      greeting: getGreeting(pet),
    });
    const sequence = currentThread.nextMessageSequence;
    const userMessageId = `${petId}-message-${sequence}`;
    const assistantMessageId = `${petId}-message-${sequence + 1}`;
    const generation = nextGeneration(petId);
    activeMessagesRef.current.set(petId, assistantMessageId);

    commitThreads((current) => ({
      ...current,
      [petId]: {
        ...currentThread,
        status: MOCK_AGENT_STREAM_STATUS.pending,
        hasUserMessages: true,
        nextMessageSequence: sequence + 2,
        messages: [
          ...currentThread.messages,
          {
            id: userMessageId,
            petId,
            role: 'user',
            status: MOCK_AGENT_STREAM_STATUS.completed,
            text: turn.input,
          },
          {
            id: assistantMessageId,
            petId,
            role: 'assistant',
            status: MOCK_AGENT_STREAM_STATUS.pending,
            text: '',
          },
        ],
      },
    }));

    schedule(petId, () => {
      if (generationsRef.current.get(petId) !== generation) return;
      commitThreads((current) => updateAgentThread(current, petId, (thread) => ({
        ...thread,
        status: MOCK_AGENT_STREAM_STATUS.streaming,
        messages: thread.messages.map((message) => message.id === assistantMessageId
          ? { ...message, status: MOCK_AGENT_STREAM_STATUS.streaming }
          : message),
      })));

      let streamedText = '';
      turn.chunks.forEach((chunk, index) => {
        schedule(petId, () => {
          if (generationsRef.current.get(petId) !== generation) return;
          streamedText += chunk;
          const completed = index === turn.chunks.length - 1;
          commitThreads((current) => updateAgentThread(current, petId, (thread) => ({
            ...thread,
            status: completed ? MOCK_AGENT_STREAM_STATUS.completed : MOCK_AGENT_STREAM_STATUS.streaming,
            messages: thread.messages.map((message) => message.id === assistantMessageId
              ? {
                  ...message,
                  text: streamedText,
                  status: completed ? MOCK_AGENT_STREAM_STATUS.completed : MOCK_AGENT_STREAM_STATUS.streaming,
                  ...(completed ? {
                    intent: turn.response.intent,
                    action: turn.response.action ? { ...turn.response.action, petId } : undefined,
                  } : {}),
                }
              : message),
          })));
          if (completed) activeMessagesRef.current.delete(petId);
        }, CHUNK_DELAY_MS * (index + 1));
      });
    }, PENDING_DELAY_MS);

    return true;
  }, [commitThreads, getGreeting, locale, nextGeneration, pet, schedule, stopPet]);

  const updateMessage = useCallback((messageId, updates, ownerPetId = pet.id) => {
    commitThreads((current) => updateAgentThread(current, ownerPetId, (thread) => ({
      ...thread,
      messages: thread.messages.map((message) => message.id === messageId
        ? { ...message, ...updates, petId: ownerPetId }
        : message),
    })));
  }, [commitThreads, pet.id]);

  useEffect(() => {
    const missingPets = pets.filter((candidate) => !threadsRef.current[candidate.id]);
    if (!missingPets.length) return;
    commitThreads((current) => ({
      ...current,
      ...Object.fromEntries(missingPets.map((candidate) => [
        candidate.id,
        normalizeAgentThread(null, { petId: candidate.id, greeting: getGreeting(candidate) }),
      ])),
    }));
  }, [commitThreads, getGreeting, pets]);

  useEffect(() => {
    const previousPetId = previousPetIdRef.current;
    if (previousPetId !== pet.id) {
      stopPet(previousPetId);
      previousPetIdRef.current = pet.id;
    }
  }, [pet.id, stopPet]);

  useEffect(() => {
    if (!initialPrompt || initialPromptStartedRef.current) return;
    initialPromptStartedRef.current = true;
    schedule(pet.id, () => send(initialPrompt), 0);
  }, [initialPrompt, pet.id, schedule, send]);

  useEffect(() => () => {
    for (const petId of timersRef.current.keys()) {
      nextGeneration(petId);
      clearTimers(petId);
    }
  }, [clearTimers, nextGeneration]);

  const thread = threads[pet.id] || normalizeAgentThread(null, {
    petId: pet.id,
    greeting: getGreeting(pet),
  });

  return {
    messages: localizeAgentGreeting(thread.messages, pet.id, getGreeting(pet)),
    status: thread.status,
    hasUserMessages: thread.hasUserMessages,
    send,
    stop: () => stopPet(pet.id),
    updateMessage,
    isBusy: isBusyStatus(thread.status),
  };
}
