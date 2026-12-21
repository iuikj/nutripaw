import { useState } from 'react';
import {
  BellRing,
  Bluetooth,
  Check,
  ChevronRight,
  CirclePower,
  CloudOff,
  Cpu,
  Gauge,
  History,
  Microwave,
  Pause,
  Play,
  Plus,
  RotateCcw,
  ShieldCheck,
  UsersRound,
  Wifi,
} from 'lucide-react';
import deviceShadowConcept from '../../assets/device-shadow-concept.webp';
import PetLivePage from '../../components/petlive/PetLivePage';
import { Button } from '../../components/ui/button';
import { Dialog, DialogDescription, DialogFooter, DialogHeader, DialogPanel, DialogPopup, DialogTitle } from '../../components/ui/dialog';
import { usePetLive } from '../../hooks/usePetLive';

const steps = ['pairingSearch', 'pairingConfigure', 'pairingDone'];
const modes = ['gentle', 'standard', 'fast'];

function getStatusTitleKey(device) {
  if (!device.online) return 'deviceOffline';
  if (device.status === 'cooking') return 'deviceCooking';
  if (device.status === 'paused') return 'devicePaused';
  return 'deviceStandby';
}

function getStatusHintKey(device) {
  if (!device.online) return 'deviceOfflineHint';
  if (device.status === 'cooking') return 'deviceCookingHint';
  if (device.status === 'paused') return 'devicePausedHint';
  return 'deviceReadyHint';
}

