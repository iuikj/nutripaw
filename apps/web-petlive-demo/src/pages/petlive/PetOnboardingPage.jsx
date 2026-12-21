import { useCallback, useEffect, useRef, useState } from 'react';
import { useReducedMotion } from 'framer-motion';
import { Camera, Cat, Check, Dog, Download, Sparkles } from 'lucide-react';
import { useNavigate, useParams } from 'react-router-dom';
import PetLivePage from '../../components/petlive/PetLivePage';
import PreparedPhotoPicker from '../../components/petlive/PreparedPhotoPicker';
import { Button } from '../../components/ui/button';
import { Field, FieldLabel } from '../../components/ui/field';
import { Input } from '../../components/ui/input';
import { Textarea } from '../../components/ui/textarea';
import WeightScale from '../../components/ui/WeightScale';
import WheelPicker from '../../components/ui/WheelPicker';
import { generatePoseSetBatch } from '../../features/petlive/avatarGeneration';
import {
  createAgeDraft,
  getCandidateRevealDelays,
  getOnboardingAge,
  totalAgeMonths,
} from '../../features/petlive/onboardingState';
import { findPreparedPhoto, getPreparedPhotos } from '../../features/petlive/preparedPhotos';
import { usePetLive } from '../../hooks/usePetLive';

const personalityOptions = ['gentle', 'curious', 'playful', 'calm', 'sunny', 'loyal'];
const yearOptions = Array.from({ length: 31 }, (_, value) => ({ value, label: String(value) }));
const monthOptions = Array.from({ length: 12 }, (_, value) => ({ value, label: String(value) }));

function OnboardingProgress({ step, t }) {
  return (
    <div
      aria-label={t('onboardingSubtitle', { step })}
      aria-valuemax={3}
      aria-valuemin={1}
      aria-valuenow={step}
      className="flex items-center justify-center gap-2"
      role="progressbar"
    >
      {[1, 2, 3].map((value) => (
        <span
          aria-hidden
          className={`h-2 rounded-full transition-[width,background-color] duration-200 motion-reduce:transition-none ${value === step ? 'w-7 bg-petlive-moss' : 'w-2 bg-petlive-rule'}`}
          key={value}
        />
      ))}
    </div>
  );
}

