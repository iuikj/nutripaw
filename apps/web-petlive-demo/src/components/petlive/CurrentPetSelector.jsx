import { Check, ChevronDown, Plus, X } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import {
  Drawer,
  DrawerClose,
  DrawerHeader,
  DrawerPanel,
  DrawerPopup,
  DrawerTitle,
} from '../ui/drawer';
import { useState } from 'react';
import { usePetLive } from '../../hooks/usePetLive';

export default function CurrentPetSelector({
  avatarOnly = false,
  className = '',
  compact = false,
  onSelect,
  showAddPet = true,
}) {
  const navigate = useNavigate();
  const { pets, selectedPet, selectedPetId, selectPet, t } = usePetLive();
  const [open, setOpen] = useState(false);

  const choosePet = (petId) => {
    selectPet(petId);
    onSelect?.(petId);
    setOpen(false);
  };

  const triggerProps = {
    'aria-expanded': open,
    'aria-haspopup': 'dialog',
    'aria-label': t('openPetSelector', { name: selectedPet.name }),
    onClick: () => setOpen(true),
    type: 'button',
  };

  return (
    <>
      {avatarOnly ? (
        <button
          {...triggerProps}
          className={`petlive-control relative grid size-12 shrink-0 cursor-pointer place-items-center rounded-full border border-petlive-rule bg-petlive-paper-raised shadow-petlive-raised ${className}`}
        >
          <span className="grid size-10.5 place-items-center overflow-hidden rounded-full bg-petlive-paper-2">
            <img alt="" className="size-full object-contain" src={selectedPet.photo} />
          </span>
          <span aria-hidden className="absolute -bottom-0.5 -right-0.5 grid size-4.5 place-items-center rounded-full border border-petlive-rule bg-petlive-paper-raised text-petlive-muted shadow-petlive-raised">
            <ChevronDown className="size-3" />
          </span>
        </button>
      ) : (
        <button
          {...triggerProps}
          className={`petlive-control inline-flex min-w-0 items-center rounded-full border border-petlive-rule bg-petlive-paper-raised text-left shadow-petlive-raised ${compact ? 'h-11 max-w-[148px] gap-2 py-1 pl-1 pr-2' : 'min-h-14 max-w-full gap-3 py-1.5 pl-1.5 pr-3'} ${className}`}
        >
          <span className={`grid shrink-0 place-items-center overflow-hidden rounded-full bg-petlive-paper-2 ${compact ? 'size-9' : 'size-11'}`}>
            <img alt="" className="size-full object-contain" src={selectedPet.photo} />
          </span>
          <span className="min-w-0 flex-1 truncate text-sm font-extrabold">{selectedPet.name}</span>
          <ChevronDown aria-hidden className="size-4 shrink-0 text-petlive-muted" />
        </button>
      )}

      <Drawer onOpenChange={setOpen} open={open} position="bottom">
        <DrawerPopup className="mx-auto max-w-[430px] rounded-t-petlive-hero bg-petlive-paper-raised text-petlive-ink" showBar>
          <DrawerHeader className="grid grid-cols-[minmax(0,1fr)_44px] items-center gap-3 px-5 pb-3 pt-6">
            <DrawerTitle className="text-left text-lg font-black">{t('selectPetTitle')}</DrawerTitle>
            <DrawerClose
              aria-label={t('close')}
              className="petlive-control grid size-11 place-items-center rounded-full bg-petlive-paper-2"
            >
              <X className="size-5" />
            </DrawerClose>
          </DrawerHeader>
          <DrawerPanel className="space-y-2 px-5 pb-[max(24px,env(safe-area-inset-bottom))] pt-1" scrollable={false}>
            {pets.map((pet) => {
              const selected = pet.id === selectedPetId;
              return (
                <button
                  aria-pressed={selected}
                  className={`petlive-control grid min-h-16 w-full grid-cols-[48px_minmax(0,1fr)_24px] items-center gap-3 rounded-petlive-surface px-3 py-2 text-left ${selected ? 'bg-petlive-moss-soft' : 'bg-petlive-paper-2'}`}
                  key={pet.id}
                  onClick={() => choosePet(pet.id)}
                  type="button"
                >
                  <span className="grid size-12 place-items-center overflow-hidden rounded-full bg-petlive-paper-raised">
                    <img alt="" className="size-full object-contain" src={pet.photo} />
                  </span>
                  <span className="min-w-0">
                    <strong className="block truncate text-sm font-extrabold">{pet.name}</strong>
                    <span className="mt-1 block truncate text-xs text-petlive-muted">{pet.breed}</span>
                  </span>
                  {selected ? <Check aria-hidden className="size-5 text-petlive-moss" /> : null}
                </button>
              );
            })}
            {showAddPet ? (
              <button
                className="petlive-control flex min-h-14 w-full items-center gap-3 rounded-petlive-surface border border-dashed border-petlive-rule-2 px-4 text-sm font-extrabold"
                onClick={() => {
                  setOpen(false);
                  navigate('/petlive/onboarding/1');
                }}
                type="button"
              >
                <span className="grid size-9 place-items-center rounded-full bg-petlive-paper-2"><Plus className="size-4" /></span>
                {t('addPet')}
              </button>
            ) : null}
          </DrawerPanel>
        </DrawerPopup>
      </Drawer>
    </>
  );
}
