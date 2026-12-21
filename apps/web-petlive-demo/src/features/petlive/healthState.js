const ISO_DATE_PATTERN = /^\d{4}-\d{2}-\d{2}$/;

function toTimestamp(value) {
  const time = Date.parse(`${value || ''}T00:00:00`);
  return Number.isFinite(time) ? time : 0;
}

function sortWeightRecords(records) {
  return [...records].sort((left, right) => {
    const dateDifference = toTimestamp(left.recorded_date) - toTimestamp(right.recorded_date);
    return dateDifference || String(left.id).localeCompare(String(right.id));
  });
}

function normalizeWeightRecord(record, fallbackId) {
  const weight = Number(record?.weight);
  if (!Number.isFinite(weight) || weight <= 0 || weight > 500) return null;
  if (!ISO_DATE_PATTERN.test(record?.recorded_date || '')) return null;
  return {
    id: String(record.id || fallbackId),
    recorded_date: record.recorded_date,
    weight: Math.round(weight * 10) / 10,
    notes: String(record.notes || '').slice(0, 200),
    source: record.source || 'fixture',
  };
}

function normalizeDietRecord(record, fallbackRecord) {
  if (!record || typeof record !== 'object') return fallbackRecord;
  if (fallbackRecord) return { ...fallbackRecord, isCompleted: Boolean(record.isCompleted) };
  return {
    ...record,
    details: {
      ...record.details,
      nutrition: { ...record.details?.nutrition },
      ingredients: Array.isArray(record.details?.ingredients)
        ? record.details.ingredients
        : [],
    },
    isCompleted: Boolean(record.isCompleted),
  };
}

function normalizeOnboardingDraft(value, fallback) {
  if (!value || typeof value !== 'object') return fallback;
  const candidates = Array.isArray(value.candidates)
    && value.candidates.length === 3
    && value.candidates.every((candidate) => candidate?.id && candidate?.hero && candidate?.drawerEdge)
    ? value.candidates
    : [];
  const selectedCandidateId = candidates.some((candidate) => candidate.id === value.selectedCandidateId)
    ? value.selectedCandidateId
    : null;
  return {
    ...fallback,
    step: Math.min(3, Math.max(1, Number(value.step) || 1)),
    identity: value.identity && typeof value.identity === 'object' ? value.identity : {},
    health: {
      ...(value.health && typeof value.health === 'object' ? value.health : {}),
      personality: Array.isArray(value.health?.personality) ? value.health.personality : [],
    },
    photo: typeof value.photo === 'string' && value.photo ? value.photo : null,
    photoSourceId: typeof value.photoSourceId === 'string' && value.photoSourceId ? value.photoSourceId : null,
    candidates,
    selectedCandidateId,
  };
}

function recordsFromLegacyWeights(values, fallbackRecords, petId) {
  if (!Array.isArray(values)) return [];
  return values
    .map((weight, index) => normalizeWeightRecord({
      id: `${petId}-migrated-weight-${index + 1}`,
      recorded_date: fallbackRecords[index]?.recorded_date || fallbackRecords.at(-1)?.recorded_date,
      weight,
      source: 'migrated',
    }, `${petId}-migrated-weight-${index + 1}`))
    .filter(Boolean);
}

export function latestWeightRecord(records = []) {
  return sortWeightRecords(records).at(-1) || null;
}

export function validateWeightRecordInput(payload) {
  const weight = Number(payload?.weight);
  if (!Number.isFinite(weight) || weight <= 0 || weight > 500) {
    return { success: false, messageKey: 'invalidWeight' };
  }
  if (!ISO_DATE_PATTERN.test(payload?.recorded_date || '')) {
    return { success: false, messageKey: 'invalidRecordDate' };
  }
  return { success: true };
}

