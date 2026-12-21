import { useState } from 'react';
import WeightScale from './ui/WeightScale';
import { Button } from './ui/button';
import { Drawer, DrawerClose, DrawerDescription, DrawerFooter, DrawerHeader, DrawerPanel, DrawerPopup, DrawerTitle } from './ui/drawer';
import { Field, FieldError, FieldLabel } from './ui/field';
import { Input } from './ui/input';
import { Textarea } from './ui/textarea';

const DEFAULT_LABELS = {
  title: '记录体重', description: '', descriptionPrefix: '为', descriptionSuffix: '记录体重变化',
  currentWeight: '当前体重', recordDate: '记录日期', notesOptional: '备注（可选）',
  notesPlaceholder: '例如：饭后称、身体不适', invalidWeight: '请输入有效体重',
  weightInputAriaLabel: '体重输入', saveFailed: '保存失败', cancel: '取消', save: '保存', dateAriaLabel: '记录日期',
};

function todayString() {
  const date = new Date();
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
}

export default function WeightRecordSheet(props) {
  return props.isOpen ? <OpenWeightRecordSheet {...props} /> : null;
}

function OpenWeightRecordSheet({ onClose, onSubmit, petName, defaultWeight = 0, labels = {} }) {
  const copy = { ...DEFAULT_LABELS, ...labels };
  const [weight, setWeight] = useState(Number(defaultWeight) || 0);
  const [recordedDate, setRecordedDate] = useState(todayString());
  const [notes, setNotes] = useState('');
  const [saving, setSaving] = useState(false);
  const [errorMessage, setErrorMessage] = useState('');

  const save = async (event) => {
    event.preventDefault();
    if (!weight || weight <= 0) {
      setErrorMessage(copy.invalidWeight);
      return;
    }
    setSaving(true);
    setErrorMessage('');
    try {
      const result = await onSubmit?.({ weight, recorded_date: recordedDate, notes: notes.trim() });
      if (result?.success) onClose?.();
      else setErrorMessage(result?.message || copy.saveFailed);
    } finally {
      setSaving(false);
    }
  };

  return (
    <Drawer open onOpenChange={(open) => { if (!open && !saving) onClose?.(); }} position="bottom">
      <DrawerPopup className="mx-auto max-w-md bg-[#fcfbf8]" showBar>
        <DrawerHeader className="items-center text-center">
          <DrawerTitle>{copy.title}</DrawerTitle>
          {petName ? <DrawerDescription>{copy.description || `${copy.descriptionPrefix} ${petName} ${copy.descriptionSuffix}`}</DrawerDescription> : null}
        </DrawerHeader>
        <form className="contents" noValidate onSubmit={save}>
          <DrawerPanel className="space-y-5 px-6 pb-1 pt-1" scrollable={false}>
            <Field><FieldLabel>{copy.currentWeight}</FieldLabel><WeightScale inputAriaLabel={copy.weightInputAriaLabel} max={100} min={0.1} onChange={setWeight} value={weight} />{errorMessage ? <FieldError match>{errorMessage}</FieldError> : null}</Field>
            <Field><FieldLabel>{copy.recordDate}</FieldLabel><Input aria-label={copy.dateAriaLabel} max={todayString()} nativeInput onChange={(event) => setRecordedDate(event.target.value)} type="date" value={recordedDate} /></Field>
            <Field><FieldLabel>{copy.notesOptional}</FieldLabel><Textarea aria-label={copy.notesOptional} maxLength={200} onChange={(event) => setNotes(event.target.value)} placeholder={copy.notesPlaceholder} rows={2} value={notes} /></Field>
          </DrawerPanel>
          <DrawerFooter className="grid grid-cols-2 gap-3 border-0 bg-transparent px-6 pt-2">
            <DrawerClose disabled={saving} render={<Button variant="secondary" />}>{copy.cancel}</DrawerClose>
            <Button className="bg-[#2f3a34] text-white" disabled={saving || !weight || weight <= 0} loading={saving} type="submit">{copy.save}</Button>
          </DrawerFooter>
        </form>
      </DrawerPopup>
    </Drawer>
  );
}
