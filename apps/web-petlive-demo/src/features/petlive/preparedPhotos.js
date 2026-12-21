const onboardingPhoto = (name) => new URL(`../../../assets/petlive/onboarding/${name}`, import.meta.url).href;

export const preparedPetPhotos = Object.freeze([
  {
    id: 'generated-peter-ragdoll',
    species: 'cat',
    breed: 'Ragdoll',
    breedKey: 'preparedBreedRagdoll',
    characterKey: 'peter',
    src: onboardingPhoto('peter-real-avatar.png'),
    altKey: 'preparedPhotoPeterAlt',
    source: 'openai-imagegen',
  },
  {
    id: 'generated-british-shorthair',
    species: 'cat',
    breed: 'British Shorthair',
    breedKey: 'preparedBreedBritishShorthair',
    characterKey: 'british-shorthair',
    src: onboardingPhoto('british-shorthair-real-avatar.png'),
    altKey: 'preparedPhotoBritishShorthairAlt',
    source: 'openai-imagegen',
  },
  {
    id: 'generated-xiaojimao-golden',
    species: 'dog',
    breed: 'Golden Retriever',
    breedKey: 'preparedBreedGoldenRetriever',
    characterKey: 'xiaojimao',
    src: onboardingPhoto('xiaojimao-real-avatar.png'),
    altKey: 'preparedPhotoXiaojimaoAlt',
    source: 'openai-imagegen',
  },
  {
    id: 'generated-shiba-inu',
    species: 'dog',
    breed: 'Shiba Inu',
    breedKey: 'preparedBreedShibaInu',
    characterKey: 'shiba-inu',
    src: onboardingPhoto('shiba-inu-real-avatar.png'),
    altKey: 'preparedPhotoShibaInuAlt',
    source: 'openai-imagegen',
  },
  {
    id: 'generated-corgi',
    species: 'dog',
    breed: 'Pembroke Welsh Corgi',
    breedKey: 'preparedBreedCorgi',
    characterKey: 'corgi',
    src: onboardingPhoto('corgi-real-avatar.png'),
    altKey: 'preparedPhotoCorgiAlt',
    source: 'openai-imagegen',
  },
]);

export const preparedPetPortraits = Object.freeze(
  Object.fromEntries(preparedPetPhotos.map((photo) => [photo.characterKey, photo.src])),
);

export function getPreparedPhotos(species) {
  const filtered = preparedPetPhotos.filter((photo) => photo.species === species);
  return filtered.length ? filtered : preparedPetPhotos.filter((photo) => photo.species === 'cat');
}

export function findPreparedPhoto(photoSourceId) {
  return preparedPetPhotos.find((photo) => photo.id === photoSourceId) || null;
}
