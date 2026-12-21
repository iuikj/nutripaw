export const HOME_DRAWER_SNAPS = Object.freeze([0.42, 1]);

export function normalizeHomeDrawerSnap(value) {
  return Number(value) === HOME_DRAWER_SNAPS[1]
    ? HOME_DRAWER_SNAPS[1]
    : HOME_DRAWER_SNAPS[0];
}
