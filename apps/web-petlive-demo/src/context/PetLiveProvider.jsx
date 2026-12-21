import { useCallback, useMemo, useState } from 'react';
import { createPetLiveFixture } from '../features/petlive/demoFixtures';
import { clearAgentThreads } from '../features/petlive/agentThreads';
import {
  addWeightRecordToState,
  migratePetLiveState,
  removeWeightRecordFromState,
  toggleDietRecordInState,
  validateWeightRecordInput,
} from '../features/petlive/healthState';
import { translate } from '../features/petlive/copy';
import { ageMonthsFromBirthDate } from '../features/petlive/onboardingState';
import { readJSON, STORAGE_KEYS, writeJSON } from '../utils/storage';
import PetLiveContext from './PetLiveContextValue';

const resolveLocale = () => {
  const persisted = localStorage.getItem(STORAGE_KEYS.petLiveLocale);
  if (persisted === 'zh-CN' || persisted === 'en') return persisted;
  return navigator.language?.toLowerCase().startsWith('zh') ? 'zh-CN' : 'en';
};

const loadFixture = () => {
  const fallback = createPetLiveFixture();
  const stored = readJSON(STORAGE_KEYS.petLiveDemoState, fallback);
  return migratePetLiveState(stored, fallback);
};

export function PetLiveProvider({ children }) {
  const [state, setState] = useState(loadFixture);
  const [locale, setLocaleState] = useState(resolveLocale);

  const updateState = useCallback((updater) => {
    setState((current) => {
      const next = typeof updater === 'function' ? updater(current) : updater;
      writeJSON(STORAGE_KEYS.petLiveDemoState, next);
      return next;
    });
  }, []);

  const setLocale = useCallback((nextLocale) => {
    if (nextLocale !== 'zh-CN' && nextLocale !== 'en') return;
    localStorage.setItem(STORAGE_KEYS.petLiveLocale, nextLocale);
    document.documentElement.lang = nextLocale;
    setLocaleState(nextLocale);
  }, []);

  const selectPet = useCallback((petId) => {
    updateState((current) => current.pets.some((pet) => pet.id === petId)
      ? { ...current, selectedPetId: petId }
      : current);
  }, [updateState]);

  const addWater = useCallback((petId, amount, source = 'manual') => {
    const numericAmount = Number(amount);
    if (!Number.isFinite(numericAmount) || numericAmount <= 0) return false;
    const date = new Date().toISOString().slice(0, 10);
    updateState((current) => ({
      ...current,
      waterRecords: {
        ...current.waterRecords,
        [petId]: [
          ...(current.waterRecords[petId] || []),
          { id: `${petId}-${Date.now()}`, date, amount: numericAmount, source },
        ],
      },
    }));
    return true;
  }, [updateState]);

  const addWeight = useCallback(async (petId, payload) => {
    const validation = validateWeightRecordInput(payload);
    if (!validation.success) return validation;
    const id = `${petId}-weight-${Date.now()}`;
    updateState((current) => addWeightRecordToState(current, { ...payload, petId, id }));
    return { success: true, id };
  }, [updateState]);

  const deleteWeight = useCallback(async (petId, recordId) => {
    if (!recordId) return { success: false, messageKey: 'weightRecordMissing' };
    updateState((current) => removeWeightRecordFromState(current, { petId, recordId }));
    return { success: true };
  }, [updateState]);

  const toggleDietRecord = useCallback((petId, recordId) => {
    updateState((current) => toggleDietRecordInState(current, { petId, recordId }));
  }, [updateState]);

  const updateDevice = useCallback((deviceId, updates) => {
    updateState((current) => ({
      ...current,
      devices: current.devices.map((device) => device.id === deviceId ? { ...device, ...updates } : device),
    }));
  }, [updateState]);

  const addDevice = useCallback(() => {
    updateState((current) => current.devices.some((device) => device.id === 'freshcook-02') ? current : ({
      ...current,
      devices: [...current.devices, {
        id: 'freshcook-02',
        name: 'PetLive FreshCook 02',
        online: true,
        status: 'ready',
        mode: 'standard',
        remaining: 0,
        usableCapacityGrams: 1600,
      }],
    }));
  }, [updateState]);

  const toggleCommunity = useCallback((kind, postId) => {
    if (kind !== 'liked' && kind !== 'saved') return;
    updateState((current) => {
      const values = current.community[kind];
      const next = values.includes(postId) ? values.filter((id) => id !== postId) : [...values, postId];
      return { ...current, community: { ...current.community, [kind]: next } };
    });
  }, [updateState]);

  const updateOnboardingDraft = useCallback((updates) => {
    updateState((current) => ({
      ...current,
      onboardingDraft: { ...current.onboardingDraft, ...updates },
    }));
  }, [updateState]);

  const addPet = useCallback((pet) => {
    updateState((current) => ({
      ...current,
      pets: [...current.pets, pet],
      selectedPetId: pet.id,
      waterRecords: { ...current.waterRecords, [pet.id]: [] },
      weightRecords: { ...current.weightRecords, [pet.id]: [] },
      dietRecords: { ...current.dietRecords, [pet.id]: [] },
      onboardingDraft: createPetLiveFixture().onboardingDraft,
    }));
  }, [updateState]);

  const updatePetBirthDate = useCallback((petId, birthDate) => {
    const ageMonths = ageMonthsFromBirthDate(birthDate);
    if (ageMonths === null) return false;
    updateState((current) => current.pets.some((pet) => pet.id === petId) ? {
      ...current,
      pets: current.pets.map((pet) => pet.id === petId ? { ...pet, birthDate, ageMonths } : pet),
    } : current);
    return true;
  }, [updateState]);

  const resetDemo = useCallback(() => {
    clearAgentThreads();
    updateState(createPetLiveFixture());
  }, [updateState]);

  const selectedPet = state.pets.find((pet) => pet.id === state.selectedPetId) || state.pets[0];
  const t = useCallback((key, variables) => translate(locale, key, variables), [locale]);
  const value = useMemo(() => ({
    ...state,
    locale,
    selectedPet,
    t,
    setLocale,
    selectPet,
    addWater,
    addWeight,
    deleteWeight,
    toggleDietRecord,
    updateDevice,
    addDevice,
    toggleCommunity,
    updateOnboardingDraft,
    addPet,
    updatePetBirthDate,
    resetDemo,
  }), [
    state,
    locale,
    selectedPet,
    t,
    setLocale,
    selectPet,
    addWater,
    addWeight,
    deleteWeight,
    toggleDietRecord,
    updateDevice,
    addDevice,
    toggleCommunity,
    updateOnboardingDraft,
    addPet,
    updatePetBirthDate,
    resetDemo,
  ]);

  return <PetLiveContext.Provider value={value}>{children}</PetLiveContext.Provider>;
}
