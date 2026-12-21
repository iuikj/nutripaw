import { createElement } from 'react';
import { Home, Microwave, PawPrint, Soup, UserRound } from 'lucide-react';
import { Link, useLocation } from 'react-router-dom';
import { usePetLive } from '../../hooks/usePetLive';

const items = [
  { key: 'home', path: '/', icon: Home },
  { key: 'devices', path: '/devices', icon: Microwave },
  { key: 'diet', path: '/recipes', icon: Soup },
  { key: 'community', path: '/community', icon: PawPrint },
  { key: 'profile', path: '/profile', icon: UserRound },
];

export default function BottomNav() {
  const location = useLocation();
  const { t } = usePetLive();
  const isActive = (path) => path === '/' ? location.pathname === '/' : location.pathname.startsWith(path);

  return (
    <nav className="safe-area-bottom fixed inset-x-3 bottom-2 z-50 mx-auto max-w-[430px] rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised/90 px-2 py-2 shadow-petlive-sticky backdrop-blur-xl" data-parity-id="bottom-nav">
      <div className="grid grid-cols-5">
        {items.map(({ key, path, icon: Icon }) => {
          const active = isActive(path);
          return (
            <Link aria-current={active ? 'page' : undefined} aria-label={t(key)} className={`petlive-control flex min-h-14 min-w-0 flex-col items-center justify-center gap-1 rounded-petlive-surface ${active ? 'bg-petlive-ink text-petlive-paper-raised shadow-petlive-raised' : 'text-petlive-muted'}`} key={key} to={path}>
              {createElement(Icon, { className: 'size-5', strokeWidth: active ? 2.5 : 2 })}
              <span className="max-w-full whitespace-nowrap px-0.5 text-[10px] font-bold leading-none">{t(key)}</span>
            </Link>
          );
        })}
      </div>
    </nav>
  );
}
