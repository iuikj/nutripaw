import { useState } from 'react';
import { Activity, CalendarClock, Droplets, HeartPulse, ShieldCheck, Sparkles, Utensils, Weight } from 'lucide-react';
import { useParams } from 'react-router-dom';
import AnimatedNumber from '../../components/petlive/AnimatedNumber';
import PetLivePage from '../../components/petlive/PetLivePage';
import { Button } from '../../components/ui/button';
import { Field, FieldLabel } from '../../components/ui/field';
import { Input } from '../../components/ui/input';
import { formatPetLiveDate } from '../../features/petlive/copy';
import { usePetLive } from '../../hooks/usePetLive';
import { showToast } from '../../utils/toast';

// 指标图表色板：数据可视化专用扩展色，与 paper/ink 纸感体系同域（低饱和暖调）。
const definitions = {
  weight: { icon: Weight, color: '#a8795b' },
  water: { icon: Droplets, color: '#8797a8' },
  dietRecords: { icon: Utensils, color: '#c9a37f' },
  excretion: { icon: Sparkles, color: '#8f887d' },
  vaccination: { icon: HeartPulse, color: '#7f9588' },
  deworming: { icon: ShieldCheck, color: '#8a7e96' },
};

const detailRowKeys = {
  dietRecords: ['healthDietBreakfast', 'healthDietDinner', 'healthDietTopper'],
  excretion: ['healthExcretionToday', 'healthExcretionYesterday', 'healthExcretionEarlier'],
  vaccination: ['healthVaccinationCore', 'healthVaccinationRabies', 'healthVaccinationReminder'],
  deworming: ['healthDewormingInternal', 'healthDewormingExternal', 'healthDewormingReminder'],
};

function todayTotal(records) {
  const today = new Date().toISOString().slice(0, 10);
  return records.filter((record) => record.date === today).reduce((sum, record) => sum + record.amount, 0);
}

export default function HealthDetailPage() {
  const { metric = 'water' } = useParams();
  const { locale, selectedPet, selectedPetId, waterRecords, addWater, t } = usePetLive();
  const [amount, setAmount] = useState('120');
  const definition = definitions[metric] || definitions.water;
  const Icon = definition.icon;
  const records = waterRecords[selectedPetId] || [];
  const total = todayTotal(records);
  const trend = metric === 'water' ? records.slice(-7).map((record) => record.amount) : [selectedPet.weight || 0];
  const max = Math.max(...trend, 1);
  const localizedRows = (detailRowKeys[metric] || []).map((key) => t(key));

  const saveWater = (event) => {
    event.preventDefault();
    if (addWater(selectedPetId, amount, 'manual')) {
      setAmount('');
      showToast.success(t('recordSaved'));
    }
  };

  return (
    <PetLivePage back subtitle={t('healthDetailSubtitle')} title={t(metric)}>
      <section className="rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-5 shadow-petlive-raised">
        <div className="flex items-center gap-4">
          <span className="grid size-14 place-items-center rounded-petlive-surface text-petlive-paper-raised" style={{ background: definition.color }}><Icon className="size-6" /></span>
          <div><p className="text-xs font-semibold text-petlive-muted">{selectedPet.name} · {t('latest')}</p><p className="petlive-data mt-1 text-3xl font-black tracking-[-.05em]">{metric === 'water' ? <><AnimatedNumber locale={locale} value={total} /> <span className="text-base tracking-normal text-petlive-muted">ml</span></> : metric === 'weight' ? `${selectedPet.weight} kg` : t(metric === 'vaccination' || metric === 'deworming' ? 'dueSoon' : 'normal')}</p></div>
        </div>
        <div className="mt-6"><div className="mb-3 flex items-center justify-between"><h2 className="text-sm font-black">{t('sevenDayTrend')}</h2><Activity className="size-4 text-petlive-muted" /></div><div className="flex h-32 items-end gap-2 rounded-petlive-surface bg-petlive-paper-2 p-4">{trend.map((value, index) => <div className="flex flex-1 flex-col items-center justify-end gap-2" key={`${value}-${index}`}><span className="w-full rounded-full" style={{ background: definition.color, height: `${Math.max(12, (value / max) * 86)}px`, opacity: .55 + index * .06 }} /><span className="petlive-data text-[10px] text-petlive-muted">{index + 1}</span></div>)}</div></div>
      </section>

      {metric === 'water' ? (
        <form className="mt-4 rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-5 shadow-petlive-raised" onSubmit={saveWater}>
          <h2 className="text-lg font-black">{t('addRecord')}</h2>
          <Field className="mt-4 items-stretch"><FieldLabel>{t('amountMl')}</FieldLabel><Input className="mt-2 rounded-petlive-control" inputMode="numeric" nativeInput onChange={(event) => setAmount(event.target.value.replace(/[^0-9.]/g, ''))} placeholder="120" type="text" value={amount} /></Field>
          <Button className="petlive-control mt-4 h-13 w-full rounded-petlive-control bg-petlive-ink text-petlive-paper-raised" disabled={!Number(amount)} type="submit"><Droplets />{t('recordWater')}</Button>
        </form>
      ) : null}

      <section className="mt-4 rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised p-5 shadow-petlive-raised">
        <div className="flex items-center justify-between"><h2 className="text-lg font-black">{metric === 'water' ? t('latest') : t('healthDetailSubtitle')}</h2><CalendarClock className="size-5 text-petlive-muted" /></div>
        <div className="mt-4 space-y-2">
          {metric === 'water' ? records.slice().reverse().slice(0, 8).map((record) => <div className="flex min-h-16 items-center justify-between gap-3 rounded-petlive-surface bg-petlive-paper-2 px-4 py-3" key={record.id}><div><p className="petlive-data text-sm font-bold">{record.amount} ml</p><p className="mt-1 text-[10px] text-petlive-muted">{formatPetLiveDate(record.date, locale)}</p></div><span className="rounded-full bg-petlive-paper-raised px-3 py-1 text-[10px] font-bold">{record.source === 'agent' ? t('sourceAgent') : record.source === 'manual' ? t('sourceManual') : t('sourcePreview')}</span></div>) : localizedRows.map((row) => <div className="rounded-petlive-surface bg-petlive-paper-2 px-4 py-3 text-sm font-semibold leading-5" key={row}>{row}</div>)}
        </div>
      </section>
    </PetLivePage>
  );
}
