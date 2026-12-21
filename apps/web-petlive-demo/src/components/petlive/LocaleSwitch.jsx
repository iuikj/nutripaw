import { usePetLive } from '../../hooks/usePetLive';

export default function LocaleSwitch({ compact = false, onLocaleChange }) {
  const { locale, setLocale } = usePetLive();
  return (
    <div className={`inline-flex items-center rounded-full bg-white/70 p-1 shadow-sm ring-1 ring-black/5 backdrop-blur ${compact ? 'text-[11px]' : 'text-xs'}`}>
      {['zh-CN', 'en'].map((option) => (
        <button
          aria-pressed={locale === option}
          aria-label={option === 'zh-CN' ? '中文' : 'English'}
          className={`min-h-11 min-w-11 cursor-pointer rounded-full px-3 font-bold transition-colors duration-200 focus-visible:ring-2 focus-visible:ring-[#61766a] focus-visible:ring-offset-1 ${locale === option ? 'bg-[#2f3a34] text-white shadow-sm' : 'text-[#655f58] hover:bg-white/80'}`}
          key={option}
          onClick={() => { setLocale(option); onLocaleChange?.(option); }}
          type="button"
        >
          {option === 'zh-CN' ? '中' : 'EN'}
        </button>
      ))}
    </div>
  );
}
