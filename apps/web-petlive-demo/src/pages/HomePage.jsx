import { useMemo, useState } from 'react';
import { ArrowUpRight, ChevronDown, ChevronRight, ChevronUp, Droplets, HeartPulse, MessageCircle, Pill, Plus, ShieldCheck, Sparkles, Utensils, Weight } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import CurrentPetSelector from '../components/petlive/CurrentPetSelector';
import { Drawer, DrawerPanel, DrawerPopup } from '../components/ui/drawer';
import { createDietPlanResult } from '../features/petlive/dietPlan';
import { HOME_DRAWER_SNAPS, normalizeHomeDrawerSnap } from '../features/petlive/homeDrawerState';
import { usePetLive } from '../hooks/usePetLive';

const planPreviewCopy = {
  en: {
    title: 'This month’s meal plan',
    status: 'In progress',
    tier: 'Select meals',
    progress: 'Month progress',
    currentBatch: 'Current batch:',
    view: 'View plan',
    days: (count) => `${count}-day batch`,
    focus: {
      digestion: 'Digestive comfort support',
      weight: 'Lean body support',
      coat: 'Skin and coat support',
      hydration: 'Daily hydration support',
    },
  },
  'zh-CN': {
    title: '本月食谱计划',
    status: '进行中',
    tier: '品质餐',
    progress: '本月进度',
    currentBatch: '当前批次：',
    view: '查看计划',
    days: (count) => `${count} 天量`,
    focus: {
      digestion: '温和消化支持',
      weight: '轻盈体态支持',
      coat: '皮肤与毛发支持',
      hydration: '日常补水支持',
    },
  },
};

const metricVisualCopy = {
  en: {
    sevenDays: 'Last 7 days',
    weightChange: (value) => `${value > 0 ? '+' : ''}${value.toFixed(1)} kg`,
    mealRhythm: 'meal rhythm',
    regularDays: '6 of 7 regular',
    core: 'Core',
    rabies: 'Rabies',
    coreDate: 'Sep 18',
    rabiesDate: 'Mar 02',
    cycle: '30 day cycle',
  },
  'zh-CN': {
    sevenDays: '最近 7 天',
    weightChange: (value) => `${value > 0 ? '+' : ''}${value.toFixed(1)} kg`,
    mealRhythm: '餐次节奏',
    regularDays: '7 天中 6 天正常',
    core: '核心苗',
    rabies: '狂犬苗',
    coreDate: '9月18日',
    rabiesDate: '3月2日',
    cycle: '30 天周期',
  },
};

const produceIngredientKeys = new Set(['pumpkin', 'brownRice', 'quinoa', 'butternutSquash', 'blueberry', 'sweetPotato']);

function createMonthPlanMeta(locale, today = new Date()) {
  const firstDay = new Date(today.getFullYear(), today.getMonth(), 1);
  const finalDay = new Date(today.getFullYear(), today.getMonth() + 1, 0);
  const format = new Intl.DateTimeFormat(locale, { month: locale === 'zh-CN' ? 'numeric' : 'short', day: 'numeric' });
  return {
    range: locale === 'zh-CN'
      ? `${firstDay.getMonth() + 1}月${firstDay.getDate()}日 至 ${finalDay.getMonth() + 1}月${finalDay.getDate()}日`
      : `${format.format(firstDay)} to ${format.format(finalDay)}`,
    progress: Math.round((today.getDate() / finalDay.getDate()) * 100),
  };
}

function createBatchName(plan, locale) {
  const primary = plan.ingredients[0];
  const produce = plan.ingredients.find((ingredient) => produceIngredientKeys.has(ingredient.key)) || plan.ingredients[1];
  return locale === 'zh-CN'
    ? `${primary.name}${produce.name}鲜食`
    : `${primary.name} and ${produce.name} fresh meals`;
}

