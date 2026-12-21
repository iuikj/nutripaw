import { useContext } from 'react';
import PetLiveContext from '../context/PetLiveContextValue';

export function usePetLive() {
  const context = useContext(PetLiveContext);
  if (!context) {
    throw new Error('usePetLive must be used within a PetLiveProvider');
  }
  return context;
}