export function migratePetLiveState(stored, fallback) {
  if (!stored || typeof stored !== 'object') return fallback;

  const fallbackPets = new Map(fallback.pets.map((pet) => [pet.id, pet]));
  const pets = Array.isArray(stored.pets) && stored.pets.length
    ? stored.pets.map((pet) => {
      const curatedPet = fallbackPets.get(pet.id);
      return {
        ...curatedPet,
        ...pet,
        photo: curatedPet?.photo || pet.photo,
        poseSets: curatedPet?.poseSets || pet.poseSets,
        profileWeight: Number(pet.profileWeight ?? pet.weight) || 0,
      };
    })
    : fallback.pets;
  const weightRecords = {};
  const dietRecords = {};

  for (const pet of pets) {
    const fallbackWeights = fallback.weightRecords[pet.id] || [];
    const storedWeights = Array.isArray(stored.weightRecords?.[pet.id])
      ? stored.weightRecords[pet.id]
      : recordsFromLegacyWeights(stored.weights?.[pet.id], fallbackWeights, pet.id);
    weightRecords[pet.id] = sortWeightRecords(
      (storedWeights.length ? storedWeights : fallbackWeights)
        .map((record, index) => {
          const curatedRecord = fallbackWeights.find((candidate) => candidate.id === record.id);
          return normalizeWeightRecord(curatedRecord ? { ...record, notes: curatedRecord.notes, source: curatedRecord.source } : record, `${pet.id}-weight-${index + 1}`);
        })
        .filter(Boolean),
    );

    const fallbackMeals = fallback.dietRecords[pet.id] || [];
    const storedMeals = Array.isArray(stored.dietRecords?.[pet.id]) ? stored.dietRecords[pet.id] : [];
    dietRecords[pet.id] = fallbackMeals.map((fallbackMeal) => {
      const storedMeal = storedMeals.find((meal) => meal.id === fallbackMeal.id);
      return normalizeDietRecord(storedMeal, fallbackMeal);
    });
  }

  const normalizedPets = pets.map((pet) => {
    const latest = latestWeightRecord(weightRecords[pet.id]);
    const meals = dietRecords[pet.id] || [];
    return {
      ...pet,
      weight: latest?.weight ?? pet.profileWeight ?? pet.weight ?? 0,
      mealProgress: meals.filter((meal) => meal.isCompleted).length,
      mealGoal: meals.length || pet.mealGoal || 0,
    };
  });

  const { weights: _legacyWeights, ...rest } = stored;
  const fallbackDevices = new Map(fallback.devices.map((device) => [device.id, device]));
  const devices = Array.isArray(stored.devices)
    ? stored.devices.map((device) => ({ ...fallbackDevices.get(device.id), ...device }))
    : fallback.devices;
  void _legacyWeights;
  return {
    ...fallback,
    ...rest,
    version: fallback.version,
    pets: normalizedPets,
    selectedPetId: normalizedPets.some((pet) => pet.id === stored.selectedPetId)
      ? stored.selectedPetId
      : normalizedPets[0]?.id,
    waterRecords: { ...fallback.waterRecords, ...(stored.waterRecords || {}) },
    weightRecords,
    dietRecords,
    devices,
    community: { ...fallback.community, ...(stored.community || {}) },
    onboardingDraft: normalizeOnboardingDraft(stored.onboardingDraft, fallback.onboardingDraft),
  };
}

export function addWeightRecordToState(state, { petId, id, weight, recorded_date, notes = '', source = 'manual' }) {
  if (!state.pets.some((pet) => pet.id === petId)) return state;
  const validation = validateWeightRecordInput({ weight, recorded_date });
  if (!validation.success) return state;

  const record = normalizeWeightRecord({ id, weight, recorded_date, notes, source }, id);
  const records = sortWeightRecords([...(state.weightRecords[petId] || []), record]);
  const latest = latestWeightRecord(records);
  return {
    ...state,
    weightRecords: { ...state.weightRecords, [petId]: records },
    pets: state.pets.map((pet) => pet.id === petId ? { ...pet, weight: latest?.weight ?? pet.weight } : pet),
  };
}

export function removeWeightRecordFromState(state, { petId, recordId }) {
  if (!state.pets.some((pet) => pet.id === petId)) return state;
  const currentRecords = state.weightRecords[petId] || [];
  if (!currentRecords.some((record) => record.id === recordId)) return state;

  const records = currentRecords.filter((record) => record.id !== recordId);
  const latest = latestWeightRecord(records);
  return {
    ...state,
    weightRecords: { ...state.weightRecords, [petId]: records },
    pets: state.pets.map((pet) => pet.id === petId
      ? { ...pet, weight: latest?.weight ?? pet.profileWeight ?? pet.weight }
      : pet),
  };
}

export function toggleDietRecordInState(state, { petId, recordId }) {
  if (!state.pets.some((pet) => pet.id === petId)) return state;
  const currentRecords = state.dietRecords[petId] || [];
  if (!currentRecords.some((record) => record.id === recordId)) return state;

  const records = currentRecords.map((record) => record.id === recordId
    ? { ...record, isCompleted: !record.isCompleted }
    : record);
  return {
    ...state,
    dietRecords: { ...state.dietRecords, [petId]: records },
    pets: state.pets.map((pet) => pet.id === petId ? {
      ...pet,
      mealProgress: records.filter((record) => record.isCompleted).length,
      mealGoal: records.length,
    } : pet),
  };
}
