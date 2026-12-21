const toWholeNumber = (value, fallback = 0) => {
  const numeric = Number(value);
  return Number.isFinite(numeric) ? Math.max(0, Math.trunc(numeric)) : fallback;
};

export const CANDIDATE_REVEAL_DELAYS_MS = Object.freeze([400, 800, 1200]);

export function getCandidateRevealDelays(reducedMotion = false) {
  return reducedMotion ? [0, 0, 0] : [...CANDIDATE_REVEAL_DELAYS_MS];
}

export function totalAgeMonths(ageYears, ageRemainderMonths) {
  return toWholeNumber(ageYears) * 12 + Math.min(11, toWholeNumber(ageRemainderMonths));
}

export function ageMonthsFromBirthDate(birthDate, now = new Date()) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(birthDate || '')) return null;
  const [year, month, day] = birthDate.split('-').map(Number);
  const date = new Date(year, month - 1, day);
  if (date.getFullYear() !== year || date.getMonth() !== month - 1 || date.getDate() !== day || date > now) return null;
  const monthDifference = (now.getFullYear() - year) * 12 + now.getMonth() - (month - 1);
  return Math.max(0, monthDifference - (now.getDate() < day ? 1 : 0));
}

export function ageFromBirth(identity = {}, now = new Date()) {
  const birthYear = toWholeNumber(identity.birthYear);
  const birthMonth = toWholeNumber(identity.birthMonth);
  if (!birthYear || birthMonth < 1 || birthMonth > 12) {
    return { ageYears: 0, ageRemainderMonths: 0 };
  }

  const currentMonthIndex = now.getFullYear() * 12 + now.getMonth();
  const birthMonthIndex = birthYear * 12 + birthMonth - 1;
  const ageMonths = Math.max(0, currentMonthIndex - birthMonthIndex);
  return {
    ageYears: Math.floor(ageMonths / 12),
    ageRemainderMonths: ageMonths % 12,
  };
}

export function getOnboardingAge(identity = {}, now = new Date()) {
  const hasAgeDraft = identity.ageYears !== undefined || identity.ageRemainderMonths !== undefined;
  if (hasAgeDraft) {
    return {
      ageYears: Math.min(30, toWholeNumber(identity.ageYears)),
      ageRemainderMonths: Math.min(11, toWholeNumber(identity.ageRemainderMonths)),
    };
  }
  return ageFromBirth(identity, now);
}

export function birthFromAge(ageYears, ageRemainderMonths, now = new Date()) {
  const monthsToSubtract = totalAgeMonths(ageYears, ageRemainderMonths);
  const currentMonthIndex = now.getFullYear() * 12 + now.getMonth();
  const birthMonthIndex = currentMonthIndex - monthsToSubtract;
  return {
    birthYear: Math.floor(birthMonthIndex / 12),
    birthMonth: (birthMonthIndex % 12) + 1,
  };
}

export function createAgeDraft(ageYears, ageRemainderMonths, now = new Date()) {
  const normalizedYears = Math.min(30, toWholeNumber(ageYears));
  const normalizedMonths = Math.min(11, toWholeNumber(ageRemainderMonths));
  return {
    ageYears: normalizedYears,
    ageRemainderMonths: normalizedMonths,
    ...birthFromAge(normalizedYears, normalizedMonths, now),
  };
}
