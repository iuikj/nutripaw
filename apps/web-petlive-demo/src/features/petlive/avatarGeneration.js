import { petCharacterPoseSets } from './characterAssets.js';

const directions = ['natural', 'playful', 'accessory'];

export function createCuratedPoseBatch({ photo, pet, characterKey, batchId = 1 }) {
  const speciesFallback = pet?.species === 'cat'
    ? 'peter'
    : pet?.species === 'dog'
      ? 'xiaojimao'
      : null;
  const curated = petCharacterPoseSets[characterKey] || petCharacterPoseSets[speciesFallback] || null;

  return directions.map((direction, index) => ({
    id: `generated-${batchId}-${direction}`,
    direction,
    hero: curated?.[index]?.hero || photo,
    drawerEdge: curated?.[index]?.drawerEdge || photo,
    batchId: String(batchId),
    variantIndex: index,
    source: 'curated-fallback',
  }));
}

export async function generatePoseSetBatch({ photo, pet, characterKey, batchId = 1 }) {
  return createCuratedPoseBatch({ photo, pet, characterKey, batchId });
}
