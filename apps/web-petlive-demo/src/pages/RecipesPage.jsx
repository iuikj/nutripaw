import { AnimatePresence, motion as Motion, useReducedMotion } from 'framer-motion';
import {
  BadgeCheck,
  Check,
  ChevronRight,
  ExternalLink,
  Leaf,
  PackageCheck,
  ShieldCheck,
  Sparkles,
} from 'lucide-react';
import { useEffect, useMemo, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import AnimatedNumber from '../components/petlive/AnimatedNumber';
import CurrentPetSelector from '../components/petlive/CurrentPetSelector';
import PetLivePage from '../components/petlive/PetLivePage';
import { Dialog, DialogDescription, DialogFooter, DialogHeader, DialogPanel, DialogPopup, DialogTitle } from '../components/ui/dialog';
import { createDietPlanResult } from '../features/petlive/dietPlan';
import { usePetLive } from '../hooks/usePetLive';

const tierIds = ['essential', 'select', 'premium'];

const replacementIngredientNames = {
  amaranth: { en: 'Amaranth', 'zh-CN': '苋米' },
  apple: { en: 'Apple', 'zh-CN': '苹果' },
  barley: { en: 'Pearled barley', 'zh-CN': '珍珠大麦' },
  beefShank: { en: 'Beef shank', 'zh-CN': '牛腱子' },
  blackberry: { en: 'Blackberry', 'zh-CN': '黑莓' },
  buckwheat: { en: 'Buckwheat', 'zh-CN': '荞麦' },
  butternutSquash: { en: 'Butternut squash', 'zh-CN': '奶油南瓜' },
  carrot: { en: 'Carrot', 'zh-CN': '胡萝卜' },
  cauliflower: { en: 'Cauliflower', 'zh-CN': '花椰菜' },
  chestnutPumpkin: { en: 'Chestnut pumpkin', 'zh-CN': '贝贝南瓜' },
  chickenBreast: { en: 'Chicken breast', 'zh-CN': '鸡胸肉' },
  codFillet: { en: 'Cod fillet', 'zh-CN': '鳕鱼柳' },
  codLoin: { en: 'Cod loin', 'zh-CN': '鳕鱼背肉' },
  cranberry: { en: 'Cranberry', 'zh-CN': '蔓越莓' },
  duckBreast: { en: 'Duck breast', 'zh-CN': '鸭胸肉' },
  duckEgg: { en: 'Duck egg', 'zh-CN': '鸭蛋' },
  duckTenderloin: { en: 'Duck tenderloin', 'zh-CN': '鸭里脊' },
  eggYolk: { en: 'Egg yolk', 'zh-CN': '蛋黄' },
  gooseEgg: { en: 'Goose egg', 'zh-CN': '鹅蛋' },
  japaneseYam: { en: 'Japanese yam', 'zh-CN': '山药' },
  millet: { en: 'Millet', 'zh-CN': '小米' },
  parsnip: { en: 'Parsnip', 'zh-CN': '欧洲防风根' },
  pear: { en: 'Pear', 'zh-CN': '梨' },
  porkTenderloin: { en: 'Pork tenderloin', 'zh-CN': '猪里脊' },
  pumpkin: { en: 'Pumpkin', 'zh-CN': '南瓜' },
  quailEgg: { en: 'Quail egg', 'zh-CN': '鹌鹑蛋' },
  rolledOats: { en: 'Rolled oats', 'zh-CN': '燕麦片' },
  seaBass: { en: 'Sea bass', 'zh-CN': '海鲈鱼' },
  trout: { en: 'Trout', 'zh-CN': '鳟鱼' },
  turkeyBreast: { en: 'Turkey breast', 'zh-CN': '火鸡胸肉' },
  turkeyDrumstick: { en: 'Turkey drumstick', 'zh-CN': '火鸡腿肉' },
  venison: { en: 'Venison', 'zh-CN': '鹿肉' },
  wholeEgg: { en: 'Whole egg', 'zh-CN': '全蛋' },
  wildRice: { en: 'Wild rice', 'zh-CN': '菰米' },
  yam: { en: 'Yam', 'zh-CN': '白薯' },
  zucchini: { en: 'Zucchini', 'zh-CN': '西葫芦' },
};

const replacementMocks = {
  essential: {
    blueberry: ['apple', 'pear'],
    brownRice: ['rolledOats', 'millet'],
    chickenThigh: ['porkTenderloin', 'turkeyDrumstick'],
    egg: ['eggYolk', 'quailEgg'],
    eggYolk: ['wholeEgg', 'quailEgg'],
    pumpkin: ['carrot', 'zucchini'],
    sweetPotato: ['yam', 'pumpkin'],
    turkeyBreast: ['chickenBreast', 'porkTenderloin'],
  },
  select: {
    butternutSquash: ['pumpkin', 'cauliflower'],
    chickenThigh: ['turkeyBreast', 'beefShank'],
    egg: ['quailEgg', 'duckEgg'],
    pumpkin: ['zucchini', 'cauliflower'],
    quinoa: ['buckwheat', 'barley'],
    salmon: ['trout', 'codFillet'],
    sweetPotato: ['yam', 'butternutSquash'],
    turkeyBreast: ['beefShank', 'duckBreast'],
  },
  premium: {
    atlanticSalmon: ['seaBass', 'codLoin'],
    blueberry: ['blackberry', 'cranberry'],
    butternutSquash: ['chestnutPumpkin', 'parsnip'],
    egg: ['gooseEgg', 'quailEgg'],
    quinoa: ['amaranth', 'wildRice'],
    rabbitLoin: ['venison', 'duckTenderloin'],
    sweetPotato: ['japaneseYam', 'chestnutPumpkin'],
  },
};

const createEmptyReplacementSelections = () => Object.fromEntries(tierIds.map((tierId) => [tierId, {}]));

const getReplacementName = (key, locale) => replacementIngredientNames[key]?.[locale]
  || replacementIngredientNames[key]?.en
  || key;

const replacementHintKeys = {
  essential: 'essentialReplacementHint',
  select: 'selectReplacementHint',
  premium: 'premiumReplacementHint',
};

function getReplacementOptions({ copy, ingredient, locale, tier }) {
  const alternativeKeys = replacementMocks[tier]?.[ingredient.key] || [];
  return [
    {
      detail: copy.keepOriginal,
      key: ingredient.key,
      name: ingredient.name,
      original: true,
    },
    ...alternativeKeys.map((key) => ({
      detail: copy[replacementHintKeys[tier]],
      key,
      name: getReplacementName(key, locale),
      original: false,
    })),
  ];
}

function getDisplayedIngredient({ ingredient, locale, selection }) {
  const replacementKey = selection?.[ingredient.key];
  if (!replacementKey) return { ...ingredient, replaced: false };
  return {
    ...ingredient,
    key: `${ingredient.key}:${replacementKey}`,
    name: getReplacementName(replacementKey, locale),
    originalKey: ingredient.key,
    replaced: true,
  };
}

const pageCopy = {
  en: {
    title: '{name}’s {plan}',
    subtitle: 'Current batch · {days} days',
    whyEyebrow: 'Nutrition summary',
    whyTitle: 'Why this plan fits',
    adult: 'adult',
    ageUnit: 'm',
    energy: 'Energy target',
    energyUnit: 'kcal / day',
    protein: 'Protein target',
    proteinValue: '≥ 30%',
    dryMatter: 'dry-matter basis',
    focus: 'Primary support',
    references: 'Reference: AAFCO / FEDIAF',
    knowledge: 'Nutrition library 2026.06',
    recipeEyebrow: 'Fresh ingredient plan',
    recipeTitle: 'Today’s measured page',
    recipeHint: 'Prepare the listed daily amounts after confirming the selected tier.',
    dailyMenu: 'Daily menu',
    oneDailyPack: '1 measured nutrition pack',
    standardMet: 'Daily balance checked for this nutrition target',
    replaceAction: 'Choose a replacement for {ingredient}',
    replaceOrder: 'Same-tier replacement',
    replaceTitle: 'Swap {ingredient}',
    replaceBody: 'Pick one option. The daily amount stays at {grams} g.',
    keepOriginal: 'Keep the current ingredient',
    essentialReplacementHint: 'An everyday option in the Essential tier',
    selectReplacementHint: 'A varied option in the Select tier',
    premiumReplacementHint: 'A selected cut in the Premium tier',
    replacementSelected: 'Replacement selected',
    replacementCancel: 'Not now',
    replacementConfirm: 'Confirm swap',
    replacementReceiptNote: 'Replacement names are shown with the current tier budget estimate.',
    costEyebrow: 'This batch · grocery guide',
    costTitle: 'Plan this batch with everyday grocery prices',
    costBody: 'Estimated from current regional retail ranges. Choose familiar cuts and adjust for local availability.',
    homeCooked: 'Buy it yourself',
    perDay: '/ day',
    preparedFresh: 'Comparable prepared fresh food',
    save: 'Save about {percent}%',
    monthly: '30-day grocery estimate',
    pricePer500: 'per 500 g',
    dailyUse: '{grams} g today',
    packCost: 'Measured supplement pack',
    retailNote: 'Retail estimate, not a checkout quote. Regional brand, cut and season will change the final price.',
    sourceUpdated: 'Updated {date}',
    sourceOpen: 'View source anchor',
    shoppingBatch: 'This FreshCook batch',
    shoppingHint: '{days} days, {grams} g total',
    packEyebrow: 'Nutrition pack',
    packTitle: 'Measured for the current batch',
    packBody: 'Add 1 full sachet each day for {count} days of meals. Use only with this batch; do not split or increase it on your own.',
    pouchDaily: 'Daily sachets',
    pouchCycle: '{count} sachets / current batch',
    pouchDelivery: 'Estimated arrival {date}',
    pouchSync: 'Formula checked for this recipe and daily serving',
  },
  'zh-CN': {
    title: '{name} 的{plan}',
    subtitle: '当前批次 · {days} 天',
    whyEyebrow: '营养建议摘要',
    whyTitle: '为什么推荐这份计划',
    adult: '成年期',
    ageUnit: '月龄',
    energy: '能量目标',
    energyUnit: 'kcal / 天',
    protein: '蛋白目标',
    proteinValue: '≥ 30%',
    dryMatter: '以干物质计',
    focus: '重点支持',
    references: '参考 AAFCO / FEDIAF',
    knowledge: '营养知识库 2026.06',
    recipeEyebrow: '鲜食材计划',
    recipeTitle: '今天照这一页准备',
    recipeHint: '确认食材档位后，按本页每日克数准备。',
    dailyMenu: '每日菜单',
    oneDailyPack: '定量营养包 1 袋',
    standardMet: '每日营养已按当前目标完成校验',
    replaceAction: '为{ingredient}选择替换食材',
    replaceOrder: '同档替换单',
    replaceTitle: '替换{ingredient}',
    replaceBody: '选一项即可，每日份量仍按 {grams} g 准备。',
    keepOriginal: '保留当前食材',
    essentialReplacementHint: '轻享档常见食材，可等量替换',
    selectReplacementHint: '品质档风味变化，可等量替换',
    premiumReplacementHint: '臻享档精选部位，可等量替换',
    replacementSelected: '已替换',
    replacementCancel: '暂不更换',
    replacementConfirm: '确认替换',
    replacementReceiptNote: '替换食材已同步显示，金额沿用当前档位的 mock 预算。',
    costEyebrow: '本批次采购参考',
    costTitle: '按常见零售价准备本批次食材',
    costBody: '优先选择日常可买到的部位；实际价格会随地区、品牌和季节变化。',
    homeCooked: '自己采购',
    perDay: '/ 天',
    preparedFresh: '同类成品鲜粮',
    save: '约省 {percent}%',
    monthly: '30 天食材预估',
    pricePer500: '每 500 g',
    dailyUse: '今日用 {grams} g',
    packCost: '定量营养补充包',
    retailNote: '这是零售估算，不是结算报价。品牌、部位、地区与季节会影响最终价格。',
    sourceUpdated: '更新于 {date}',
    sourceOpen: '查看价格锚点',
    shoppingBatch: '本次 FreshCook 批次',
    shoppingHint: '覆盖 {days} 天，共 {grams} g',
    packEyebrow: '营养补剂包',
    packTitle: '定量袋装，整袋加入',
    packBody: '每天 1 袋，对应 {count} 天餐量。仅用于本计划指定批次，不建议拆分或自行增减。',
    pouchDaily: '每日独立小袋',
    pouchCycle: '{count} 袋 / 当前批次',
    pouchDelivery: '预计 {date} 送达',
    pouchSync: '配方已按本食谱与每日份量校验',
  },
};

const interpolate = (value, variables = {}) => Object.entries(variables)
  .reduce((result, [key, replacement]) => result.replaceAll(`{${key}}`, replacement), value);

export default function RecipesPage() {
  const location = useLocation();
  const navigate = useNavigate();
  const { devices, locale, selectedPet, t } = usePetLive();
  const copy = pageCopy[locale] || pageCopy.en;
  const [tier, setTier] = useState('select');
  const [direction, setDirection] = useState(1);
  const [replacementSelections, setReplacementSelections] = useState(createEmptyReplacementSelections);
  const runContext = location.state?.runContext;
  const mismatchedRun = Boolean(runContext?.petId && runContext.petId !== selectedPet.id);
  const device = runContext?.device || devices.find((item) => item.online) || devices[0];
  const presetId = runContext?.presetId || runContext?.result?.presetId;
  const plan = useMemo(() => {
    if (runContext?.result?.petId === selectedPet.id && runContext?.locale === locale && tier === 'select') return runContext.result;
    return createDietPlanResult({ pet: selectedPet, device, locale, tier, presetId });
  }, [device, locale, presetId, runContext, selectedPet, tier]);

  useEffect(() => {
    if (mismatchedRun) navigate('/recipes', { replace: true });
  }, [mismatchedRun, navigate]);

  const changeTier = (nextTier) => {
    if (nextTier === tier) return;
    setDirection(tierIds.indexOf(nextTier) > tierIds.indexOf(tier) ? 1 : -1);
    setTier(nextTier);
  };

  if (mismatchedRun) return null;

  return (
    <PetLivePage
      action={<CurrentPetSelector avatarOnly onSelect={() => navigate('/recipes', { replace: true })} />}
      back
      className="!bg-petlive-paper"
      onBack={() => navigate('/recipes')}
      subtitle={interpolate(copy.subtitle, { days: plan.coverageDays })}
      title={interpolate(copy.title, { name: selectedPet.name, plan: plan.planName })}
    >
      <WhyRecipeBook copy={copy} plan={plan} selectedPet={selectedPet} />
      <RecipeBook copy={copy} direction={direction} locale={locale} onReplacementChange={setReplacementSelections} onTierChange={changeTier} plan={plan} replacementSelections={replacementSelections} t={t} tier={tier} />
      <MarketCostReceipt copy={copy} locale={locale} plan={plan} replacementSelections={replacementSelections} />
      <SupplementPouch copy={copy} direction={direction} locale={locale} plan={plan} t={t} tier={tier} />
      <p className="mt-8 flex items-start justify-center gap-2 text-center text-[11px] leading-5 text-petlive-muted"><ShieldCheck className="mt-0.5 size-4 shrink-0" />{plan.caution}</p>
    </PetLivePage>
  );
}

function WhyRecipeBook({ copy, plan, selectedPet }) {
  const reducedMotion = useReducedMotion();
  return (
    <Motion.section
      animate={{ opacity: 1, y: 0 }}
      className="relative mt-2 border-b-2 border-petlive-ink pb-6"
      initial={reducedMotion ? false : { opacity: 0, y: 14 }}
      transition={{ duration: reducedMotion ? 0 : 0.42, ease: [0.16, 1, 0.3, 1] }}
    >
      <div className="flex items-center gap-2 text-xs font-black text-petlive-moss"><span className="grid size-8 place-items-center rounded-petlive-control bg-petlive-moss-soft">A</span>{copy.whyEyebrow}</div>
      <h2 className="mt-3 text-2xl font-black tracking-[-0.04em]">{copy.whyTitle}</h2>

      <div className="mt-5 grid grid-cols-[52px_minmax(0,1fr)_auto] items-center gap-3 rounded-petlive-surface bg-petlive-paper px-3 py-3">
        <span className="grid size-13 place-items-center overflow-hidden rounded-full bg-petlive-paper-2"><img alt="" className="size-full object-contain" src={selectedPet.photo} /></span>
        <div className="min-w-0"><p className="truncate text-sm font-extrabold">{selectedPet.breed} · {copy.adult}</p><p className="mt-1 truncate text-xs text-petlive-muted">{selectedPet.weight} kg · {selectedPet.ageMonths} {copy.ageUnit}</p></div>
        <BadgeCheck className="size-5 text-petlive-moss" />
      </div>

      <dl className="mt-3 grid grid-cols-3 gap-2">
        <Metric label={copy.energy} value={`${plan.dailyCalories}`} detail={copy.energyUnit} />
        <Metric label={copy.protein} value={copy.proteinValue} detail={copy.dryMatter} />
        <Metric label={copy.focus} value={plan.supportLabel} detail={plan.goal} />
      </dl>

      <p className="mt-4 text-sm leading-6 text-petlive-ink-2">{plan.recommendation}</p>
      <footer className="mt-4 flex flex-wrap items-center justify-between gap-2 border-t border-petlive-rule pt-3 text-[11px] text-petlive-muted"><span>{copy.references}</span><span className="petlive-data">{copy.knowledge}</span></footer>
    </Motion.section>
  );
}

function Metric({ detail, label, value }) {
  return (
    <div className="min-w-0 rounded-petlive-surface bg-petlive-moss-soft p-2.5">
      <dt className="truncate text-[10px] font-bold text-petlive-muted">{label}</dt>
      <dd className="petlive-data mt-2 truncate text-base font-black">{value}</dd>
      <p className="mt-1 line-clamp-2 text-[9px] leading-3 text-petlive-muted">{detail}</p>
    </div>
  );
}

function RecipeBook({ copy, direction, locale, onReplacementChange, onTierChange, plan, replacementSelections, t, tier }) {
  const reducedMotion = useReducedMotion();
  const [replacementDialogOpen, setReplacementDialogOpen] = useState(false);
  const [replacementDraft, setReplacementDraft] = useState(null);
  const tierSelections = replacementSelections[tier] || {};

  const openReplacementDialog = (ingredient) => {
    setReplacementDraft({
      draftKey: tierSelections[ingredient.key] || ingredient.key,
      ingredient,
      tier,
    });
    setReplacementDialogOpen(true);
  };

  const confirmReplacement = () => {
    if (!replacementDraft) return;
    const { draftKey, ingredient, tier: replacementTier } = replacementDraft;
    onReplacementChange((current) => {
      const nextTierSelections = { ...current[replacementTier] };
      if (draftKey === ingredient.key) delete nextTierSelections[ingredient.key];
      else nextTierSelections[ingredient.key] = draftKey;
      return { ...current, [replacementTier]: nextTierSelections };
    });
    setReplacementDialogOpen(false);
  };

  return (
    <>
      <section aria-labelledby="recipe-book-title" className="relative mt-10">
        <div className="relative z-20 flex items-end gap-1 pl-7 pr-4" role="tablist">
          {tierIds.map((id, index) => {
            const selected = tier === id;
            const tones = ['bg-petlive-sand-soft', 'bg-petlive-moss-soft', 'bg-[#e9d2c8]'];
            return (
              <button
                aria-controls="active-recipe-page"
                aria-selected={selected}
                className={`petlive-control relative min-h-10 flex-1 rounded-t-petlive-control border border-b-0 border-petlive-rule px-2 pb-2 pt-2 text-[11px] font-black shadow-[0_-5px_12px_-9px_oklch(26.5%_0.015_150/0.4)] transition-transform ${tones[index]} ${selected ? 'z-20 text-petlive-ink' : 'text-petlive-muted'}`}
                key={id}
                onClick={() => onTierChange(id)}
                role="tab"
                style={{ transform: `translateY(${selected ? 1 : 6 + index}px) rotate(${index - 1}deg)` }}
                type="button"
              >
                {t(id)}
              </button>
            );
          })}
        </div>

        <div className="relative" style={{ perspective: reducedMotion ? undefined : '1200px' }}>
          <span aria-hidden className="absolute inset-x-1 top-2 h-full translate-x-2 translate-y-2 rotate-[0.8deg] rounded-petlive-surface border border-petlive-rule bg-petlive-paper-3" />
          <span aria-hidden className="absolute inset-x-0.5 top-1 h-full translate-x-1 translate-y-1 rotate-[-0.45deg] rounded-petlive-surface border border-petlive-rule bg-petlive-paper-2" />
          <AnimatePresence initial={false} mode="wait" custom={direction}>
            <Motion.article
              animate={{ opacity: 1, rotateY: 0, x: 0 }}
              className="relative overflow-hidden rounded-petlive-surface border border-petlive-rule bg-petlive-paper-raised shadow-petlive-raised"
              custom={direction}
              exit={reducedMotion ? { opacity: 0 } : { opacity: 0, rotateY: direction * -8, x: direction * -12 }}
              id="active-recipe-page"
              initial={reducedMotion ? { opacity: 0 } : { opacity: 0, rotateY: direction * 9, x: direction * 14 }}
              key={tier}
              role="tabpanel"
              style={{ transformOrigin: direction > 0 ? 'right center' : 'left center' }}
              transition={{ duration: reducedMotion ? 0 : 0.28, ease: [0.16, 1, 0.3, 1] }}
            >
              <span aria-hidden className="absolute left-4 top-10 size-3.5 rounded-full border border-petlive-rule bg-petlive-paper shadow-[inset_0_1px_2px_oklch(26.5%_0.015_150/0.14)]" />
              <span aria-hidden className="absolute bottom-10 left-4 size-3.5 rounded-full border border-petlive-rule bg-petlive-paper shadow-[inset_0_1px_2px_oklch(26.5%_0.015_150/0.14)]" />
              <span aria-hidden className="absolute inset-y-0 left-10 w-px bg-petlive-sand/45" />
              <div className="py-6 pl-11 pr-4 sm:pl-14 sm:pr-6">
                <header className="flex items-baseline justify-between gap-3 border-b-2 border-petlive-ink pb-3">
                  <div className="min-w-0"><p className="text-[10px] font-black uppercase tracking-[0.1em] text-petlive-moss">{copy.recipeEyebrow}</p><h2 className="mt-1 truncate text-lg font-black tracking-tight" id="recipe-book-title">{t('dailyFormula')}</h2></div>
                  <span className="petlive-data shrink-0 text-xs font-bold text-petlive-muted">{plan.petName} · <AnimatedNumber locale={locale} value={plan.dailyCalories} /> kcal</span>
                </header>
                <ul className="petlive-recipe-lines mt-1">
                  {plan.ingredients.map((ingredient) => {
                    const displayedIngredient = getDisplayedIngredient({ ingredient, locale, selection: tierSelections });
                    return (
                      <li className="h-9 text-sm" key={ingredient.key}>
                        <button
                          aria-label={interpolate(copy.replaceAction, { ingredient: ingredient.name })}
                          className="petlive-control group flex h-9 w-full cursor-pointer items-center gap-1.5 text-left outline-none focus-visible:ring-2 focus-visible:ring-petlive-focus focus-visible:ring-offset-1"
                          onClick={() => openReplacementDialog(ingredient)}
                          type="button"
                        >
                          <ChevronRight aria-hidden className="size-4 shrink-0 text-petlive-moss transition-transform group-hover:translate-x-0.5 motion-reduce:transition-none" strokeWidth={2.4} />
                          <span className="flex min-w-0 flex-1 items-center gap-1.5">
                            <span className={`min-w-0 truncate font-semibold text-petlive-ink ${displayedIngredient.replaced ? 'underline decoration-petlive-sand decoration-2 underline-offset-4' : ''}`}>{displayedIngredient.name}</span>
                            {displayedIngredient.replaced ? <Check aria-label={copy.replacementSelected} className="size-3.5 shrink-0 -rotate-6 text-petlive-moss" strokeWidth={2.8} /> : null}
                          </span>
                          <span className="petlive-data shrink-0 font-bold text-petlive-ink-2"><AnimatedNumber locale={locale} value={ingredient.dailyGrams} /> g</span>
                        </button>
                      </li>
                    );
                  })}
                  <li className="flex h-9 items-center gap-2 text-xs text-petlive-muted"><Leaf aria-hidden className="size-3.5 shrink-0 text-petlive-sand" /><span className="min-w-0 truncate">{t('supplements')} · {plan.supplement.name}</span></li>
                </ul>
                <footer className="mt-3 flex items-baseline justify-between gap-4 border-t border-petlive-rule pt-3.5">
                  <div><span className="text-xs font-bold uppercase tracking-[0.08em] text-petlive-muted">{t('dailyServing')}</span><p className="mt-1 text-[10px] font-bold text-petlive-moss">{copy.standardMet}</p></div>
                  <span className="petlive-data text-xl font-black text-petlive-ink"><AnimatedNumber locale={locale} value={plan.dailyServingGrams} /> g</span>
                </footer>
              </div>
            </Motion.article>
          </AnimatePresence>
        </div>
      </section>

      {replacementDraft ? (
        <IngredientReplacementDialog
          copy={copy}
          draftKey={replacementDraft.draftKey}
          ingredient={replacementDraft.ingredient}
          locale={locale}
          onConfirm={confirmReplacement}
          onDraftChange={(draftKey) => setReplacementDraft((current) => ({ ...current, draftKey }))}
          onOpenChange={setReplacementDialogOpen}
          open={replacementDialogOpen}
          t={t}
          tier={replacementDraft.tier}
        />
      ) : null}
    </>
  );
}

function IngredientReplacementDialog({ copy, draftKey, ingredient, locale, onConfirm, onDraftChange, onOpenChange, open, t, tier }) {
  const options = getReplacementOptions({ copy, ingredient, locale, tier });
  return (
    <Dialog onOpenChange={onOpenChange} open={open}>
      <DialogPopup className="max-w-[390px] border-0 !bg-transparent text-petlive-ink shadow-none before:hidden">
        <span aria-hidden className="pointer-events-none absolute inset-1 translate-x-2 translate-y-2 rotate-[1.8deg] rounded-petlive-hero border border-petlive-rule bg-petlive-paper-3 shadow-petlive-raised" />
        <span aria-hidden className="pointer-events-none absolute inset-0 translate-x-1 translate-y-1 rotate-[-0.8deg] rounded-petlive-hero border border-petlive-rule bg-petlive-paper-2" />
        <div className="relative z-10 flex max-h-full w-full flex-col overflow-hidden rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised shadow-petlive-sticky">
          <DialogHeader className="items-start border-b border-dashed border-petlive-rule-2 px-5 pb-4 text-left sm:px-6">
            <span className="inline-flex -rotate-1 rounded-full bg-petlive-moss-soft px-3 py-1 text-[10px] font-black text-petlive-moss">{copy.replaceOrder} · {t(tier)}</span>
            <DialogTitle className="font-petlive-body text-2xl font-black tracking-[-0.04em] text-petlive-ink">{interpolate(copy.replaceTitle, { ingredient: ingredient.name })}</DialogTitle>
            <DialogDescription className="text-sm leading-5 text-petlive-muted">{interpolate(copy.replaceBody, { grams: ingredient.dailyGrams })}</DialogDescription>
          </DialogHeader>

          <DialogPanel className="px-4 py-3 sm:px-5">
            <div className="space-y-2" role="radiogroup">
              {options.map((option, index) => {
                const selected = draftKey === option.key;
                return (
                  <button
                    aria-checked={selected}
                    className={`petlive-control grid min-h-17 w-full cursor-pointer grid-cols-[32px_minmax(0,1fr)_auto] items-center gap-3 rounded-petlive-surface border px-3 py-2.5 text-left transition-[transform,background-color,border-color] focus-visible:ring-2 focus-visible:ring-petlive-focus focus-visible:ring-offset-2 focus-visible:ring-offset-petlive-paper-raised motion-reduce:transition-none ${selected ? 'border-petlive-moss bg-petlive-moss-soft' : 'border-petlive-rule bg-petlive-paper hover:bg-petlive-paper-2'}`}
                    key={option.key}
                    onClick={() => onDraftChange(option.key)}
                    role="radio"
                    style={{ transform: `rotate(${selected ? (index % 2 === 0 ? -0.35 : 0.35) : 0}deg)` }}
                    type="button"
                  >
                    <span className={`grid size-8 place-items-center rounded-[42%_58%_48%_52%/55%_43%_57%_45%] border-2 ${selected ? 'border-petlive-moss bg-petlive-paper-raised text-petlive-moss' : 'border-petlive-rule-2 bg-petlive-paper-2 text-transparent'}`}>
                      <Check aria-hidden className="size-5 -rotate-8" strokeWidth={2.8} />
                    </span>
                    <span className="min-w-0">
                      <strong className="block truncate text-sm font-black text-petlive-ink">{option.name}</strong>
                      <span className="mt-1 block truncate text-[10px] font-semibold text-petlive-muted">{option.detail}</span>
                    </span>
                    <span className="petlive-data text-xs font-black text-petlive-ink-2">{ingredient.dailyGrams} g</span>
                  </button>
                );
              })}
            </div>
          </DialogPanel>

          <DialogFooter className="!grid grid-cols-2 gap-2 border-t border-dashed border-petlive-rule-2 px-4 pb-4 pt-4 sm:px-5" variant="bare">
            <button className="petlive-control min-h-12 rounded-petlive-control border border-petlive-rule bg-petlive-paper-2 px-3 text-sm font-black text-petlive-ink" onClick={() => onOpenChange(false)} type="button">{copy.replacementCancel}</button>
            <button className="petlive-control min-h-12 rounded-petlive-control bg-petlive-ink px-3 text-sm font-black text-petlive-paper-raised shadow-petlive-raised" onClick={onConfirm} type="button"><Check className="mr-1 inline size-4 -rotate-6" strokeWidth={2.7} />{copy.replacementConfirm}</button>
          </DialogFooter>
        </div>
      </DialogPopup>
    </Dialog>
  );
}

function MarketCostReceipt({ copy, locale, plan, replacementSelections }) {
  const reducedMotion = useReducedMotion();
  const market = locale === 'zh-CN' ? 'cn' : 'us';
  const estimate = plan.markets[market];
  const tierSelections = replacementSelections[plan.tier] || {};
  const hasReplacements = estimate.breakdown.some((ingredient) => Boolean(tierSelections[ingredient.key]));
  const serial = `${plan.petId}-${tierReceiptCode(plan.tier)}-${market}-${plan.coverageDays}D`.toUpperCase();
  return (
    <Motion.section
      className="mt-12"
      initial={reducedMotion ? false : { opacity: 0, y: 18 }}
      transition={{ duration: reducedMotion ? 0 : 0.4 }}
      viewport={{ amount: 0.2, once: true }}
      whileInView={{ opacity: 1, y: 0 }}
    >
      <p className="text-xs font-black uppercase tracking-[0.12em] text-petlive-moss">{copy.costEyebrow}</p>
      <h2 className="mt-2 text-2xl font-black tracking-[-0.045em]">{copy.costTitle}</h2>
      <p className="mt-3 text-sm leading-6 text-petlive-muted">{copy.costBody}</p>
      <div className="petlive-receipt-shadow smart-receipt relative mt-5">
        <div className="petlive-receipt-edge bg-petlive-paper-raised px-6 pb-9 pt-9 font-petlive-data text-petlive-ink-2">
          <header className="text-center"><p className="text-base font-black tracking-[0.22em] text-petlive-ink">PETLIVE MARKET</p><p className="mt-2 text-[10px] uppercase tracking-[0.14em] text-petlive-muted">{estimate.label} · {interpolate(copy.sourceUpdated, { date: estimate.updatedAt })}</p></header>
          <div className="my-5 border-t border-dashed border-petlive-rule-2" />
          <div className="space-y-3 text-xs">
            {estimate.breakdown.map((ingredient) => {
              const replacementKey = tierSelections[ingredient.key];
              const displayName = replacementKey ? getReplacementName(replacementKey, locale) : ingredient.name;
              return (
                <div key={ingredient.key}>
                  <div className="flex items-baseline justify-between gap-4"><span className={`font-bold text-petlive-ink ${replacementKey ? 'underline decoration-petlive-sand decoration-2 underline-offset-4' : ''}`}>{displayName}</span><strong>{ingredient.dailyCostLabel}</strong></div>
                  <p className="mt-1 text-[10px] text-petlive-muted">{ingredient.unitPriceLabel} {copy.pricePer500} / {interpolate(copy.dailyUse, { grams: ingredient.dailyGrams })}</p>
                </div>
              );
            })}
            <div className="flex items-baseline justify-between gap-4"><span>{copy.packCost}</span><strong>{formatEstimateMoney(estimate.supplementCost, estimate.currency)}</strong></div>
          </div>
          {hasReplacements ? <p className="mt-4 border-l-2 border-petlive-sand pl-3 font-petlive-body text-[10px] leading-4 text-petlive-muted">{copy.replacementReceiptNote}</p> : null}
          <div className="my-5 border-t border-dashed border-petlive-rule-2" />
          <div className="flex items-end justify-between gap-4"><div><p className="text-[10px] uppercase tracking-[0.08em] text-petlive-muted">{copy.homeCooked}</p><strong className="mt-1 block text-3xl tracking-tight text-petlive-ink">{estimate.dailyCostLabel}</strong></div><span className="rounded-full bg-petlive-sand-soft px-3 py-1.5 font-petlive-body text-xs font-black text-petlive-ink">{interpolate(copy.save, { percent: estimate.savingsPercent })}</span></div>
          <div className="mt-4 space-y-2 border-t-2 border-petlive-ink-2 pt-4 text-xs">
            <div className="flex items-baseline justify-between gap-4"><span>{copy.preparedFresh}</span><span className="line-through">{estimate.preparedDailyCostLabel}</span></div>
            <div className="flex items-baseline justify-between gap-4"><span>{copy.monthly}</span><strong>{estimate.monthlyCostLabel}</strong></div>
            <div className="flex items-baseline justify-between gap-4"><span>{copy.shoppingBatch}</span><strong>{interpolate(copy.shoppingHint, { days: plan.coverageDays, grams: plan.batchGrams })}</strong></div>
          </div>
          <div aria-hidden className="mt-7"><div className="petlive-barcode mx-auto h-9 w-44 text-petlive-ink" /><p className="mt-1.5 text-center text-[10px] tracking-[0.22em] text-petlive-muted">{serial}</p></div>
          <p className="mt-5 font-petlive-body text-[10px] leading-4 text-petlive-muted">{copy.retailNote}</p>
          <div className="mt-3 flex flex-wrap items-center justify-between gap-2 text-[10px] font-bold text-petlive-muted"><span>{estimate.source}</span><a className="petlive-control inline-flex min-h-9 items-center gap-1 text-petlive-ink underline decoration-petlive-rule-2 underline-offset-4" href={estimate.sourceUrl} rel="noreferrer" target="_blank">{copy.sourceOpen}<ExternalLink className="size-3" /></a></div>
        </div>
      </div>
    </Motion.section>
  );
}

function tierReceiptCode(tier) {
  return tierIds.indexOf(tier) + 1;
}

function formatEstimateMoney(value, currency) {
  const symbol = currency === 'CNY' ? '¥' : '$';
  const digits = value >= 10 ? 1 : 2;
  return `${symbol}${value.toFixed(digits).replace(/\.00$/, '').replace(/(\.\d)0$/, '$1')}`;
}

const pouchTones = {
  oat: 'oklch(82% 0.055 78)',
  sage: 'oklch(72% 0.055 150)',
  terracotta: 'oklch(68% 0.095 42)',
};

function formatDeliveryDate(locale) {
  const delivery = new Date();
  delivery.setDate(delivery.getDate() + 1);
  return new Intl.DateTimeFormat(locale, { month: 'short', day: 'numeric' }).format(delivery);
}

function SupplementPouch({ copy, direction, locale, plan, t, tier }) {
  const reducedMotion = useReducedMotion();
  const nutrients = plan.supplement.formula.split(' · ');
  return (
    <section className="mt-12 overflow-hidden px-1">
      <p className="text-xs font-black uppercase tracking-[0.12em] text-petlive-moss">{copy.packEyebrow}</p>
      <h2 className="mt-2 max-w-[15ch] text-2xl font-black tracking-[-0.045em]">{copy.packTitle}</h2>
      <p className="mt-3 text-sm leading-6 text-petlive-muted">{interpolate(copy.packBody, { count: plan.coverageDays })}</p>

      <AnimatePresence initial={false} mode="wait" custom={direction}>
        <Motion.div
          animate={{ opacity: 1, x: 0 }}
          className="mt-6 grid grid-cols-[46%_minmax(0,1fr)] items-center gap-5"
          custom={direction}
          exit={reducedMotion ? { opacity: 0 } : { opacity: 0, x: direction * -44 }}
          initial={reducedMotion ? { opacity: 0 } : { opacity: 0, x: direction * 44 }}
          key={tier}
          transition={{ duration: reducedMotion ? 0 : 0.32, ease: [0.16, 1, 0.3, 1] }}
        >
          <div className="nutrition-paper-pouch relative mx-auto min-h-[230px] w-full max-w-[160px] overflow-hidden px-4 pb-5 pt-10 text-petlive-ink shadow-[8px_16px_24px_-16px_oklch(26.5%_0.015_150/0.55)]" style={{ '--pouch-color': pouchTones[plan.supplement.tone] }}>
            <span aria-hidden className="absolute inset-x-0 top-3 border-t-2 border-dashed border-petlive-ink/20" />
            <p className="petlive-data text-[9px] font-black uppercase tracking-[0.18em]">PetLive Nutrition</p>
            <span className="mt-5 grid size-11 place-items-center rounded-full border border-petlive-ink/20 bg-petlive-paper-raised/55"><Leaf className="size-5" /></span>
            <p className="mt-5 text-lg font-black leading-5">{plan.supplement.name}</p>
            <p className="mt-3 text-[10px] font-bold leading-4 text-petlive-ink/65">{t(tier)}<br />{plan.petName}</p>
            <div aria-hidden className="absolute inset-x-4 bottom-4 h-1 rounded-full bg-petlive-ink/14" />
          </div>

          <div className="min-w-0">
            <PackageCheck className="size-7 text-petlive-sand" strokeWidth={1.7} />
            <p className="mt-3 text-xs font-bold text-petlive-muted">{copy.pouchDaily}</p>
            <p className="petlive-data mt-1 text-xl font-black">{interpolate(copy.pouchCycle, { count: plan.coverageDays })}</p>
            <span className="mt-3 inline-flex rounded-full bg-petlive-moss-soft px-3 py-1.5 text-xs font-semibold text-petlive-moss">{interpolate(copy.pouchDelivery, { date: formatDeliveryDate(locale) })}</span>
            <div className="mt-4 flex flex-wrap gap-2">{nutrients.map((nutrient) => <span className="rounded-full bg-petlive-paper-2 px-2.5 py-1.5 text-[10px] font-extrabold" key={nutrient}>{nutrient}</span>)}</div>
            <p className="mt-4 flex items-start gap-2 text-[10px] font-bold leading-4 text-petlive-muted"><Sparkles className="mt-0.5 size-3.5 shrink-0 text-petlive-moss" />{copy.pouchSync}</p>
          </div>
        </Motion.div>
      </AnimatePresence>
      <div className="mt-5 flex items-center justify-center gap-2" aria-label={copy.pouchSync}>{tierIds.map((id, index) => <span aria-hidden className={`h-1.5 rounded-full transition-all ${tier === id ? 'w-6 bg-petlive-ink' : 'w-1.5 bg-petlive-rule-2'}`} key={id || index} />)}</div>
    </section>
  );
}
