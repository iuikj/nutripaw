import { PawPrint } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { Button } from '../components/ui/button';
import { petLiveProductAssets } from '../features/petlive/productAssets';
import { usePetLive } from '../hooks/usePetLive';

export default function DemoLoginPage() {
  const navigate = useNavigate();
  const { t } = usePetLive();

  return (
    <main className="petlive-surface relative flex min-h-[100dvh] items-center overflow-hidden bg-petlive-paper px-6 py-10 text-petlive-ink">
      <img alt="" aria-hidden="true" className="absolute inset-0 size-full object-cover object-center" src={petLiveProductAssets.loginBackground} />
      <div className="absolute inset-0 bg-petlive-paper/18" />
      <section className="relative z-10 mx-auto w-full max-w-md text-center">
        <span className="mx-auto grid size-24 place-items-center rounded-petlive-hero bg-petlive-ink text-petlive-paper-raised shadow-petlive-sticky">
          <PawPrint className="size-11" />
        </span>
        <h1 className="mt-7 text-4xl font-black tracking-[-.06em]">PetLive</h1>
        <p className="mt-3 text-sm text-petlive-ink-2">{t('brandTagline')}</p>
        <div className="mt-8 rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised/88 p-4 shadow-petlive-sticky backdrop-blur-md">
          <Button className="petlive-control h-14 w-full rounded-petlive-surface bg-petlive-ink text-base font-black text-petlive-paper-raised" onClick={() => navigate('/', { replace: true })} type="button">
            {t('demoAccess')}
          </Button>
          <p className="mt-3 text-xs leading-5 text-petlive-muted">{t('demoAccessHint')}</p>
        </div>
      </section>
    </main>
  );
}
