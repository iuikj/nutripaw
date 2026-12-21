import { createElement } from 'react';
import { Bell, ChevronRight, CircleHelp, LogOut, PawPrint, RefreshCcw, Router, ShieldCheck, Sparkles, UsersRound } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import LocaleSwitch from '../../components/petlive/LocaleSwitch';
import PetBirthDatePicker from '../../components/petlive/PetBirthDatePicker';
import PetLivePage from '../../components/petlive/PetLivePage';
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogPopup,
  AlertDialogTitle,
  AlertDialogTrigger,
} from '../../components/ui/alert-dialog';
import { Button } from '../../components/ui/button';
import { petLiveProductAssets } from '../../features/petlive/productAssets';
import { usePetLive } from '../../hooks/usePetLive';
import { showToast } from '../../utils/toast';

const settings = [
  { key: 'notifications', icon: Bell },
  { key: 'privacy', icon: ShieldCheck },
  { key: 'family', icon: UsersRound },
  { key: 'help', icon: CircleHelp },
];

const profilePageCopy = {
  en: {
    ownerAlt: 'PetLive member portrait',
    currentPet: 'Current pet profile',
    birthday: 'Birthday',
    birthdaySaved: 'Birthday updated.',
    birthdayFailed: 'Birthday could not be updated.',
    age: (months) => {
      const years = Math.floor(months / 12);
      const remainder = months % 12;
      if (!years) return `${remainder} months old`;
      return remainder ? `${years} yr ${remainder} mo` : `${years} years old`;
    },
  },
  'zh-CN': {
    ownerAlt: 'PetLive 用户头像',
    currentPet: '当前宠物档案',
    birthday: '生日',
    birthdaySaved: '生日已更新。',
    birthdayFailed: '生日更新失败。',
    age: (months) => {
      const years = Math.floor(months / 12);
      const remainder = months % 12;
      if (!years) return `${remainder} 个月`;
      return remainder ? `${years} 岁 ${remainder} 个月` : `${years} 岁`;
    },
  },
};

function ProfileCounter({ icon: Icon, label, value }) {
  return (
    <div className="rounded-petlive-surface border border-petlive-rule bg-petlive-paper-raised/72 px-3 py-2.5 shadow-[inset_0_1px_0_color-mix(in_oklch,var(--color-paper-raised)_90%,transparent)] backdrop-blur-sm">
      <div className="flex items-center justify-between gap-2">
        {createElement(Icon, { 'aria-hidden': true, className: 'size-3.5 text-petlive-muted' })}
        <strong className="petlive-data text-lg leading-none">{value}</strong>
      </div>
      <p className="mt-2 truncate text-[10px] font-semibold text-petlive-muted">{label}</p>
    </div>
  );
}