export default function PetOnboardingPage() {
  const navigate = useNavigate();
  const { step: stepParam = '1' } = useParams();
  const step = Math.min(3, Math.max(1, Number(stepParam) || 1));
  const { onboardingDraft: draft, updateOnboardingDraft, addPet, t } = usePetLive();
  const reducedMotion = useReducedMotion();
  const [error, setError] = useState('');
  const [pickerOpen, setPickerOpen] = useState(false);
  const [generation, setGeneration] = useState(() => ({
    candidates: draft.candidates || [],
    revealedCount: draft.candidates?.length || 0,
    status: draft.candidates?.length ? 'ready' : 'idle',
  }));
  const generationTokenRef = useRef(0);
  const generationTimersRef = useRef(new Set());
  const identity = draft.identity || {};
  const health = draft.health || { personality: [] };
  const age = getOnboardingAge(identity);
  const selectedCandidate = draft.candidates?.find((candidate) => candidate.id === draft.selectedCandidateId);
  const preparedPhotos = getPreparedPhotos(identity.species);

  const setIdentity = (updates) => {
    const speciesChanged = updates.species && updates.species !== identity.species;
    updateOnboardingDraft({
      identity: { ...identity, ...updates },
      ...(speciesChanged ? {
        photo: null,
        photoSourceId: null,
        candidates: [],
        selectedCandidateId: null,
      } : {}),
    });
    if (speciesChanged) {
      generationTokenRef.current += 1;
      clearGenerationTimers();
      setGeneration({ candidates: [], revealedCount: 0, status: 'idle' });
    }
  };
  const setHealth = (updates) => updateOnboardingDraft({ health: { ...health, ...updates } });

  const clearGenerationTimers = useCallback(() => {
    for (const timer of generationTimersRef.current) window.clearTimeout(timer);
    generationTimersRef.current.clear();
  }, []);

  useEffect(() => () => {
    generationTokenRef.current += 1;
    clearGenerationTimers();
  }, [clearGenerationTimers]);

  const next = () => {
    setError('');
    const identityComplete = identity.name?.trim()
      && identity.species
      && identity.breed?.trim()
      && identity.sex
      && totalAgeMonths(age.ageYears, age.ageRemainderMonths) > 0;
    if (step === 1 && !identityComplete) {
      setError(t('requiredFields'));
      return;
    }
    if (step === 2 && !health.personality?.length) {
      setError(t('requiredFields'));
      return;
    }
    navigate(`/petlive/onboarding/${step + 1}`);
  };

  const runGeneration = async (photo) => {
    if (!photo?.src) {
      setError(t('requiredFields'));
      return;
    }
    setError('');
    setPickerOpen(false);
    clearGenerationTimers();
    const token = generationTokenRef.current + 1;
    generationTokenRef.current = token;
    updateOnboardingDraft({
      photo: photo.src,
      photoSourceId: photo.id || null,
      candidates: [],
      selectedCandidateId: null,
    });
    setGeneration({ candidates: [], revealedCount: 0, status: 'generating' });

    const candidates = await generatePoseSetBatch({
      photo: photo.src,
      pet: { ...identity, personality: health.personality },
      characterKey: photo.characterKey,
      batchId: token,
    });
    if (generationTokenRef.current !== token) return;
    updateOnboardingDraft({ candidates, selectedCandidateId: null });
    setGeneration({ candidates, revealedCount: 0, status: 'revealing' });

    if (reducedMotion) {
      updateOnboardingDraft({ candidates, selectedCandidateId: candidates[0].id });
      setGeneration({ candidates, revealedCount: candidates.length, status: 'ready' });
      return;
    }

    getCandidateRevealDelays(false).forEach((delay, index) => {
      const timer = window.setTimeout(() => {
        generationTimersRef.current.delete(timer);
        if (generationTokenRef.current !== token) return;
        const complete = index === candidates.length - 1;
        setGeneration({ candidates, revealedCount: index + 1, status: complete ? 'ready' : 'revealing' });
        if (complete) updateOnboardingDraft({ candidates, selectedCandidateId: candidates[0].id });
      }, delay);
      generationTimersRef.current.add(timer);
    });
  };

  const regenerate = () => runGeneration(findPreparedPhoto(draft.photoSourceId) || {
    id: draft.photoSourceId,
    src: draft.photo,
  });

  const download = () => {
    if (!selectedCandidate) return;
    const link = document.createElement('a');
    link.href = selectedCandidate.hero;
    link.download = `${identity.name || 'petlive'}-character.png`;
    link.click();
  };

  const confirm = () => {
    if (!selectedCandidate) {
      setError(t('requiredFields'));
      return;
    }
    const petId = `pet-${Date.now()}`;
    const weight = Number(health.weight) || 0;
    addPet({
      id: petId,
      name: identity.name.trim(),
      species: identity.species,
      breed: identity.breed.trim(),
      sex: identity.sex,
      ageMonths: Math.max(1, totalAgeMonths(age.ageYears, age.ageRemainderMonths)),
      weight,
      profileWeight: weight,
      personality: health.personality,
      medicalHistory: health.medicalHistory || '',
      photo: draft.photo,
      poseSets: draft.candidates,
      selectedPoseSetId: selectedCandidate.id,
      mealProgress: 0,
      mealGoal: 2,
      healthSummary: 'new-pet',
    });
    navigate('/', { replace: true });
  };

  const title = [t('identity'), t('personalityHealth'), t('photoCharacter')][step - 1];
  return (
    <PetLivePage back headerDetail={<OnboardingProgress step={step} t={t} />} title={title}>
      {error ? <div className="mb-5 rounded-petlive-control bg-petlive-destructive-soft p-4 text-sm font-bold text-petlive-destructive" role="alert">{error}</div> : null}

      {step === 1 ? <IdentityStep identity={identity} setIdentity={setIdentity} t={t} /> : null}
      {step === 2 ? <HealthStep health={health} setHealth={setHealth} species={identity.species} t={t} /> : null}
      {step === 3 ? (
        <PhotoStep
          candidates={draft.candidates || []}
          confirm={confirm}
          download={download}
          generation={generation}
          photo={draft.photo}
          photoSourceId={draft.photoSourceId}
          pickerOpen={pickerOpen}
          preparedPhotos={preparedPhotos}
          regenerate={regenerate}
          selectPhoto={runGeneration}
          setPickerOpen={setPickerOpen}
          selectedCandidate={selectedCandidate}
          selectedCandidateId={draft.selectedCandidateId}
          selectCandidate={(id) => updateOnboardingDraft({ selectedCandidateId: id })}
          t={t}
        />
      ) : null}

      {step < 3 ? (
        <div
          className="-mx-5 mt-6 border-t border-petlive-rule bg-petlive-paper/95 px-5 pt-4 backdrop-blur-lg"
          style={{ paddingBottom: 'calc(env(safe-area-inset-bottom, 0px) + 16px)' }}
        >
          <Button className="!h-14 w-full rounded-petlive-control bg-petlive-ink text-petlive-paper-raised" onClick={next} type="button">
            {t('continue')}
          </Button>
        </div>
      ) : null}
    </PetLivePage>
  );
}