const metricDefinitions = [
  { id: 'weight', icon: Weight, value: (pet) => `${pet.weight} kg` },
  { id: 'water', icon: Droplets },
  { id: 'dietRecords', icon: Utensils, value: (pet) => `${pet.mealProgress}/${pet.mealGoal}` },
  { id: 'excretion', icon: Sparkles, value: (_pet, t) => t('normal') },
  { id: 'vaccination', icon: HeartPulse, value: (_pet, t) => t('vaccinationNext') },
  { id: 'deworming', icon: ShieldCheck, value: (_pet, t) => t('daysRemaining', { count: 24 }) },
];

function todayTotal(records = []) {
  const today = new Date().toISOString().slice(0, 10);
  return records.filter((record) => record.date === today).reduce((sum, record) => sum + record.amount, 0);
}

function MetricVisual({ definitionId, locale, pet, waterHistory, weightHistory }) {
  const copy = metricVisualCopy[locale] || metricVisualCopy.en;

  if (definitionId === 'weight') {
    const records = weightHistory.slice(-7);
    const change = records.length > 1 ? records.at(-1).weight - records[0].weight : 0;
    return (
      <div className="mt-3" aria-hidden="true">
        <div className="relative h-9 overflow-hidden rounded-t-[18px] border-x border-t border-petlive-rule bg-petlive-paper-2/70 px-2 pt-2">
          <div className="flex h-full items-end justify-between gap-1">
            {[8, 13, 18, 11, 24, 11, 18, 13, 8].map((height, index) => <span className="w-px rounded-full bg-petlive-ink/30" key={`${height}-${index}`} style={{ height }} />)}
          </div>
          <span className="absolute bottom-0 left-1/2 h-7 w-0.5 -translate-x-1/2 rounded-full bg-petlive-moss" />
        </div>
        <div className="mt-1 flex items-center justify-between text-[9px] text-petlive-muted"><span>{copy.sevenDays}</span><strong className="petlive-data font-semibold text-petlive-ink-2">{copy.weightChange(change)}</strong></div>
      </div>
    );
  }

  if (definitionId === 'water') {
    const values = waterHistory.slice(-7).map((record) => record.amount);
    const max = Math.max(...values, 1);
    return (
      <div className="mt-3" aria-hidden="true">
        <div className="flex h-10 items-end gap-1.5 border-b border-petlive-rule px-0.5">
          {(values.length ? values : [0, 0, 0, 0, 0, 0, 0]).map((amount, index) => (
            <span className="min-h-1 flex-1 rounded-t-full bg-petlive-moss/75 last:bg-petlive-moss" key={`${amount}-${index}`} style={{ height: `${Math.max(12, Math.round((amount / max) * 100))}%` }} />
          ))}
        </div>
        <p className="mt-1 text-[9px] text-petlive-muted">{copy.sevenDays}</p>
      </div>
    );
  }

  if (definitionId === 'dietRecords') {
    return (
      <div className="mt-4" aria-hidden="true">
        <div className="grid grid-cols-3 gap-2">
          {Array.from({ length: Math.max(3, pet.mealGoal) }, (_, index) => (
            <span className={`grid aspect-square place-items-center rounded-full border ${index < pet.mealProgress ? 'border-petlive-moss bg-petlive-moss' : 'border-petlive-rule-2 bg-petlive-paper-2'}`} key={index}>
              <span className={`size-2 rounded-full ${index < pet.mealProgress ? 'bg-petlive-paper-raised' : 'bg-petlive-rule-2'}`} />
            </span>
          )).slice(0, 3)}
        </div>
        <p className="mt-2 text-[9px] text-petlive-muted">{copy.mealRhythm}</p>
      </div>
    );
  }

  if (definitionId === 'excretion') {
    return (
      <div className="mt-3" aria-hidden="true">
        <div className="flex h-9 items-end justify-between gap-1.5">
          {[54, 72, 62, 84, 68, 76, 64].map((height, index) => <span className={`flex-1 rounded-full ${index === 3 ? 'bg-petlive-rule-2' : 'bg-petlive-moss/72'}`} key={`${height}-${index}`} style={{ height: `${height}%` }} />)}
        </div>
        <p className="mt-1 text-[9px] text-petlive-muted">{copy.regularDays}</p>
      </div>
    );
  }

  if (definitionId === 'vaccination') {
    const schedules = [[copy.core, copy.coreDate], [copy.rabies, copy.rabiesDate]];
    return (
      <div className="mt-3 grid gap-1.5" aria-hidden="true">
        {schedules.map(([label, date]) => (
          <span className="flex h-7 items-center gap-1.5 rounded-full border border-petlive-rule bg-petlive-paper-2/72 px-2" key={label}>
            <Pill className="size-3 shrink-0 text-petlive-moss" />
            <span className="min-w-0 flex-1 truncate text-[9px] font-semibold">{label}</span>
            <span className="petlive-data shrink-0 text-[8px] text-petlive-muted">{date}</span>
          </span>
        ))}
      </div>
    );
  }

  return (
    <div className="mt-3 flex items-center gap-3" aria-hidden="true">
      <span className="grid size-11 shrink-0 place-items-center rounded-full bg-[conic-gradient(var(--color-moss)_0_80%,var(--color-paper-3)_80%_100%)]">
        <span className="grid size-8 place-items-center rounded-full bg-petlive-paper-raised petlive-data text-xs font-semibold">24</span>
      </span>
      <div className="min-w-0"><p className="text-[9px] text-petlive-muted">{copy.cycle}</p><div className="mt-2 h-px w-full bg-petlive-rule"><span className="block h-px w-4/5 bg-petlive-moss" /></div></div>
    </div>
  );
}