export default function DevicesPage() {
  const { devices, dietRecords, locale, selectedPet, updateDevice, addDevice, t } = usePetLive();
  const [dialogOpen, setDialogOpen] = useState(false);
  const [step, setStep] = useState(0);
  const [activeSetting, setActiveSetting] = useState(null);
  const [historyOpen, setHistoryOpen] = useState(false);

  const primaryDevice = devices[0];
  const petMeals = dietRecords[selectedPet.id] || [];
  const nextMeal = petMeals.find((meal) => !meal.isCompleted) || petMeals[0];
  const nextMealName = nextMeal?.name?.[locale] || nextMeal?.name?.en || t('freshCookTaskFallback');

  const handleDialogChange = (open) => {
    setDialogOpen(open);
    if (!open) setStep(0);
  };

  const advance = () => {
    if (step < steps.length - 1) {
      setStep((value) => value + 1);
      return;
    }
    addDevice();
    setDialogOpen(false);
    setStep(0);
  };

  const runPrimaryAction = () => {
    if (!primaryDevice?.online) return;
    if (primaryDevice.status === 'cooking') {
      updateDevice(primaryDevice.id, { status: 'paused' });
      return;
    }
    updateDevice(primaryDevice.id, { status: 'cooking', remaining: primaryDevice.remaining || 28 });
  };

  const settings = primaryDevice ? [
    {
      key: 'connection',
      icon: <Wifi className="size-5 shrink-0" />,
      label: t('deviceNetwork'),
      value: primaryDevice.online ? t('homeWifi') : t('deviceOffline'),
      detail: t('deviceNetworkDetail'),
    },
    {
      key: 'reminders',
      icon: <BellRing className="size-5 shrink-0" />,
      label: t('reminderSettings'),
      value: t('cookCompleteReminder'),
      detail: t('reminderSettingsDetail'),
    },
    {
      key: 'household',
      icon: <UsersRound className="size-5 shrink-0" />,
      label: t('householdShare'),
      value: t('profilesCount', { count: 2 }),
      detail: t('householdShareDetail'),
    },
  ] : [];

  return (
    <PetLivePage
      action={<Button className="petlive-control min-h-11 rounded-full bg-petlive-ink px-4 text-petlive-paper-raised" onClick={() => setDialogOpen(true)} size="sm" type="button"><Plus />{t('addDevice')}</Button>}
      subtitle={t('deviceSubtitle')}
      title={t('devices')}
    >
      {primaryDevice ? (
        <div className="space-y-3">
          <section className="overflow-hidden rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised shadow-petlive-raised">
            <div className="relative isolate h-[196px] overflow-hidden bg-petlive-sand-soft">
              <img
                alt={t('deviceHeroAlt')}
                className="absolute inset-0 size-full object-cover object-center"
                fetchPriority="high"
                src={deviceShadowConcept}
              />
              <div className="absolute inset-0 bg-[linear-gradient(90deg,transparent_18%,rgba(252,249,242,0.24)_42%,rgba(252,249,242,0.92)_70%,rgba(252,249,242,0.98)_100%)]" />
              <div className="absolute inset-y-0 right-0 flex w-[55%] flex-col justify-center p-4 pl-2">
                <button
                  aria-label={primaryDevice.online ? t('disconnectDevice') : t('reconnect')}
                  aria-pressed={primaryDevice.online}
                  className={`petlive-control inline-flex min-h-9 w-fit cursor-pointer items-center gap-1.5 rounded-full border px-2.5 text-[11px] font-bold shadow-petlive-raised ${primaryDevice.online ? 'border-petlive-moss/25 bg-petlive-paper-raised/80 text-petlive-moss backdrop-blur-sm' : 'border-petlive-ink/15 bg-petlive-ink text-petlive-paper-raised'}`}
                  onClick={() => updateDevice(primaryDevice.id, { online: !primaryDevice.online, status: primaryDevice.online ? 'offline' : 'ready' })}
                  type="button"
                >
                  {primaryDevice.online ? <CirclePower className="size-4" /> : <CloudOff className="size-4" />}
                  {primaryDevice.online ? t('deviceOnline') : t('deviceOffline')}
                </button>
                <h2 className="mt-3 text-2xl font-semibold leading-tight tracking-[-0.035em]">{t(getStatusTitleKey(primaryDevice))}</h2>
                <p className="mt-2 line-clamp-2 text-[11px] font-medium leading-4 text-petlive-ink-2">
                  {t(getStatusHintKey(primaryDevice), { count: primaryDevice.remaining || 28 })}
                </p>
              </div>
              <div className="absolute bottom-3 left-3 max-w-[49%] rounded-petlive-control border border-white/55 bg-petlive-paper-raised/62 px-2.5 py-1.5 shadow-petlive-raised backdrop-blur-md">
                <p className="truncate text-[9px] font-bold text-petlive-muted">{t('primaryDevice')}</p>
                <p className="truncate text-[11px] font-black text-petlive-ink">{primaryDevice.name}</p>
              </div>
            </div>

            <div className="grid grid-cols-3 bg-petlive-paper-raised px-1 py-3">
              <DeviceStat icon={<Wifi className="size-4 shrink-0 text-petlive-ink" />} label={t('wifi')} value={primaryDevice.online ? t('connected') : t('deviceOffline')} />
              <DeviceStat border icon={<Bluetooth className="size-4 shrink-0 text-petlive-ink" />} label={t('bluetooth')} value={t('available')} />
              <DeviceStat border icon={<Cpu className="size-4 shrink-0 text-petlive-ink" />} label={t('firmware')} value="2.4.0" />
            </div>
          </section>

          <section className="rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-4 shadow-petlive-raised">
            <div className="flex items-center justify-between gap-3">
              <h2 className="text-base font-black tracking-[-0.03em]">{t('pendingCookTask')}</h2>
              <span className="inline-flex items-center gap-1.5 rounded-full bg-petlive-moss-soft px-2.5 py-1 text-[10px] font-bold text-petlive-moss">
                <ShieldCheck className="size-3.5" />{t('planVerified')}
              </span>
            </div>

            <div className="mt-3 flex items-center gap-3">
              <span className="grid size-11 shrink-0 place-items-center overflow-hidden rounded-full bg-petlive-sand-soft">
                <img alt={selectedPet.name} className="size-full object-contain" src={selectedPet.photo} />
              </span>
              <div className="min-w-0 flex-1">
                <p className="truncate text-sm font-black">{nextMealName}</p>
                <p className="mt-0.5 truncate text-[11px] font-semibold text-petlive-muted">{t('taskBatchMeta', { name: selectedPet.name })}</p>
              </div>
            </div>

            <div className="mt-3 grid grid-cols-2 rounded-petlive-surface border border-petlive-rule bg-petlive-paper p-1">
              <TaskCheck label={t('ingredientsReady')} />
              <TaskCheck border label={t('supplementsReady')} />
            </div>

            <div className="mt-3 flex items-center gap-2">
              <span className="flex shrink-0 items-center gap-1 text-[11px] font-bold text-petlive-muted"><Gauge className="size-4" />{t('cookingMode')}</span>
              <div className="grid min-w-0 flex-1 grid-cols-3 gap-1 rounded-petlive-control bg-petlive-paper p-1">
                {modes.map((mode) => (
                  <button
                    aria-pressed={primaryDevice.mode === mode}
                    className={`petlive-control min-h-9 cursor-pointer rounded-petlive-control px-1 text-[11px] font-black ${primaryDevice.mode === mode ? 'bg-petlive-moss text-petlive-paper-raised shadow-petlive-raised' : 'text-petlive-muted'}`}
                    key={mode}
                    onClick={() => updateDevice(primaryDevice.id, { mode })}
                    type="button"
                  >
                    {t(mode)}
                  </button>
                ))}
              </div>
            </div>

            <Button
              className="petlive-control mt-3 h-11 w-full rounded-petlive-control bg-petlive-ink text-petlive-paper-raised"
              disabled={!primaryDevice.online}
              onClick={runPrimaryAction}
              type="button"
            >
              {primaryDevice.status === 'cooking' ? <Pause /> : <Play />}
              {primaryDevice.status === 'cooking' ? t('pause') : t('confirmAndCook')}
            </Button>
          </section>

          <section className="overflow-hidden rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised shadow-petlive-raised">
            <h2 className="sr-only">{t('deviceSettings')}</h2>
            <div className="px-4">
              {settings.map(({ key, icon, label, value, detail }, index) => {
                const open = activeSetting === key;
                return (
                  <div className={index === 0 ? '' : 'border-t border-petlive-rule'} key={key}>
                    <button
                      aria-expanded={open}
                      className="petlive-control flex min-h-11 w-full cursor-pointer items-center gap-2 py-2 text-left"
                      onClick={() => setActiveSetting(open ? null : key)}
                      type="button"
                    >
                      {icon}
                      <span className="min-w-0 flex-1 text-xs font-black">{label}</span>
                      <span className="max-w-[42%] truncate text-[11px] font-semibold text-petlive-muted">{value}</span>
                      <ChevronRight className={`size-4 shrink-0 text-petlive-muted transition-transform duration-200 ${open ? 'rotate-90' : ''}`} />
                    </button>
                    {open ? <p className="pb-3 pl-7 pr-4 text-[11px] font-medium leading-4 text-petlive-muted">{detail}</p> : null}
                  </div>
                );
              })}
            </div>

            {devices.length > 1 ? (
              <div className="border-t border-petlive-rule px-4 py-3">
                <h3 className="text-xs font-black">{t('otherDevices')}</h3>
                <div className="mt-2 space-y-1.5">
                {devices.slice(1).map((device) => (
                  <div className="flex items-center gap-2 rounded-petlive-surface bg-petlive-paper p-2" key={device.id}>
                    <span className="grid size-9 shrink-0 place-items-center rounded-petlive-control bg-petlive-sand-soft"><Microwave className="size-4" /></span>
                    <div className="min-w-0 flex-1">
                      <p className="truncate text-xs font-black">{device.name}</p>
                      <p className="mt-0.5 text-[10px] font-semibold text-petlive-muted">{t(getStatusTitleKey(device))}</p>
                    </div>
                    <button
                      aria-label={device.online ? t('disconnectDevice') : t('reconnect')}
                      className={`petlive-control grid size-9 cursor-pointer place-items-center rounded-full ${device.online ? 'bg-petlive-moss-soft text-petlive-moss' : 'bg-petlive-ink text-petlive-paper-raised'}`}
                      onClick={() => updateDevice(device.id, { online: !device.online, status: device.online ? 'offline' : 'ready' })}
                      type="button"
                    >
                      {device.online ? <CirclePower className="size-4" /> : <CloudOff className="size-4" />}
                    </button>
                  </div>
                ))}
                </div>
              </div>
            ) : null}

            <button
              aria-expanded={historyOpen}
              className="petlive-control inline-flex min-h-11 w-full cursor-pointer items-center justify-center gap-2 border-t border-petlive-rule px-3 text-xs font-black text-petlive-moss"
              onClick={() => setHistoryOpen((open) => !open)}
              type="button"
            >
              <History className="size-4" />{t('viewCookHistory')}
              <ChevronRight className={`size-4 transition-transform duration-200 ${historyOpen ? 'rotate-90' : ''}`} />
            </button>
            {historyOpen ? (
              <div className="border-t border-petlive-rule px-4 py-2 text-left">
                <HistoryRow label={t('historyBatchOne')} value={t('historyCompleted')} />
                <HistoryRow border label={t('historyBatchTwo')} value={t('historyCompleted')} />
              </div>
            ) : null}
          </section>
        </div>
      ) : (
        <section className="grid min-h-80 place-items-center rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-8 text-center shadow-petlive-raised">
          <div>
            <Microwave className="mx-auto size-12 text-petlive-moss" />
            <h2 className="mt-4 text-xl font-black">{t('noDeviceTitle')}</h2>
            <p className="mt-2 text-sm leading-6 text-petlive-muted">{t('noDeviceHint')}</p>
            <Button className="petlive-control mt-5 rounded-petlive-control bg-petlive-ink text-petlive-paper-raised" onClick={() => setDialogOpen(true)} type="button"><Plus />{t('addDevice')}</Button>
          </div>
        </section>
      )}

      <Dialog onOpenChange={handleDialogChange} open={dialogOpen}>
        <DialogPopup className="rounded-petlive-hero bg-petlive-paper-raised" closeLabel={t('close')} showCloseButton>
          <DialogHeader>
            <DialogTitle>{t('pairingTitle')}</DialogTitle>
            <DialogDescription>{t(steps[step])}</DialogDescription>
          </DialogHeader>
          <DialogPanel>
            <div className="relative grid min-h-48 place-items-center overflow-hidden rounded-petlive-surface bg-petlive-paper-2">
              <img alt="" className="absolute inset-0 size-full object-cover opacity-45" src={deviceShadowConcept} />
              <span className="relative grid size-24 place-items-center rounded-full border border-white/55 bg-petlive-paper-raised/60 shadow-petlive-raised backdrop-blur-md">
                {step === 0 ? <Bluetooth className="size-12 animate-pulse text-petlive-moss motion-reduce:animate-none" /> : step === 1 ? <RotateCcw className="size-12 animate-spin text-petlive-moss motion-reduce:animate-none" /> : <Check className="size-12 text-petlive-moss" />}
              </span>
            </div>
            <div className="mt-4 flex gap-2">{steps.map((_, index) => <span className={`h-1.5 flex-1 rounded-full transition-colors duration-300 ${index <= step ? 'bg-petlive-moss' : 'bg-petlive-rule'}`} key={index} />)}</div>
          </DialogPanel>
          <DialogFooter variant="bare">
            <Button className="petlive-control w-full rounded-petlive-control bg-petlive-ink text-petlive-paper-raised" onClick={advance} type="button">{step === 2 ? t('confirm') : t('continue')}</Button>
          </DialogFooter>
        </DialogPopup>
      </Dialog>
    </PetLivePage>
  );
}

