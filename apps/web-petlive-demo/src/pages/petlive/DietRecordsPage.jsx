import { useState } from 'react';
import { CheckCircle2, Circle, Utensils } from 'lucide-react';
import MealCard from '../../components/MealCard';
import PetLivePage from '../../components/petlive/PetLivePage';
import PetSelector from '../../components/petlive/PetSelector';
import { usePetLive } from '../../hooks/usePetLive';
import { showToast } from '../../utils/toast';

function localized(value, locale) {
  if (typeof value === 'string') return value;
  return value?.[locale] || value?.en || '';
}

function presentMeal(record, locale) {
  return {
    ...record,
    name: localized(record.name, locale),
    description: localized(record.description, locale),
    details: {
      ...record.details,
      aiTip: localized(record.details?.aiTip, locale),
      nutrition: Object.fromEntries(Object.entries(record.details?.nutrition || {}).map(([key, value]) => [key, localized(value, locale)])),
      ingredients: (record.details?.ingredients || []).map((ingredient) => ({
        ...ingredient,
        name: localized(ingredient.name, locale),
      })),
    },
  };
}

export default function DietRecordsPage() {
  const { dietRecords, locale, selectedPet, selectedPetId, t, toggleDietRecord } = usePetLive();
  const [expandedKey, setExpandedKey] = useState(null);
  const records = dietRecords[selectedPetId] || [];
  const completed = records.filter((record) => record.isCompleted).length;

  const toggleComplete = (recordId) => {
    toggleDietRecord(selectedPetId, recordId);
    showToast.success(t('mealRecordUpdated'));
  };

  return (
    <PetLivePage back subtitle={t('dietRecordsSubtitle')} title={t('dietRecords')}>
      <PetSelector />

      <section className="mt-5 overflow-hidden rounded-petlive-hero border border-petlive-rule bg-petlive-sand-soft p-6 shadow-petlive-raised">
        <div className="flex items-start justify-between gap-4">
          <div><p className="text-xs font-bold uppercase tracking-[.14em] text-petlive-ink-2">{selectedPet.name} · {t('today')}</p><p className="petlive-data mt-3 text-4xl font-black tracking-[-.05em]">{completed}/{records.length}</p><p className="mt-2 text-sm font-semibold text-petlive-ink-2">{t('mealsCompletedToday')}</p></div>
          <span className="grid size-14 place-items-center rounded-petlive-surface bg-petlive-paper-raised/70"><Utensils className="size-6" /></span>
        </div>
        <div className="mt-5 flex gap-2">
          {records.map((record) => record.isCompleted
            ? <CheckCircle2 className="size-6 text-petlive-moss" key={record.id} />
            : <Circle className="size-6 text-petlive-rule-2" key={record.id} />)}
        </div>
      </section>

      <section className="mt-4">
        <div className="mb-3 flex items-center justify-between"><h2 className="text-lg font-black">{t('todayMeals')}</h2><span className="text-xs text-petlive-muted">{t('tapMealForDetails')}</span></div>
        {records.length ? (
          <div className="space-y-3">
            {records.map((record) => {
              const key = `${selectedPetId}:${record.id}`;
              return (
                <MealCard
                  isExpanded={expandedKey === key}
                  key={key}
                  labels={{
                    calorieUnit: t('calorieUnit'),
                    complete: t('markMealComplete'),
                    incomplete: t('markMealIncomplete'),
                    readOnly: t('readOnly'),
                    viewDetails: null,
                  }}
                  meal={presentMeal(record, locale)}
                  onToggleComplete={toggleComplete}
                  onToggleExpand={() => setExpandedKey((current) => current === key ? null : key)}
                />
              );
            })}
          </div>
        ) : <div className="rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-8 text-center text-sm font-bold text-petlive-muted">{t('noDietRecords')}</div>}
      </section>
    </PetLivePage>
  );
}

