export const STORAGE_KEYS = {
  petLiveDemoState: 'petlive_standalone_demo_state_v1',
  petLiveLocale: 'petlive_standalone_locale',
};

function getStorage() {
  return typeof window === 'undefined' ? null : window.localStorage;
}

export function readJSON(key, fallback) {
  const raw = getStorage()?.getItem(key);
  if (!raw) return fallback;
  try {
    return JSON.parse(raw);
  } catch {
    return fallback;
  }
}

export function writeJSON(key, value) {
  getStorage()?.setItem(key, JSON.stringify(value));
}
