import { AnimatePresence, motion as Motion, useReducedMotion } from 'framer-motion';
import {
  BookOpen,
  Box,
  Check,
  ChevronRight,
  CircleDollarSign,
  MessageCircle,
  ShieldCheck,
  Sparkles,
  Utensils,
} from 'lucide-react';
import { createElement, useRef, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import CurrentPetSelector from '../../components/petlive/CurrentPetSelector';
import PetLivePage from '../../components/petlive/PetLivePage';
import { Button } from '../../components/ui/button';
import { Textarea } from '../../components/ui/textarea';
import { createDietRunInput } from '../../features/petlive/dietPlan';
import { usePetLive } from '../../hooks/usePetLive';

const focusTags = ['dietFocusDigestion', 'dietFocusWeight', 'dietFocusCoat', 'dietFocusHydration'];

const experienceCopy = {
  en: {
    planTab: 'Personal plan',
    ideasTab: 'Recipe ideas',
    heroEyebrow: 'Based on {name}’s current profile',
    heroTitle: 'A personalized fresh-food plan for this month',
    freeMonth: 'First month free',
    heroBody: 'Recommended from current weight, life stage, recent records and FreshCook capacity.',
    includes: 'Your plan includes',
    recipeTitle: 'A personalized monthly recipe',
    recipeHint: 'Portions adjust as weight and preferences change',
    packTitle: 'Measured supplement packs',
    packHint: 'One measured sachet a day, checked for the current serving',
    cookTitle: 'Batch preparation guide',
    cookHint: 'Shopping amounts and cooking steps for the current batch',
    followTitle: 'Feeding notes and reminders',
    followHint: 'Track appetite, stools and weight changes between cycles',
    afterTrial: 'After the trial',
    monthlyPrice: '$8.40 / month',
    pause: 'Pause future cycles whenever you need',
    charge: 'Billing starts only after you confirm the next cycle',
    directStart: 'Generate {name}’s recipe',
    addPreference: 'Add a preference first',
    medicalNote: 'Daily nutrition support only. It does not replace veterinary diagnosis or treatment.',
    customTitle: 'What would you like to support?',
    customHint: 'Choose a focus or add a recent change. The default plan already reflects the current profile.',
    closeCustom: 'Use the default goal',
    ideasTitle: 'A small recipe shelf',
    ideasBody: 'Start with a common need, then add any recent changes you have noticed.',
    ideaOne: 'Gentle pumpkin chicken bowl',
    ideaOneHint: 'A familiar, easy-to-prepare starting point',
    ideaTwo: 'Salmon coat-support bowl',
    ideaTwoHint: 'A protein-rich idea with daily Omega-3 support',
    useIdea: 'Use this idea',
    reviewed: 'Nutrition target checked',
  },
  'zh-CN': {
    planTab: '专属计划',
    ideasTab: '趣味食谱',
    heroEyebrow: '基于 {name} 当前档案',
    heroTitle: '每月一套专属鲜食方案',
    freeMonth: '首月免费体验',
    heroBody: '结合当前体重、生命阶段、近期记录与 FreshCook 容量推荐。',
    includes: '计划包含',
    recipeTitle: '个性化月度食谱',
    recipeHint: '按体重变化与偏好动态调整份量',
    packTitle: '定量营养补充包',
    packHint: '每天 1 袋，已按当前份量完成校验',
    cookTitle: '本批次制作建议',
    cookHint: '按设备容量换算采购量与制作步骤',
    followTitle: '喂养记录与提醒',
    followHint: '持续记录食欲、排便与体重变化',
    afterTrial: '试用期后',
    monthlyPrice: '¥59.9 / 月',
    pause: '可随时暂停后续周期',
    charge: '确认下一周期后才会开始计费',
    directStart: '生成 {name} 的专属食谱',
    addPreference: '先补充饮食偏好',
    medicalNote: '仅用于日常营养支持，不替代兽医诊疗。',
    customTitle: '这次想重点改善什么？',
    customHint: '选择一个关注项，或补充近期变化；默认方案已结合当前档案。',
    closeCustom: '使用默认目标',
    ideasTitle: '一小排灵感食谱',
    ideasBody: '从常见需求开始，也可以继续补充近期观察到的变化。',
    ideaOne: '南瓜鸡肉温和碗',
    ideaOneHint: '熟悉、好采购，也适合从鲜食开始',
    ideaTwo: '三文鱼亮毛碗',
    ideaTwoHint: '高质量蛋白搭配每日 Omega-3 支持',
    useIdea: '按这个灵感定制',
    reviewed: '营养目标已校验',
  },
};

const interpolate = (value, variables = {}) => Object.entries(variables)
  .reduce((result, [key, replacement]) => result.replaceAll(`{${key}}`, replacement), value);

export default function DietPlanSetupPage() {
  const navigate = useNavigate();
  const location = useLocation();
  const reducedMotion = useReducedMotion();
  const { devices, locale, selectedPet, t } = usePetLive();
  const copy = experienceCopy[locale] || experienceCopy.en;
  const fromAgent = new URLSearchParams(location.search).get('source') === 'agent';
  const [activeTab, setActiveTab] = useState('plan');
  const [goal, setGoal] = useState(() => String(location.state?.goal || ''));
  const [selectedTags, setSelectedTags] = useState([]);
  const [customizing, setCustomizing] = useState(fromAgent);
  const customizerRef = useRef(null);
  const device = devices.find((item) => item.online) || devices[0];
  const toggleTag = (tag) => setSelectedTags((current) => current.includes(tag)
    ? current.filter((item) => item !== tag)
    : [...current, tag]);

  const start = (overrides = {}) => {
    const runContext = createDietRunInput({
      pet: selectedPet,
      device,
      locale,
      goal: overrides.goal ?? goal,
      selectedTags: overrides.selectedTags ?? selectedTags,
    });
    navigate('/diet/preview', { state: { runContext } });
  };

  const openCustomizer = (presetGoal = '') => {
    if (presetGoal) setGoal(presetGoal);
    setCustomizing(true);
    window.requestAnimationFrame(() => customizerRef.current?.scrollIntoView({ behavior: reducedMotion ? 'auto' : 'smooth', block: 'start' }));
  };

  const features = [
    { icon: BookOpen, title: copy.recipeTitle, hint: copy.recipeHint },
    { icon: Box, title: copy.packTitle, hint: copy.packHint },
    { icon: Utensils, title: copy.cookTitle, hint: copy.cookHint },
    { icon: MessageCircle, title: copy.followTitle, hint: copy.followHint },
  ];

  return (
    <PetLivePage action={<CurrentPetSelector avatarOnly />} className="!bg-petlive-paper !text-petlive-ink" contentClassName="!pt-4" subtitle={t('dietSubtitle')} title={t('diet')}>
      <div className="grid grid-cols-2 rounded-full bg-petlive-paper-2 p-1" role="tablist">
        {[
          ['plan', copy.planTab],
          ['ideas', copy.ideasTab],
        ].map(([id, label]) => (
          <button
            aria-selected={activeTab === id}
            className={`petlive-control min-h-11 rounded-full px-4 text-sm font-extrabold transition-colors ${activeTab === id ? 'bg-petlive-paper-raised text-petlive-ink shadow-petlive-raised' : 'text-petlive-muted'}`}
            key={id}
            onClick={() => setActiveTab(id)}
            role="tab"
            type="button"
          >
            {label}
          </button>
        ))}
      </div>

      <p className="mt-4 text-xs font-bold text-petlive-muted">{copy.reviewed}</p>

      <AnimatePresence initial={false} mode="wait">
        {activeTab === 'plan' ? (
          <Motion.div
            animate={{ opacity: 1, x: 0 }}
            exit={reducedMotion ? { opacity: 0 } : { opacity: 0, x: -16 }}
            initial={reducedMotion ? { opacity: 0 } : { opacity: 0, x: 16 }}
            key="plan"
            transition={{ duration: reducedMotion ? 0 : 0.28 }}
          >
            <section className="petlive-plan-hero relative mt-4 min-h-[260px] overflow-hidden rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-6 shadow-petlive-raised">
              <div className="relative z-10 max-w-[62%]">
                <p className="text-sm font-extrabold text-petlive-moss">{interpolate(copy.heroEyebrow, { name: selectedPet.name })}</p>
                <h2 className="mt-5 text-2xl font-semibold leading-tight tracking-[-0.035em]">{copy.heroTitle}</h2>
                <span className="mt-5 inline-flex rounded-full bg-petlive-sand-soft px-3 py-1.5 text-xs font-black text-petlive-ink">{copy.freeMonth}</span>
                <p className="mt-4 text-xs leading-5 text-petlive-muted">{copy.heroBody}</p>
              </div>
              <div aria-hidden className="petlive-plan-portrait absolute inset-y-0 right-0 w-[56%] overflow-hidden">
                <img alt="" className="petlive-plan-portrait-blur" src={selectedPet.photo} />
                <img alt="" className="petlive-plan-portrait-image" src={selectedPet.photo} />
              </div>
            </section>

            {fromAgent ? <p className="mt-4 flex items-center gap-2 text-sm font-bold text-petlive-moss"><Sparkles className="size-5" />{t('dietAgentHandoff', { name: selectedPet.name })}</p> : null}

            <section className="mt-6 rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-5 shadow-petlive-raised">
              <h2 className="text-base font-black">{copy.includes}</h2>
              <div className="mt-4 space-y-2.5">
                {features.map(({ hint, icon, title }) => (
                  <div className="grid grid-cols-[44px_minmax(0,1fr)_18px] items-center gap-3 rounded-petlive-surface bg-petlive-paper px-3 py-3" key={title}>
                    <span className="grid size-11 place-items-center rounded-full bg-petlive-sand-soft text-petlive-ink">{createElement(icon, { className: 'size-5', strokeWidth: 1.8 })}</span>
                    <div className="min-w-0"><h3 className="text-sm font-extrabold">{title}</h3><p className="mt-1 text-xs leading-4 text-petlive-muted">{hint}</p></div>
                    <ChevronRight className="size-4 text-petlive-rule-2" />
                  </div>
                ))}
              </div>
            </section>

            <section className="mt-4 rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-5 shadow-petlive-raised">
              <div className="grid grid-cols-[minmax(0,1fr)_auto] gap-4">
                <div><p className="text-xs font-extrabold text-petlive-muted">{copy.afterTrial}</p><p className="petlive-data mt-2 text-3xl font-black tracking-tight">{copy.monthlyPrice}</p></div>
                <CircleDollarSign className="size-8 text-petlive-sand" strokeWidth={1.7} />
              </div>
              <div className="mt-4 space-y-2 text-xs text-petlive-muted">
                <p className="flex items-center gap-2"><Check className="size-4 text-petlive-moss" />{copy.pause}</p>
                <p className="flex items-center gap-2"><Check className="size-4 text-petlive-moss" />{copy.charge}</p>
              </div>
              <Button className="petlive-control mt-5 !h-14 w-full rounded-full bg-petlive-ink text-sm font-extrabold text-petlive-paper-raised" onClick={() => start()} type="button">
                <Sparkles />{interpolate(copy.directStart, { name: selectedPet.name })}
              </Button>
              <button className="petlive-control mt-2 min-h-11 w-full text-sm font-extrabold text-petlive-ink" onClick={() => openCustomizer()} type="button">{copy.addPreference}<ChevronRight className="ml-1 inline size-4" /></button>
            </section>
          </Motion.div>
        ) : (
          <Motion.section
            animate={{ opacity: 1, x: 0 }}
            className="mt-5"
            exit={reducedMotion ? { opacity: 0 } : { opacity: 0, x: 16 }}
            initial={reducedMotion ? { opacity: 0 } : { opacity: 0, x: -16 }}
            key="ideas"
            transition={{ duration: reducedMotion ? 0 : 0.28 }}
          >
            <h2 className="text-2xl font-black tracking-[-0.04em]">{copy.ideasTitle}</h2>
            <p className="mt-2 text-sm leading-6 text-petlive-muted">{copy.ideasBody}</p>
            {[
              { title: copy.ideaOne, hint: copy.ideaOneHint, goal: t('dietFocusDigestion'), tone: 'bg-petlive-sand-soft', icon: Utensils },
              { title: copy.ideaTwo, hint: copy.ideaTwoHint, goal: t('dietFocusCoat'), tone: 'bg-petlive-moss-soft', icon: Sparkles },
            ].map(({ goal: ideaGoal, hint, icon, title, tone }, index) => (
              <article className={`mt-4 overflow-hidden rounded-petlive-hero border border-petlive-rule p-5 shadow-petlive-raised ${tone}`} key={title}>
                <div className="flex items-start justify-between gap-4"><span className="grid size-12 place-items-center rounded-full bg-petlive-paper-raised/75">{createElement(icon, { className: 'size-5' })}</span><span className="petlive-data text-xs font-black text-petlive-muted">0{index + 1}</span></div>
                <h3 className="mt-7 text-xl font-black tracking-tight">{title}</h3>
                <p className="mt-2 text-sm leading-6 text-petlive-muted">{hint}</p>
                <button className="petlive-control mt-5 inline-flex min-h-11 items-center gap-2 text-sm font-extrabold" onClick={() => openCustomizer(ideaGoal)} type="button">{copy.useIdea}<ChevronRight className="size-4" /></button>
              </article>
            ))}
          </Motion.section>
        )}
      </AnimatePresence>

      <AnimatePresence initial={false}>
        {customizing ? (
          <Motion.section
            animate={{ opacity: 1, y: 0 }}
            className="scroll-mt-28 mt-6 rounded-petlive-hero border border-petlive-moss/35 bg-petlive-paper-raised p-5 shadow-petlive-sticky"
            exit={reducedMotion ? { opacity: 0 } : { opacity: 0, y: 12 }}
            initial={reducedMotion ? { opacity: 0 } : { opacity: 0, y: 18 }}
            ref={customizerRef}
            transition={{ duration: reducedMotion ? 0 : 0.3 }}
          >
            <div className="flex items-start justify-between gap-3">
              <div><h2 className="text-lg font-black tracking-tight">{copy.customTitle}</h2><p className="mt-1 text-xs leading-5 text-petlive-muted">{copy.customHint}</p></div>
              <ShieldCheck className="size-6 shrink-0 text-petlive-moss" />
            </div>
            <label className="sr-only" htmlFor="diet-goal">{t('dietGoalPlaceholder')}</label>
            <Textarea className="mt-4 min-h-28 resize-y rounded-petlive-control border-petlive-rule bg-petlive-paper text-base text-petlive-ink placeholder:text-petlive-muted" id="diet-goal" onChange={(event) => setGoal(event.target.value)} placeholder={t('dietGoalPlaceholder')} value={goal} />
            <div className="mt-3 flex flex-wrap gap-2">
              {focusTags.map((tag) => {
                const selected = selectedTags.includes(tag);
                return (
                  <button aria-pressed={selected} className={`petlive-control inline-flex min-h-10 items-center gap-1.5 rounded-full border px-3 text-xs font-bold ${selected ? 'border-petlive-moss bg-petlive-moss text-petlive-paper-raised' : 'border-petlive-rule bg-petlive-paper text-petlive-ink'}`} key={tag} onClick={() => toggleTag(tag)} type="button">
                    {selected ? <Check className="size-3.5" /> : null}{t(tag)}
                  </button>
                );
              })}
            </div>
            <Button className="petlive-control mt-5 !h-13 w-full rounded-full bg-petlive-ink text-sm font-extrabold text-petlive-paper-raised" onClick={() => start()} type="button"><Sparkles />{t('generateDietPlan')}</Button>
            <button className="petlive-control mt-2 min-h-10 w-full text-xs font-extrabold text-petlive-muted" onClick={() => { setGoal(''); setSelectedTags([]); setCustomizing(false); }} type="button">{copy.closeCustom}</button>
          </Motion.section>
        ) : null}
      </AnimatePresence>

      <p className="mt-5 flex items-start justify-center gap-2 text-center text-[11px] leading-5 text-petlive-muted"><ShieldCheck className="mt-0.5 size-4 shrink-0" />{copy.medicalNote}</p>
    </PetLivePage>
  );
}
