import { Check, X } from 'lucide-react';
import {
  Drawer,
  DrawerClose,
  DrawerHeader,
  DrawerPanel,
  DrawerPopup,
  DrawerTitle,
} from '../ui/drawer';

export default function PreparedPhotoPicker({ open, onOpenChange, onSelect, photos, selectedId, t }) {
  return (
    <Drawer onOpenChange={onOpenChange} open={open} position="bottom">
      <DrawerPopup className="mx-auto max-w-[430px] rounded-t-petlive-hero bg-petlive-paper-raised text-petlive-ink" showBar>
        <DrawerHeader className="grid grid-cols-[44px_minmax(0,1fr)_44px] items-center gap-3 px-5 pb-3 pt-6">
          <span aria-hidden className="size-11" />
          <div className="min-w-0 text-center">
            <DrawerTitle className="text-lg font-black">{t('photoPickerTitle')}</DrawerTitle>
            <p className="mt-1 text-xs text-petlive-muted">{t('photoPickerHint')}</p>
          </div>
          <DrawerClose aria-label={t('close')} className="petlive-control grid size-11 place-items-center rounded-full bg-petlive-paper-2">
            <X className="size-5" />
          </DrawerClose>
        </DrawerHeader>
        <DrawerPanel className="px-3 pb-[max(24px,env(safe-area-inset-bottom))] pt-2" scrollable={false}>
          <div className="grid grid-cols-3 gap-1.5">
            {photos.map((photo) => {
              const selected = photo.id === selectedId;
              return (
                <button
                  aria-label={t(photo.altKey)}
                  aria-pressed={selected}
                  className="petlive-control relative aspect-square min-h-24 overflow-hidden rounded-[18px] bg-petlive-paper-2"
                  key={photo.id}
                  onClick={() => onSelect(photo)}
                  type="button"
                >
                  <img alt={t(photo.altKey)} className="size-full object-cover" src={photo.src} />
                  <span aria-hidden className="absolute inset-x-0 bottom-0 bg-linear-to-t from-black/75 via-black/35 to-transparent px-2 pb-2 pt-6 text-left text-[10px] font-black leading-tight text-white">
                    {t(photo.breedKey)}
                  </span>
                  {selected ? (
                    <span className="absolute right-2 top-2 grid size-7 place-items-center rounded-full bg-petlive-ink text-petlive-paper-raised shadow-petlive-raised">
                      <Check className="size-4" />
                    </span>
                  ) : null}
                </button>
              );
            })}
          </div>
        </DrawerPanel>
      </DrawerPopup>
    </Drawer>
  );
}