export default function ProfilePage() {
  const navigate = useNavigate();
  const { devices, locale, pets, resetDemo, selectedPet, t, updatePetBirthDate } = usePetLive();
  const copy = profilePageCopy[locale] || profilePageCopy.en;

  const saveBirthDate = (birthDate) => {
    const saved = updatePetBirthDate(selectedPet.id, birthDate);
    showToast[saved ? 'success' : 'error'](saved ? copy.birthdaySaved : copy.birthdayFailed);
  };

  return (
    <PetLivePage action={<LocaleSwitch compact />} subtitle={t('profileSubtitle')} title={t('profile')}>
      <section className="relative pb-2" data-profile-owner>
        <div className="flex items-center gap-5">
          <span className="relative grid size-24 shrink-0 place-items-center" data-profile-owner-avatar>
            <img
              alt=""
              aria-hidden="true"
              className="absolute -inset-2 size-[calc(100%+16px)] scale-110 rounded-[38%] object-cover opacity-45 blur-xl saturate-110 [mask-image:radial-gradient(ellipse_72%_76%_at_50%_48%,#000_38%,transparent_100%)]"
              src={petLiveProductAssets.ownerAvatar}
            />
            <img
              alt={copy.ownerAlt}
              className="relative size-24 rounded-[34%] object-cover [mask-image:radial-gradient(ellipse_72%_78%_at_50%_48%,#000_55%,rgb(0_0_0/.78)_76%,transparent_100%)]"
              height="96"
              src={petLiveProductAssets.ownerAvatar}
              width="96"
            />
          </span>
          <div className="min-w-0 pt-1">
            <h2 className="text-2xl font-semibold tracking-[-0.035em]">{t('profileGuest')}</h2>
            <p className="mt-1.5 max-w-48 text-xs leading-5 text-petlive-muted">{t('profileHousehold')}</p>
          </div>
        </div>

        <div className="ml-auto mt-2 grid w-[232px] grid-cols-2 gap-2" data-profile-counters>
          <ProfileCounter icon={PawPrint} label={t('petContexts')} value={pets.length} />
          <ProfileCounter icon={Router} label={t('boundDevices')} value={devices.length} />
        </div>
      </section>

      <section className="mt-4 rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-4 shadow-petlive-raised" data-pet-profile>
        <div className="flex items-center gap-3">
          <span className="grid size-14 shrink-0 place-items-center overflow-hidden rounded-full bg-petlive-paper-2">
            <img alt="" className="size-full object-contain" src={selectedPet.photo} />
          </span>
          <div className="min-w-0 flex-1">
            <p className="text-[10px] font-semibold text-petlive-muted">{copy.currentPet}</p>
            <h2 className="mt-0.5 truncate text-lg font-semibold tracking-tight">{selectedPet.name}</h2>
            <p className="mt-0.5 truncate text-xs text-petlive-muted">{selectedPet.breed}</p>
          </div>
          <p className="shrink-0 text-right text-xs font-semibold text-petlive-ink-2">{copy.age(selectedPet.ageMonths)}</p>
        </div>
        <div className="mt-4 flex items-center justify-between gap-3 border-t border-petlive-rule pt-4">
          <div>
            <p className="text-xs font-semibold">{copy.birthday}</p>
            <p className="mt-1 text-[10px] text-petlive-muted">{copy.age(selectedPet.ageMonths)}</p>
          </div>
          <PetBirthDatePicker locale={locale} onChange={saveBirthDate} value={selectedPet.birthDate} />
        </div>
      </section>

      <section className="relative mt-4 overflow-hidden rounded-petlive-hero bg-petlive-ink p-5 text-petlive-paper-raised shadow-petlive-raised">
        <div aria-hidden="true" className="absolute -right-14 -top-16 size-40 rounded-full bg-petlive-paper-raised/8 blur-3xl" />
        <div className="relative">
          <p className="flex items-center gap-2 text-xs font-semibold text-petlive-paper-raised/64"><Sparkles aria-hidden="true" className="size-3.5" />{t('firstMonth')}</p>
          <h2 className="mt-3 text-xl font-semibold tracking-tight">{t('trialTitle')}</h2>
          <p className="mt-2 text-sm leading-6 text-petlive-paper-raised/78">{t('trialBody')}</p>
        </div>
      </section>

      <section className="mt-4 overflow-hidden rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised shadow-petlive-raised">
        {settings.map(({ key, icon: Icon }) => (
          <button className="petlive-control flex min-h-16 w-full cursor-pointer items-center gap-3 border-b border-petlive-rule px-5 text-left last:border-0" key={key} onClick={() => showToast.info(t('staticSetting'))} type="button">
            <span className="grid size-9 place-items-center rounded-full bg-petlive-paper-2">{createElement(Icon, { 'aria-hidden': true, className: 'size-4' })}</span>
            <span className="flex-1 text-sm font-semibold">{t(key)}</span><ChevronRight aria-hidden="true" className="size-4 text-petlive-muted" />
          </button>
        ))}
      </section>

      <AlertDialog>
        <AlertDialogTrigger render={<Button className="petlive-control mt-4 h-14 w-full rounded-petlive-control border-petlive-rule" variant="outline" />}><RefreshCcw aria-hidden="true" />{t('reset')}</AlertDialogTrigger>
        <AlertDialogPopup>
          <AlertDialogHeader><AlertDialogTitle>{t('resetConfirmTitle')}</AlertDialogTitle><AlertDialogDescription>{t('resetConfirmBody')}</AlertDialogDescription></AlertDialogHeader>
          <AlertDialogFooter><AlertDialogCancel>{t('cancel')}</AlertDialogCancel><AlertDialogAction onClick={() => { resetDemo(); showToast.success(t('resetDone')); }}>{t('confirm')}</AlertDialogAction></AlertDialogFooter>
        </AlertDialogPopup>
      </AlertDialog>

      <Button className="petlive-control mt-3 h-14 w-full rounded-petlive-control text-petlive-destructive" onClick={() => navigate('/login', { replace: true })} variant="ghost" type="button"><LogOut aria-hidden="true" />{t('logout')}</Button>
    </PetLivePage>
  );
}
