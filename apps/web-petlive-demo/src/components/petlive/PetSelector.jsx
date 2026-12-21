import { Plus } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { usePetLive } from '../../hooks/usePetLive';

export default function PetSelector({ onSelect }) {
  const navigate = useNavigate();
  const { pets, selectedPetId, selectPet, t } = usePetLive();
  return (
    <div className="no-scrollbar flex gap-3 overflow-x-auto pb-1">
      {pets.map((pet) => (
        <button aria-pressed={selectedPetId === pet.id} className="flex shrink-0 cursor-pointer flex-col items-center gap-1.5 rounded-[20px] focus-visible:ring-2 focus-visible:ring-[#61766a] focus-visible:ring-offset-2" key={pet.id} onClick={() => { onSelect?.(pet.id); selectPet(pet.id); }} type="button">
          <span className={`grid size-14 place-items-center overflow-hidden rounded-[20px] bg-white p-1 shadow-sm transition ${selectedPetId === pet.id ? 'ring-2 ring-[#7f9588] ring-offset-2 ring-offset-[#f2f0eb]' : 'opacity-70'}`}>
            <img alt={pet.name} className="size-full rounded-[16px] object-contain" src={pet.photo} />
          </span>
          <span className="max-w-16 truncate text-[11px] font-bold">{pet.name}</span>
        </button>
      ))}
      <button className="flex shrink-0 cursor-pointer flex-col items-center gap-1.5 rounded-[20px] focus-visible:ring-2 focus-visible:ring-[#61766a] focus-visible:ring-offset-2" onClick={() => navigate('/petlive/onboarding/1')} type="button">
        <span className="grid size-14 place-items-center rounded-[20px] border border-dashed border-[#a99d8e] bg-white/40 text-[#796d60]">
          <Plus className="size-5" />
        </span>
        <span className="text-[11px] font-bold">{t('addPet')}</span>
      </button>
    </div>
  );
}
