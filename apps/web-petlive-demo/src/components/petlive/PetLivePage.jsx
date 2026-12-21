import { ChevronLeft } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { usePetLive } from '../../hooks/usePetLive';

export default function PetLivePage({ children, title, subtitle, headerDetail = null, back = false, onBack, action = null, className = '', contentClassName = '' }) {
  const navigate = useNavigate();
  const { t } = usePetLive();
  const centeredHeaderDetail = back && headerDetail;
  return (
    <main className={`petlive-surface min-h-[100dvh] bg-petlive-paper pb-32 text-petlive-ink ${className}`}>
      <header
        className="petlive-frosted-header sticky top-0 z-30 px-5 pb-4"
        style={{ paddingTop: 'calc(env(safe-area-inset-top, 0px) + 12px)' }}
      >
        <div className={`mx-auto w-full max-w-[430px] items-start gap-3 ${back ? 'grid grid-cols-[44px_minmax(0,1fr)_44px]' : 'flex'}`}>
          {back ? (
            <button aria-label={t('back')} className="petlive-control grid size-11 shrink-0 place-items-center rounded-full bg-petlive-paper-raised shadow-petlive-raised" onClick={onBack || (() => navigate(-1))} type="button">
              <ChevronLeft className="size-5" />
            </button>
          ) : null}
          <div className={`min-w-0 flex-1 ${back ? 'text-center' : ''}`}>
            {centeredHeaderDetail ? (
              <div className="flex h-11 items-center justify-center">{headerDetail}</div>
            ) : (
              <>
                <h1 className="text-lg font-semibold leading-6 tracking-[-0.02em]">{title}</h1>
                {headerDetail ? <div className="mt-2 flex justify-center">{headerDetail}</div> : null}
                {subtitle ? <p className="mt-1 line-clamp-2 [overflow-wrap:anywhere] text-xs leading-4 text-petlive-muted">{subtitle}</p> : null}
              </>
            )}
          </div>
          {action ? <div className={`shrink-0 ${back ? 'col-start-3 row-start-1' : ''}`}>{action}</div> : back ? <span aria-hidden className="size-11" /> : null}
        </div>
        {centeredHeaderDetail ? (
          <div className="mx-auto mt-1 w-full max-w-[430px] px-14 text-center">
            <h1 className="text-lg font-semibold leading-6 tracking-[-0.02em]">{title}</h1>
            {subtitle ? <p className="mt-1 line-clamp-2 [overflow-wrap:anywhere] text-xs leading-4 text-petlive-muted">{subtitle}</p> : null}
          </div>
        ) : null}
      </header>
      <div className={`mx-auto w-full max-w-[430px] px-5 pt-6 ${contentClassName}`}>{children}</div>
    </main>
  );
}
