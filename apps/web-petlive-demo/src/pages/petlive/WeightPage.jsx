import { useMemo, useState } from 'react';
import { Plus, Trash2, TrendingDown, TrendingUp, Weight } from 'lucide-react';
import {
  CartesianGrid,
  Line,
  LineChart,
  ReferenceLine,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import ConfirmDialog from '../../components/ui/ConfirmDialog';
import WeightRecordSheet from '../../components/WeightRecordSheet';
import PetLivePage from '../../components/petlive/PetLivePage';
import PetSelector from '../../components/petlive/PetSelector';
import { formatPetLiveDate } from '../../features/petlive/copy';
import { latestWeightRecord } from '../../features/petlive/healthState';
import { usePetLive } from '../../hooks/usePetLive';
import { showToast } from '../../utils/toast';

const RANGE_OPTIONS = [30, 90, 180, 365];

function dateValue(value) {
  return Date.parse(`${value || ''}T00:00:00`);
}

function ChartTooltip({ active, payload, locale }) {
  if (!active || !payload?.length) return null;
  const record = payload[0].payload;
  return (
    <div className="rounded-petlive-control border border-petlive-rule bg-petlive-paper-raised px-3 py-2 text-xs shadow-petlive-raised">
      <p className="font-bold">{formatPetLiveDate(record.recorded_date, locale, { dateStyle: 'medium' })}</p>
      <p className="petlive-data mt-1 text-base font-black text-petlive-moss">{record.weight.toFixed(1)} kg</p>
      {record.notes ? <p className="mt-1 max-w-44 text-petlive-muted">{record.notes}</p> : null}
    </div>
  );
}

export default function WeightPage() {
  const {
    addWeight,
    deleteWeight,
    locale,
    selectedPet,
    selectedPetId,
    t,
    weightRecords,
  } = usePetLive();
  const [days, setDays] = useState(90);
  const [sheetOpen, setSheetOpen] = useState(false);
  const [pendingDelete, setPendingDelete] = useState(null);
  const records = useMemo(() => weightRecords[selectedPetId] || [], [selectedPetId, weightRecords]);
  const latest = latestWeightRecord(records);

  const chartData = useMemo(() => {
    const newest = records.reduce((maximum, record) => Math.max(maximum, dateValue(record.recorded_date)), 0);
    const cutoff = newest - (days - 1) * 86400000;
    return records
      .filter((record) => dateValue(record.recorded_date) >= cutoff)
      .map((record) => ({ ...record, label: formatPetLiveDate(record.recorded_date, locale) }));
  }, [days, locale, records]);

  const trend = useMemo(() => {
    if (chartData.length < 2) return null;
    return chartData.at(-1).weight - chartData[0].weight;
  }, [chartData]);

  const yDomain = useMemo(() => {
    if (!chartData.length) return ['auto', 'auto'];
    const values = chartData.map((record) => record.weight);
    const minimum = Math.min(...values);
    const maximum = Math.max(...values);
    const padding = Math.max(0.2, (maximum - minimum) * 0.2);
    return [Math.max(0, Number((minimum - padding).toFixed(1))), Number((maximum + padding).toFixed(1))];
  }, [chartData]);

  const submitWeight = async (payload) => {
    const result = await addWeight(selectedPetId, payload);
    if (result.success) {
      showToast.success(t('recordSaved'));
      return result;
    }
    return { ...result, message: t(result.messageKey || 'weightSaveFailed') };
  };

  const confirmDelete = async () => {
    if (!pendingDelete) return;
    const result = await deleteWeight(selectedPetId, pendingDelete.id);
    if (result.success) showToast.success(t('weightDeleted'));
    setPendingDelete(null);
  };

  const trendLabel = trend === null
    ? t('needMoreWeightRecords')
    : t('weightChange', { value: `${trend > 0 ? '+' : ''}${trend.toFixed(1)}` });

  return (
    <PetLivePage back subtitle={t('weightSubtitle')} title={t('weight')}>
      <PetSelector />

      <section className="relative mt-5 overflow-hidden rounded-petlive-hero border border-petlive-rule bg-petlive-sand-soft p-6 shadow-petlive-raised">
        <div className="relative flex items-start justify-between gap-4">
          <div>
            <p className="text-xs font-bold uppercase tracking-[.14em] text-petlive-ink-2">{selectedPet.name} · {t('currentWeight')}</p>
            <p className="petlive-data mt-3 text-5xl font-black tracking-[-.06em]">{Number(latest?.weight ?? selectedPet.weight).toFixed(1)}<span className="ml-1 text-base tracking-normal text-petlive-ink-2">kg</span></p>
            <p className="mt-3 text-xs font-semibold text-petlive-ink-2">{trendLabel}</p>
          </div>
          <span className="grid size-13 place-items-center rounded-petlive-surface bg-petlive-paper-raised/70"><Weight className="size-6" /></span>
        </div>
      </section>

      <section className="mt-4 rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-4 shadow-petlive-raised">
        <div className="grid grid-cols-4 gap-1 rounded-full bg-petlive-paper-2 p-1">
          {RANGE_OPTIONS.map((value) => (
            <button
              className={`petlive-control min-h-11 cursor-pointer rounded-full text-[11px] font-black ${days === value ? 'bg-petlive-ink text-petlive-paper-raised shadow-petlive-raised' : 'text-petlive-muted'}`}
              key={value}
              onClick={() => setDays(value)}
              type="button"
            >
              {value === 180 ? t('halfYear') : value === 365 ? t('oneYear') : t('daysCount', { count: value })}
            </button>
          ))}
        </div>

        <div className="mt-5 flex items-center justify-between">
          <h2 className="text-sm font-black">{t('weightTrend')}</h2>
          <span className="petlive-data text-xs text-petlive-muted">{t('recordsCount', { count: chartData.length })}</span>
        </div>
        {chartData.length < 2 ? (
          <div className="mt-4 grid h-52 place-items-center rounded-petlive-surface bg-petlive-paper-2 px-8 text-center">
            <div><Weight className="mx-auto size-8 text-petlive-rule-2" /><p className="mt-3 text-sm font-bold">{chartData.length ? t('needMoreWeightRecords') : t('noWeightRecords')}</p></div>
          </div>
        ) : (
          <div className="mt-3 h-56 min-w-0 w-full">
              {/* 图表描边色为数据可视化专用值，与 moss/rule token 同源（recharts SVG 属性不解析 CSS 变量）。 */}
              <LineChart data={chartData} margin={{ bottom: 4, left: -20, right: 8, top: 8 }} responsive style={{ height: '100%', width: '100%' }}>
                <CartesianGrid stroke="#ded9d1" strokeDasharray="3 5" vertical={false} />
                <XAxis axisLine={false} dataKey="label" fontSize={10} tickLine={false} />
                <YAxis axisLine={false} domain={yDomain} fontSize={10} tickLine={false} width={48} />
                <Tooltip content={<ChartTooltip locale={locale} />} cursor={{ stroke: '#7f9588', strokeDasharray: '3 3' }} />
                {latest ? <ReferenceLine stroke="#7f9588" strokeDasharray="4 4" y={latest.weight} /> : null}
                <Line activeDot={{ r: 5 }} dataKey="weight" dot={{ fill: '#7f9588', r: 3 }} isAnimationActive type="monotone" stroke="#61766a" strokeWidth={3} />
              </LineChart>
          </div>
        )}
      </section>

      <section className="mt-4">
        <div className="flex items-center justify-between"><h2 className="text-lg font-black">{t('recordHistory')}</h2><span className="petlive-data text-xs text-petlive-muted">{records.length}</span></div>
        {records.length ? (
          <div className="mt-3 space-y-2">
            {[...records].reverse().map((record, index, reversed) => {
              const previous = reversed[index + 1];
              const difference = previous ? record.weight - previous.weight : null;
              return (
                <div className="flex items-center gap-3 rounded-petlive-surface border border-petlive-rule bg-petlive-paper-raised p-4" key={record.id}>
                  <span className="grid size-10 place-items-center rounded-full bg-petlive-moss-soft">{difference > 0.04 ? <TrendingUp className="size-4" /> : difference < -0.04 ? <TrendingDown className="size-4" /> : <Weight className="size-4" />}</span>
                  <div className="min-w-0 flex-1"><p className="text-sm font-black">{formatPetLiveDate(record.recorded_date, locale, { dateStyle: 'medium' })}</p>{record.notes ? <p className="mt-1 line-clamp-2 [overflow-wrap:anywhere] text-xs leading-4 text-petlive-muted">{record.notes}</p> : null}</div>
                  <p className="petlive-data text-base font-black">{record.weight.toFixed(1)} <span className="text-[10px] text-petlive-muted">kg</span></p>
                  <button aria-label={t('deleteWeightRecord')} className="petlive-control grid size-11 shrink-0 cursor-pointer place-items-center rounded-full text-petlive-destructive hover:bg-petlive-destructive-soft" onClick={() => setPendingDelete(record)} type="button"><Trash2 className="size-4" /></button>
                </div>
              );
            })}
          </div>
        ) : <div className="mt-3 rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-8 text-center text-sm font-bold text-petlive-muted">{t('noWeightRecords')}</div>}
      </section>

      <button
        aria-label={t('addWeightRecord')}
        className="petlive-control fixed right-5 z-40 grid size-14 cursor-pointer place-items-center rounded-full bg-petlive-ink text-petlive-paper-raised shadow-petlive-sticky"
        onClick={() => setSheetOpen(true)}
        style={{ bottom: 'max(20px, calc(env(safe-area-inset-bottom) + 16px))' }}
        type="button"
      >
        <Plus className="size-6" />
      </button>

      <WeightRecordSheet
        defaultWeight={latest?.weight ?? selectedPet.weight}
        isOpen={sheetOpen}
        labels={{
          cancel: t('cancel'),
          currentWeight: t('currentWeight'),
          dateAriaLabel: t('recordDate'),
          description: t('weightSheetDescription', { name: selectedPet.name }),
          invalidWeight: t('invalidWeight'),
          notesOptional: t('notesOptional'),
          notesPlaceholder: t('weightNotesPlaceholder'),
          recordDate: t('recordDate'),
          save: t('save'),
          saveFailed: t('weightSaveFailed'),
          title: t('addWeightRecord'),
          weightInputAriaLabel: t('weightInputAriaLabel'),
        }}
        onClose={() => setSheetOpen(false)}
        onSubmit={submitWeight}
        petName={selectedPet.name}
      />

      <ConfirmDialog
        cancelText={t('cancel')}
        confirmText={t('delete')}
        description={pendingDelete ? t('deleteWeightDescription', { date: formatPetLiveDate(pendingDelete.recorded_date, locale, { dateStyle: 'medium' }), weight: pendingDelete.weight.toFixed(1) }) : ''}
        destructive
        onConfirm={confirmDelete}
        onOpenChange={(open) => { if (!open) setPendingDelete(null); }}
        open={Boolean(pendingDelete)}
        title={t('deleteWeightTitle')}
      />
    </PetLivePage>
  );
}