function IdentityStep({ identity, setIdentity, t }) {
  const age = getOnboardingAge(identity);
  const updateAge = (updates) => {
    const nextAge = { ...age, ...updates };
    setIdentity(createAgeDraft(nextAge.ageYears, nextAge.ageRemainderMonths));
  };

  return (
    <div className="space-y-6">
      <section className="space-y-5 rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-5 shadow-petlive-raised sm:p-6">
        <TextField label={t('petName')} onChange={(value) => setIdentity({ name: value })} value={identity.name || ''} />
        <Field className="items-stretch">
          <FieldLabel>{t('species')}</FieldLabel>
          <div className="mt-2 grid grid-cols-2 gap-3">
            <Choice icon={Cat} label={t('cat')} onClick={() => setIdentity({ species: 'cat' })} selected={identity.species === 'cat'} />
            <Choice icon={Dog} label={t('dog')} onClick={() => setIdentity({ species: 'dog' })} selected={identity.species === 'dog'} />
          </div>
        </Field>
        <TextField label={t('breed')} onChange={(value) => setIdentity({ breed: value })} value={identity.breed || ''} />
        <Field className="items-stretch">
          <FieldLabel>{t('sex')}</FieldLabel>
          <div className="mt-2 grid grid-cols-2 gap-3">
            <Choice label={t('male')} onClick={() => setIdentity({ sex: 'male' })} selected={identity.sex === 'male'} />
            <Choice label={t('female')} onClick={() => setIdentity({ sex: 'female' })} selected={identity.sex === 'female'} />
          </div>
        </Field>
      </section>

      <section className="rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-5 shadow-petlive-raised sm:p-6">
        <div>
          <h2 className="text-base font-black">{t('age')}</h2>
          <p className="mt-1 text-xs leading-5 text-petlive-muted">{t('ageHint')}</p>
        </div>
        <div className="mt-4 grid grid-cols-2 gap-3">
          <WheelPicker
            ariaLabel={t('ageYears')}
            items={yearOptions}
            onChange={(value) => updateAge({ ageYears: value })}
            unit={t('years')}
            value={age.ageYears}
          />
          <WheelPicker
            ariaLabel={t('ageMonths')}
            items={monthOptions}
            onChange={(value) => updateAge({ ageRemainderMonths: value })}
            unit={t('months')}
            value={age.ageRemainderMonths}
          />
        </div>
      </section>
    </div>
  );
}

