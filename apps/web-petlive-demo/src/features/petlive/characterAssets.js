const asset = (name) => new URL(`../../../assets/petlive/characters/${name}.png`, import.meta.url).href;

const makePoseSet = (petId, direction, assetDirection = direction) => ({
  id: `${petId}-${direction}`,
  direction,
  hero: asset(`${petId}-${assetDirection}-hero`),
  drawerEdge: asset(`${petId}-${assetDirection}-drawer`),
  source: 'curated-imagegen',
});

export const petCharacterPoseSets = {
  peter: [
    makePoseSet('peter', 'natural'),
    makePoseSet('peter', 'playful'),
    makePoseSet('peter', 'accessory', 'cozy'),
  ],
  xiaojimao: [
    makePoseSet('xiaojimao', 'natural'),
    makePoseSet('xiaojimao', 'playful'),
    makePoseSet('xiaojimao', 'accessory', 'cozy'),
  ],
  'british-shorthair': [
    makePoseSet('british-shorthair', 'natural'),
    makePoseSet('british-shorthair', 'playful'),
    makePoseSet('british-shorthair', 'accessory'),
  ],
  'shiba-inu': [
    makePoseSet('shiba-inu', 'natural'),
    makePoseSet('shiba-inu', 'playful'),
    makePoseSet('shiba-inu', 'accessory'),
  ],
  corgi: [
    makePoseSet('corgi', 'natural'),
    makePoseSet('corgi', 'playful'),
    makePoseSet('corgi', 'accessory'),
  ],
};

export const petCharacterHero = {
  peter: petCharacterPoseSets.peter[0].hero,
  xiaojimao: petCharacterPoseSets.xiaojimao[1].hero,
  'british-shorthair': petCharacterPoseSets['british-shorthair'][0].hero,
  'shiba-inu': petCharacterPoseSets['shiba-inu'][1].hero,
  corgi: petCharacterPoseSets.corgi[1].hero,
};
