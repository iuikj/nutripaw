import { useMemo, useState } from 'react';
import { CalendarDays } from 'lucide-react';
import { enUS, zhCN } from 'react-day-picker/locale';
import { Button } from '../ui/button';
import { Calendar } from '../ui/calendar';
import { Popover, PopoverPopup, PopoverTrigger } from '../ui/popover';

const pickerCopy = {
  en: { choose: 'Choose birthday', label: 'Birthday' },
  'zh-CN': { choose: '选择生日', label: '生日' },
};

function parseLocalDate(value) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(value || '')) return undefined;
  const [year, month, day] = value.split('-').map(Number);
  const date = new Date(year, month - 1, day);
  return date.getFullYear() === year && date.getMonth() === month - 1 && date.getDate() === day
    ? date
    : undefined;
}

function toLocalDateString(date) {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
}

export default function PetBirthDatePicker({ locale, value, onChange }) {
  const [open, setOpen] = useState(false);
  const selected = useMemo(() => parseLocalDate(value), [value]);
  const copy = pickerCopy[locale] || pickerCopy.en;
  const calendarLocale = locale === 'zh-CN' ? zhCN : enUS;
  const today = new Date();
  const startMonth = new Date(today.getFullYear() - 30, today.getMonth(), 1);
  const label = selected
    ? new Intl.DateTimeFormat(locale, { year: 'numeric', month: 'short', day: 'numeric' }).format(selected)
    : copy.choose;

  return (
    <Popover onOpenChange={setOpen} open={open}>
      <PopoverTrigger
        aria-label={`${copy.label}: ${label}`}
        render={<Button className="petlive-control h-10 justify-start rounded-petlive-control border-petlive-rule bg-petlive-paper-raised px-3 text-sm shadow-none" variant="outline" />}
      >
        <CalendarDays aria-hidden="true" />
        {label}
      </PopoverTrigger>
      <PopoverPopup align="end" className="border-petlive-rule bg-petlive-paper-raised text-petlive-ink shadow-petlive-sticky" sideOffset={8}>
        <Calendar
          captionLayout="dropdown"
          defaultMonth={selected || today}
          disabled={{ after: today }}
          endMonth={today}
          locale={calendarLocale}
          mode="single"
          onSelect={(date) => {
            if (!date) return;
            onChange(toLocalDateString(date));
            setOpen(false);
          }}
          selected={selected}
          startMonth={startMonth}
        />
      </PopoverPopup>
    </Popover>
  );
}