function HealthStep({ health, setHealth, species, t }) {
  const hasWeight = Number(health.weight) > 0;
  const togglePersonality = (option) => {
    const selected = health.personality?.includes(option);
    setHealth({
      personality: selected
        ? health.personality.filter((item) => item !== option)
        : [...(health.personality || []), option],
    });
  };

  return (
    <div className="space-y-6">
      <section className="rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-5 shadow-petlive-raised sm:p-6">
        <Field className="items-stretch">
          <FieldLabel>{t('personality')}</FieldLabel>
          <p className="mt-1 text-xs leading-5 text-petlive-muted">{t('personalityHint')}</p>
          <div className="mt-3 flex flex-wrap gap-2">
            {personalityOptions.map((option) => {
              const selected = health.personality?.includes(option);
              return (
                <button
                  aria-pressed={selected}
                  className={`min-h-11 rounded-full px-4 text-xs font-bold transition active:scale-[.97] ${selected ? 'bg-petlive-moss text-petlive-paper-raised' : 'bg-petlive-paper-2 text-petlive-ink-2'}`}
                  key={option}
                  onClick={() => togglePersonality(option)}
                  type="button"
                >
                  {t(option)}
                </button>
              );
            })}
          </div>
        </Field>
      </section>

      <section className="rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-5 shadow-petlive-raised sm:p-6">
        <div className="flex items-start justify-between gap-4">
          <div>
            <h2 className="text-base font-black">{t('weightOptional')}</h2>
            <p className="mt-1 text-xs leading-5 text-petlive-muted">{t('weightOnboardingHint')}</p>
          </div>
          {hasWeight ? (
            <button className="min-h-11 shrink-0 rounded-full bg-petlive-paper-2 px-4 text-xs font-bold" onClick={() => setHealth({ weight: '' })} type="button">
              {t('skipForNow')}
            </button>
          ) : null}
        </div>
        {hasWeight ? (
          <div className="mt-5 rounded-petlive-surface bg-petlive-paper-2 px-3 py-5">
            <WeightScale
              decreaseAriaLabel={t('decreaseWeight')}
              increaseAriaLabel={t('increaseWeight')}
              inputAriaLabel={t('weightInputAriaLabel')}
              max={100}
              min={0.5}
              onChange={(value) => setHealth({ weight: value })}
              value={Number(health.weight)}
            />
          </div>
        ) : (
          <button
            className="mt-4 flex min-h-14 w-full items-center justify-center rounded-petlive-control border border-petlive-moss/40 bg-petlive-moss-soft px-5 text-sm font-black text-petlive-moss transition active:scale-[.99]"
            onClick={() => setHealth({ weight: species === 'dog' ? 10 : 4 })}
            type="button"
          >
            {t('recordWeight')}
          </button>
        )}
      </section>

      <section className="rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-5 shadow-petlive-raised sm:p-6">
        <Field className="items-stretch">
          <FieldLabel>{t('medicalHistory')}</FieldLabel>
          <Textarea className="mt-2 min-h-28 rounded-petlive-control" onChange={(event) => setHealth({ medicalHistory: event.target.value })} value={health.medicalHistory || ''} />
        </Field>
      </section>
    </div>
  );
}

function PhotoStep({
  candidates,
  confirm,
  download,
  generation,
  photo,
  photoSourceId,
  pickerOpen,
  preparedPhotos,
  regenerate,
  selectPhoto,
  setPickerOpen,
  selectedCandidate,
  selectedCandidateId,
  selectCandidate,
  t,
}) {
  return (
    <div className="space-y-6">
      <section className="py-2">
        {photo ? (
          <button className="petlive-photo-print relative mx-auto block w-[88%] max-w-sm bg-petlive-paper-raised p-3 pb-9 text-center" onClick={() => setPickerOpen(true)} type="button">
            <img alt={t('frontPhoto')} className="aspect-[4/3] w-full rounded-[3px] object-cover" src={photo} />
            <span className="absolute inset-x-3 bottom-2.5 text-xs font-bold text-petlive-muted">{t('frontPhoto')}</span>
          </button>
        ) : (
          <button className="grid min-h-52 w-full place-items-center overflow-hidden rounded-petlive-surface border-2 border-dashed border-petlive-rule-2 bg-petlive-paper-2" onClick={() => setPickerOpen(true)} type="button">
            <span className="flex flex-col items-center gap-3 text-sm font-bold text-petlive-muted"><Camera className="size-8" />{t('frontPhoto')}</span>
          </button>
        )}
      </section>

      {photo ? (
        <Button className="!h-14 w-full rounded-petlive-control bg-petlive-ink text-petlive-paper-raised" disabled={generation.status === 'generating' || generation.status === 'revealing'} onClick={regenerate} type="button">
          <Sparkles />{generation.status === 'generating' || generation.status === 'revealing' ? t('generatingCharacter') : t('regenerateBatch')}
        </Button>
      ) : null}

      {generation.status !== 'idle' || candidates.length ? (
        <CandidateGrid
          candidates={generation.candidates.length ? generation.candidates : candidates}
          revealedCount={generation.revealedCount}
          select={selectCandidate}
          selectedId={selectedCandidateId}
          t={t}
        />
      ) : null}
      {selectedCandidate ? (
        <div
          className="grid grid-cols-2 gap-3 border-t border-petlive-rule bg-petlive-paper/95 pt-4 backdrop-blur-lg"
          style={{ paddingBottom: 'calc(env(safe-area-inset-bottom, 0px) + 16px)' }}
        >
          <Button className="!h-14 rounded-petlive-control" onClick={download} variant="outline" type="button"><Download />{t('save')}</Button>
          <Button className="!h-14 rounded-petlive-control bg-petlive-moss text-petlive-paper-raised" onClick={confirm} type="button"><Check />{t('confirmCharacter')}</Button>
        </div>
      ) : null}
      <PreparedPhotoPicker
        onOpenChange={setPickerOpen}
        onSelect={selectPhoto}
        open={pickerOpen}
        photos={preparedPhotos}
        selectedId={photoSourceId}
        t={t}
      />
    </div>
  );
}

