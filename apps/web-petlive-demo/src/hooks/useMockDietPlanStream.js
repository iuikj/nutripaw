import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { createPreviewFrames } from '../features/petlive/dietPlan';

function createInitialState(frames) {
  return {
    status: 'running',
    progress: 0,
    stepIndex: 0,
    steps: frames[0]?.steps || [],
    weeks: frames[0]?.weeks?.map((week) => ({ ...week, status: 'pending' })) || [],
    logs: [],
    completed: false,
  };
}

function appendUniqueById(items, item) {
  return items.some((current) => current.id === item.id) ? items : [...items, item];
}

export function useMockDietPlanStream(context) {
  const [runContext] = useState(() => context);
  const frames = useMemo(() => createPreviewFrames(runContext), [runContext]);
  const timersRef = useRef([]);
  const [runId, setRunId] = useState(0);
  const [state, setState] = useState(() => createInitialState(frames));

  const clearTimers = useCallback(() => {
    for (const timer of timersRef.current) window.clearTimeout(timer);
    timersRef.current = [];
  }, []);

  useEffect(() => {
    timersRef.current = frames.map((frame) => window.setTimeout(() => {
      setState((current) => ({
        ...current,
        status: frame.completed ? 'completed' : 'running',
        progress: Math.max(current.progress, frame.progress),
        stepIndex: Math.max(current.stepIndex, frame.stepIndex),
        steps: frame.steps,
        weeks: frame.weeks,
        logs: appendUniqueById(current.logs, { id: frame.id, message: frame.log }),
        completed: current.completed || frame.completed,
      }));
    }, frame.delay));

    return clearTimers;
  }, [clearTimers, frames, runId]);

  const cancel = useCallback(() => {
    clearTimers();
    setState((current) => ({ ...current, status: 'cancelled' }));
  }, [clearTimers]);

  const replay = useCallback(() => {
    clearTimers();
    setState(createInitialState(frames));
    setRunId((value) => value + 1);
  }, [clearTimers, frames]);

  return { ...state, cancel, replay, runContext };
}