function MetricCard({ definition, locale, pet, water, waterHistory, weightHistory, t, onClick }) {
  const Icon = definition.icon;
  const value = definition.id === 'water' ? `${water} ml` : definition.value(pet, t);
  return (
    <button aria-label={`${t(definition.id)}: ${value}`} className="petlive-control min-h-[158px] cursor-pointer overflow-hidden rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-3.5 text-left shadow-petlive-raised active:scale-[.98]" onClick={onClick} type="button">
      <div className="flex items-center gap-2 text-petlive-muted"><Icon aria-hidden="true" className="size-3.5" /><p className="text-[10px] font-semibold">{t(definition.id)}</p></div>
      <p className="petlive-data mt-1.5 text-[15px] font-semibold tracking-tight text-petlive-ink">{value}</p>
      <MetricVisual definitionId={definition.id} locale={locale} pet={pet} waterHistory={waterHistory} weightHistory={weightHistory} />
    </button>
  );
}

export default function HomePage() {
  const navigate = useNavigate();
  const { devices, locale, selectedPet, selectedPetId, waterRecords, weightRecords, t } = usePetLive();
  const [drawerState, setDrawerState] = useState(() => {
    const stored = sessionStorage.getItem('petlive_drawer_snap');
    return { petId: selectedPetId, value: normalizeHomeDrawerSnap(stored) };
  });
  const water = useMemo(() => todayTotal(waterRecords[selectedPetId]), [selectedPetId, waterRecords]);
  const device = devices.find((item) => item.online) || devices[0];
  const activePlan = useMemo(
    () => createDietPlanResult({ pet: selectedPet, device, locale, tier: 'select' }),
    [device, locale, selectedPet],
  );
  const planCopy = planPreviewCopy[locale] || planPreviewCopy.en;
  const monthPlan = createMonthPlanMeta(locale);
  const batchName = createBatchName(activePlan, locale);
  const pose = selectedPet.poseSets.find((item) => item.id === selectedPet.selectedPoseSetId) || selectedPet.poseSets[0];

  const snapPoint = drawerState.petId === selectedPetId
    ? normalizeHomeDrawerSnap(drawerState.value)
    : HOME_DRAWER_SNAPS[0];
  const isDrawerFull = snapPoint === HOME_DRAWER_SNAPS[1];

  const status = selectedPet.id === 'peter'
    ? t('heroPeter', { name: selectedPet.name, water, meals: selectedPet.mealProgress, goal: selectedPet.mealGoal })
    : t('heroDog', { name: selectedPet.name });

  const openAgent = () => navigate('/agent');

  const setDrawerSnap = (next) => {
    const normalized = normalizeHomeDrawerSnap(next);
    setDrawerState({ petId: selectedPetId, value: normalized });
    sessionStorage.setItem('petlive_drawer_snap', String(normalized));
  };

  const toggleFullDashboard = () => setDrawerSnap(isDrawerFull ? HOME_DRAWER_SNAPS[0] : HOME_DRAWER_SNAPS[1]);
  const resetDrawerForPet = (petId) => {
    setDrawerState({ petId, value: HOME_DRAWER_SNAPS[0] });
    sessionStorage.setItem('petlive_drawer_snap', String(HOME_DRAWER_SNAPS[0]));
  };

  return (
    <main
      className="petlive-surface relative h-[100dvh] overflow-hidden overscroll-none bg-petlive-paper text-petlive-ink"
      data-drawer-state={isDrawerFull ? 'full' : 'half'}
    >
      <div
        className="mx-auto max-w-[430px] touch-pan-x px-5 pb-[54vh]"
        style={{ paddingTop: 'max(calc(env(safe-area-inset-top, 0px) + 12px), 36px)' }}
      >
        <header className="relative z-20 flex items-center justify-start">
          <CurrentPetSelector avatarOnly className="!border-transparent !bg-transparent !shadow-none" onSelect={resetDrawerForPet} />
        </header>

        <section className="relative mt-4 min-h-[276px] overflow-visible rounded-petlive-hero border border-petlive-rule bg-white p-6 shadow-petlive-raised">
          <div className="relative z-10 max-w-[58%]">
            <h1 className="text-3xl font-semibold tracking-[-0.045em]">{selectedPet.name}</h1>
            <p className="mt-2 text-sm leading-5 text-petlive-ink-2">{status}</p>
            <button className="petlive-control mt-3 inline-flex min-h-12 cursor-pointer items-center gap-2 whitespace-nowrap rounded-full bg-petlive-ink px-4 text-sm font-bold text-petlive-paper-raised shadow-petlive-raised" onClick={openAgent} type="button">
              <MessageCircle className="size-4" /> {t('chatWithMe')} <ArrowUpRight className="size-4" />
            </button>
          </div>
          {!isDrawerFull ? (
            <div className="petlive-character-ratio pointer-events-none absolute -bottom-2 -right-10 z-[5] w-[86%] overflow-visible">
              <img alt={selectedPet.name} className="petlive-character-hero h-full w-full object-contain object-bottom" height="683" src={pose.hero} width="512" />
            </div>
          ) : null}
          <span className="absolute bottom-5 left-6 z-10 text-xs font-bold">{t('today')}</span>
          <span className="absolute bottom-5 right-6 z-10 max-w-[58%] text-right text-xs text-petlive-muted">{water} ml · {selectedPet.mealProgress}/{selectedPet.mealGoal} {t('completed')}</span>
        </section>

      </div>

      <Drawer
        dismissible={false}
        key={selectedPetId}
        modal={false}
        onSnapPointChange={(point) => {
          const next = normalizeHomeDrawerSnap(point);
          setDrawerState({ petId: selectedPetId, value: next });
          sessionStorage.setItem('petlive_drawer_snap', String(next));
        }}
        open
        position="bottom"
        snapPoint={snapPoint}
        snapPoints={HOME_DRAWER_SNAPS}
        snapToSequentialPoints
      >
        <DrawerPopup
          className="petlive-health-drawer pointer-events-auto mx-auto max-w-[430px] rounded-t-petlive-hero border-petlive-rule bg-petlive-paper-raised shadow-petlive-sticky"
          showBackdrop={false}
          showBar
          viewportClassName={`pointer-events-none bottom-[86px] z-40 ${isDrawerFull ? 'pt-[max(calc(env(safe-area-inset-top,0px)+128px),152px)]' : ''}`}
        >
          {isDrawerFull ? (
            <div className="petlive-character-ratio pointer-events-none absolute -top-32 right-16 z-10 h-44 overflow-visible">
              <img alt="" className="petlive-character-edge size-full object-contain object-bottom" height="683" src={pose.drawerEdge} width="512" />
            </div>
          ) : null}
          <div className="relative z-20 grid grid-cols-[44px_minmax(0,1fr)_44px] items-center gap-3 px-5 pb-3 pt-5">
            <button aria-expanded={isDrawerFull} aria-label={isDrawerFull ? t('collapseHealthDashboard') : t('expandHealthDashboard')} className="petlive-control grid size-11 cursor-pointer place-items-center rounded-full bg-petlive-moss-soft text-petlive-moss" onClick={toggleFullDashboard} type="button">{isDrawerFull ? <ChevronDown className="size-5" /> : <ChevronUp className="size-5" />}</button>
            <div className="min-w-0 text-center">
              <h3 className="text-lg font-semibold tracking-tight">{t('healthDashboard')}</h3>
              <p className="mt-0.5 truncate text-xs text-petlive-muted">{t('healthDashboardHint')}</p>
            </div>
            <button aria-label={t('addPet')} className="petlive-control grid size-11 cursor-pointer place-items-center rounded-full bg-petlive-paper-2" onClick={() => navigate('/petlive/onboarding/1')} type="button"><Plus className="size-4" /></button>
          </div>
          <DrawerPanel className="px-5 pb-8 pt-1" scrollFade={isDrawerFull} scrollable={isDrawerFull}>
            <section className="mb-3 rounded-petlive-hero border border-transparent bg-petlive-ink p-5 text-petlive-paper-raised shadow-petlive-raised">
              <div className="flex items-center justify-between gap-3">
                <div className="flex min-w-0 items-center gap-2.5">
                  <span className="grid size-8 shrink-0 place-items-center rounded-full bg-petlive-sand text-petlive-paper-raised"><Utensils className="size-4" /></span>
                  <h2 className="truncate text-base font-semibold">{planCopy.title}</h2>
                </div>
                <span className="shrink-0 rounded-full bg-petlive-paper-raised/12 px-3 py-1.5 text-xs font-medium text-petlive-paper-raised">{planCopy.status}</span>
              </div>

              <h3 className="mt-5 text-xl font-semibold tracking-[-0.025em]">{planCopy.focus[activePlan.presetId]} · {planCopy.tier}</h3>
              <p className="mt-1.5 text-sm text-petlive-paper-raised/65">{monthPlan.range}</p>

              <div className="mt-5">
                <div className="flex items-baseline gap-2 text-sm"><span className="text-petlive-sand-soft">{planCopy.progress}</span><strong className="petlive-data text-petlive-sand-soft">{monthPlan.progress}%</strong></div>
                <div aria-label={`${planCopy.progress} ${monthPlan.progress}%`} aria-valuemax="100" aria-valuemin="0" aria-valuenow={monthPlan.progress} className="mt-2.5 h-2 overflow-hidden rounded-full bg-petlive-paper-raised/15" role="progressbar">
                  <span className="block h-full rounded-full bg-petlive-sand" style={{ width: `${monthPlan.progress}%` }} />
                </div>
              </div>

              <div className="mt-5 flex items-center justify-between gap-3">
                <p className="min-w-0 truncate text-sm text-petlive-paper-raised/82"><span className="text-petlive-paper-raised/55">{planCopy.currentBatch}</span>{batchName} · {planCopy.days(activePlan.coverageDays)}</p>
                <button className="petlive-control inline-flex min-h-10 shrink-0 items-center gap-1 text-sm font-semibold text-petlive-sand-soft" onClick={() => navigate('/recipes/result')} type="button">{planCopy.view}<ChevronRight className="size-4" /></button>
              </div>
            </section>
            <div aria-hidden className="mx-auto my-4 h-px w-2/3 bg-petlive-rule" />
            <div className="grid grid-cols-2 gap-3">
              {metricDefinitions.map((definition) => (
                <MetricCard
                  definition={definition}
                  key={definition.id}
                  locale={locale}
                  onClick={() => navigate(`/health/${definition.id}`)}
                  pet={selectedPet}
                  t={t}
                  water={water}
                  waterHistory={waterRecords[selectedPetId] || []}
                  weightHistory={weightRecords[selectedPetId] || []}
                />
              ))}
            </div>
          </DrawerPanel>
        </DrawerPopup>
      </Drawer>
    </main>
  );
}