function TextField({ label, value, onChange, inputMode }) {
  return (
    <Field className="items-stretch">
      <FieldLabel>{label}</FieldLabel>
      <Input aria-label={label} className="mt-2 min-h-11 rounded-petlive-control [&_[data-slot=input]]:!h-11 [&_[data-slot=input]]:!leading-11" inputMode={inputMode} nativeInput onChange={(event) => onChange(event.target.value)} type="text" value={value} />
    </Field>
  );
}

function Choice({ icon: Icon, label, selected, onClick }) {
  return (
    <button
      aria-pressed={selected}
      className={`flex min-h-14 items-center justify-center gap-2 rounded-petlive-control border px-3 text-sm font-black transition active:scale-[.98] ${selected ? 'border-petlive-moss bg-petlive-moss-soft text-petlive-moss' : 'border-petlive-rule bg-petlive-paper-2'}`}
      onClick={onClick}
      type="button"
    >
      {Icon ? <Icon className="size-5" /> : null}{label}
    </button>
  );
}

function CandidateGrid({ candidates, revealedCount, selectedId, select, t }) {
  const slots = [0, 1, 2];
  return (
    <section aria-label={t('chooseCharacter')}>
      <h2 className="mb-3 px-1 text-sm font-black">{t('chooseCharacter')}</h2>
      <div className="no-scrollbar -mx-5 flex snap-x snap-mandatory gap-3 overflow-x-auto px-5 pb-3 pt-2 [scroll-padding-inline:1.25rem]">
        {slots.map((index) => {
          const candidate = candidates[index];
          const revealed = Boolean(candidate) && index < revealedCount;
          if (!revealed) {
            return (
              <div aria-label={t('candidateGenerating', { count: index + 1 })} className="min-w-[236px] max-w-[252px] basis-[68%] shrink-0 snap-start" key={`candidate-skeleton-${index}`} role="status">
                <div className="petlive-character-ratio relative overflow-hidden rounded-petlive-surface bg-petlive-paper-3">
                  <span aria-hidden className="absolute inset-y-0 -left-full w-full animate-shimmer bg-linear-to-r from-transparent via-white/55 to-transparent motion-reduce:left-0 motion-reduce:animate-none motion-reduce:bg-white/20" />
                </div>
                <span aria-hidden className="mx-auto mt-3 block h-3 w-16 rounded-full bg-petlive-paper-3" />
              </div>
            );
          }
          return (
            <button
              aria-pressed={selectedId === candidate.id}
              className="petlive-control min-w-[236px] max-w-[252px] basis-[68%] shrink-0 snap-start text-center opacity-100 transition-opacity duration-200 motion-reduce:transition-none"
              key={candidate.id}
              onClick={() => select(candidate.id)}
              type="button"
            >
              <span className={`block overflow-hidden rounded-petlive-surface bg-petlive-sand-soft transition-shadow ${selectedId === candidate.id ? 'ring-2 ring-petlive-moss ring-offset-2 ring-offset-petlive-paper' : 'ring-1 ring-transparent'}`}>
                <img alt={t(candidate.direction)} className="petlive-character-ratio w-full object-contain" src={candidate.hero} />
              </span>
              <span className={`mt-3 block text-xs font-black ${selectedId === candidate.id ? 'text-petlive-moss' : 'text-petlive-ink-2'}`}>{t(candidate.direction)}</span>
            </button>
          );
        })}
      </div>
    </section>
  );
}