function DeviceStat({ border = false, icon, label, value }) {
  return (
    <div className={`flex min-w-0 items-center gap-2 px-2 ${border ? 'border-l border-petlive-rule' : ''}`}>
      {icon}
      <div className="min-w-0">
        <p className="truncate text-[9px] font-bold text-petlive-muted">{label}</p>
        <p className="truncate text-[11px] font-black text-petlive-moss">{value}</p>
      </div>
    </div>
  );
}

function TaskCheck({ border = false, label }) {
  return (
    <div className={`flex min-h-10 items-center gap-1.5 px-2 ${border ? 'border-l border-petlive-rule' : ''}`}>
      <span className="grid size-4 shrink-0 place-items-center rounded-full bg-petlive-moss text-petlive-paper-raised"><Check className="size-2.5" /></span>
      <span className="line-clamp-2 text-[10px] font-bold leading-3.5 text-petlive-ink-2">{label}</span>
    </div>
  );
}

function HistoryRow({ border = false, label, value }) {
  return (
    <div className={`flex items-center justify-between gap-4 py-2 ${border ? 'border-t border-petlive-rule' : ''}`}>
      <span className="min-w-0 truncate text-xs font-bold text-petlive-ink-2">{label}</span>
      <span className="shrink-0 text-[10px] font-black text-petlive-moss">{value}</span>
    </div>
  );
}
