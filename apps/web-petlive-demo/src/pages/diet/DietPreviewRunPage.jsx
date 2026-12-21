import { AnimatePresence, motion as Motion, useReducedMotion } from 'framer-motion';
import { Check, Circle, FileCheck2, FlaskConical, Lightbulb, RotateCcw, Search, Square, Utensils } from 'lucide-react';
import { useEffect, useRef, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import PetLivePage from '../../components/petlive/PetLivePage';
import ConfirmDialog from '../../components/ui/ConfirmDialog';
import { Button } from '../../components/ui/button';
import { createDietRunInput } from '../../features/petlive/dietPlan';
import { useMockDietPlanStream } from '../../hooks/useMockDietPlanStream';
import { usePetLive } from '../../hooks/usePetLive';

const stageIcons = [Search, Utensils, FileCheck2];

export default function DietPreviewRunPage() {
  const navigate = useNavigate();
  const location = useLocation();
  const reducedMotion = useReducedMotion();
  const { devices, locale, selectedPet, t } = usePetLive();
  const [cancelOpen, setCancelOpen] = useState(false);
  const completionStartedRef = useRef(false);
  const [runContext] = useState(() => {
    const supplied = location.state?.runContext;
    if (supplied?.petId && supplied?.result?.petId === supplied.petId && supplied?.pet) return supplied;
    const device = devices.find((item) => item.online) || devices[0];
    return createDietRunInput({ pet: selectedPet, device, locale });
  });
  const stream = useMockDietPlanStream({
    locale: runContext.locale,
    pet: runContext.pet,
    plan: runContext.result,
    requirement: runContext.requirement,
  });
  const currentStep = stream.steps[stream.stepIndex];
  const StageIcon = stageIcons[stream.stepIndex] || FlaskConical;

  useEffect(() => {
    if (!stream.completed || completionStartedRef.current) return undefined;
    completionStartedRef.current = true;
    const timer = window.setTimeout(() => {
      navigate('/recipes/result', { replace: true, state: { runContext } });
    }, reducedMotion ? 0 : 500);
    return () => window.clearTimeout(timer);
  }, [navigate, reducedMotion, runContext, stream.completed]);

  const requestBack = () => {
    if (stream.status === 'cancelled') navigate('/recipes');
    else setCancelOpen(true);
  };

  return (
    <PetLivePage back className="!bg-petlive-paper pb-10 !text-petlive-ink" onBack={requestBack} subtitle={t('previewRunSubtitle')} title={t('planGenerating')}>
      <section className="rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-4 shadow-petlive-raised">
        <div className="grid grid-cols-[52px_minmax(0,1fr)_auto] items-center gap-3">
          <span className="relative grid size-13 place-items-center overflow-hidden rounded-full bg-petlive-paper-2">
            <img alt={runContext.petName} className="size-full object-contain" src={runContext.pet.photo} />
            <span aria-hidden className="absolute bottom-0 right-0 size-3 rounded-full border-2 border-petlive-paper-raised bg-petlive-sand" />
          </span>
          <div className="min-w-0"><h2 className="truncate text-base font-extrabold">{t('planningFor', { name: runContext.petName })}</h2><p className="mt-1 truncate text-xs text-petlive-muted">{runContext.breed} · {runContext.weight} kg · {runContext.deviceName}</p></div>
          <span aria-label={stream.completed ? t('completed') : stream.status === 'cancelled' ? t('runStoppedLabel') : t('agentRunning')} className={`size-3 rounded-full ${stream.completed ? 'bg-petlive-positive' : stream.status === 'cancelled' ? 'bg-petlive-destructive' : 'animate-pulse bg-petlive-warning motion-reduce:animate-none'}`} role="status" />
        </div>
        <p className="mt-4 border-t border-petlive-rule pt-3 text-xs leading-5 text-petlive-muted"><strong className="text-petlive-ink">{t('dietRequirementTitle')}:</strong> {runContext.requirement}</p>
      </section>

      <section className="relative mt-8" style={{ perspective: reducedMotion ? undefined : '1200px' }}>
        <div aria-hidden className="absolute inset-x-4 top-3 h-full rounded-petlive-hero border border-petlive-rule bg-petlive-paper-2 opacity-70" />
        <div aria-hidden className="absolute inset-x-8 top-6 h-full rounded-petlive-hero border border-petlive-rule bg-petlive-paper-3 opacity-45" />
        <AnimatePresence initial={false} mode="wait">
          <Motion.article
            animate={{ opacity: 1, rotateY: 0, y: 0 }}
            className="relative z-10 min-h-[330px] rounded-petlive-hero border border-petlive-sand/60 bg-petlive-paper-raised p-5 shadow-petlive-sticky"
            exit={reducedMotion ? { opacity: 0 } : { opacity: 0, rotateY: -18, y: -8 }}
            initial={reducedMotion ? { opacity: 0 } : { opacity: 0, rotateY: 18, y: 8 }}
            key={stream.stepIndex}
            transition={{ duration: reducedMotion ? 0 : 0.28 }}
          >
            <header className="flex items-start justify-between gap-3">
              <div className="flex min-w-0 items-start gap-3"><span className="grid size-10 shrink-0 place-items-center rounded-full bg-petlive-moss-soft text-petlive-moss"><StageIcon className="size-5" /></span><div className="min-w-0"><p className="text-xs font-bold text-petlive-muted">{t('stageNumber', { current: stream.stepIndex + 1, total: stream.steps.length || 3 })}</p><h2 className="mt-1 text-xl font-black">{currentStep?.title || t('planStarting')}</h2></div></div>
              <span className="shrink-0 rounded-full bg-petlive-sand-soft px-2.5 py-1 text-[10px] font-black text-petlive-ink">{stream.completed ? t('completed') : t('agentRunning')}</span>
            </header>

            <div className="mt-5 min-h-20 space-y-2" aria-live="polite">
              {stream.logs.slice(-3).reverse().map((log, index) => (
                <div className={`flex items-start gap-2 leading-5 ${index === 0 ? 'text-sm font-semibold text-petlive-ink' : 'truncate text-xs text-petlive-muted'}`} key={log.id} style={{ opacity: index === 0 ? 1 : 0.55 - index * 0.15 }}>
                  <span className={`mt-1.5 size-2 shrink-0 rounded-full ${index === 0 && !stream.completed ? 'animate-pulse bg-petlive-warning motion-reduce:animate-none' : 'bg-petlive-moss'}`} />
                  <span className="min-w-0">{log.message}</span>
                </div>
              ))}
            </div>

            {stream.stepIndex === 1 ? (
              <div className="mt-4 grid grid-cols-2 gap-2">
                {stream.weeks.map((week) => {
                  const active = week.status !== 'pending' && week.status !== 'completed';
                  return (
                    <div className={`rounded-petlive-surface border p-3 ${week.status === 'completed' ? 'border-petlive-moss/40 bg-petlive-moss-soft' : active ? 'border-petlive-sand bg-petlive-sand-soft' : 'border-petlive-rule bg-petlive-paper'}`} key={week.id}>
                      <div className="flex items-center justify-between gap-2"><span className="petlive-data text-xs font-black">{t('weekNumber', { count: week.id })}</span>{week.status === 'completed' ? <Check className="size-4 text-petlive-positive" /> : active ? <RotateCcw className="size-4 animate-spin text-petlive-warning motion-reduce:animate-none" /> : <Circle className="size-4 text-petlive-rule-2" />}</div>
                      <p className="mt-2 truncate text-[10px] text-petlive-muted">{week.label}</p>
                    </div>
                  );
                })}
              </div>
            ) : null}

            <div className="mt-5 h-2 overflow-hidden rounded-full bg-petlive-paper-3"><Motion.div animate={{ scaleX: Math.max(stream.progress, 2) / 100 }} className="h-full origin-left rounded-full bg-petlive-moss" transition={{ duration: reducedMotion ? 0 : 0.35 }} /></div>
            <div className="petlive-data mt-2 flex justify-between gap-3 text-xs font-bold"><span className="truncate text-petlive-muted">{currentStep?.description}</span><span>{stream.progress}%</span></div>
          </Motion.article>
        </AnimatePresence>
      </section>

      <section className="mt-12 rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-5 shadow-petlive-raised">
        <h2 className="text-base font-black">{t('currentTasks')}</h2>
        <ol className="mt-4 space-y-3">
          {stream.steps.map((step, index) => {
            const done = index < stream.stepIndex || stream.completed;
            const active = index === stream.stepIndex && !stream.completed;
            return <li className="flex items-center gap-3" key={step.title}>{done ? <Check className="size-4 text-petlive-positive" /> : active ? <RotateCcw className="size-4 animate-spin text-petlive-warning motion-reduce:animate-none" /> : <Circle className="size-4 text-petlive-rule-2" />}<span className={`text-sm ${active ? 'font-extrabold text-petlive-ink' : 'text-petlive-muted'}`}>{step.title}</span></li>;
          })}
        </ol>

        <div className="mt-5 border-t border-petlive-rule pt-4">
          {stream.status === 'cancelled' ? (
            <><p className="text-sm font-extrabold text-petlive-destructive">{t('runCancelled')}</p><div className="mt-3 grid grid-cols-2 gap-2"><Button className="petlive-control !h-11 rounded-petlive-control border-petlive-rule" onClick={() => navigate('/recipes')} type="button" variant="outline">{t('backToSetup')}</Button><Button className="petlive-control !h-11 rounded-petlive-control bg-petlive-ink text-petlive-paper-raised" onClick={stream.replay} type="button"><RotateCcw />{t('retryRun')}</Button></div></>
          ) : stream.completed ? (
            <p className="text-center text-sm font-extrabold text-petlive-positive">{t('previewCompleting')}</p>
          ) : (
            <Button className="petlive-control !h-11 w-full rounded-petlive-control border-petlive-rule" onClick={() => setCancelOpen(true)} type="button" variant="outline"><Square />{t('stop')}</Button>
          )}
        </div>
      </section>

      <p className="mt-5 flex items-start gap-3 text-xs leading-5 text-petlive-muted"><Lightbulb className="mt-0.5 size-5 shrink-0 text-petlive-moss" />{t('dietScienceTip')}</p>

      <ConfirmDialog cancelText={t('continueWaiting')} confirmText={t('leaveRun')} description={t('cancelRunBody')} destructive onConfirm={stream.cancel} onOpenChange={setCancelOpen} open={cancelOpen} title={t('cancelRunTitle')} />
    </PetLivePage>
  );
}
