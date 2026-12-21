"use client";

import { ChevronLeftIcon, ChevronRightIcon, ChevronsUpDownIcon } from 'lucide-react';
import { DayPicker } from 'react-day-picker';
import { cn } from '@/lib/utils';

const buttonClassNames = "relative flex size-(--cell-size) items-center justify-center rounded-lg text-base text-foreground not-in-data-selected:hover:bg-accent disabled:pointer-events-none disabled:opacity-64 sm:text-sm [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='opacity-'])]:opacity-80 [&_svg:not([class*='size-'])]:size-4.5 sm:[&_svg:not([class*='size-'])]:size-4";

export function Calendar({
  className,
  classNames,
  showOutsideDays = true,
  components: userComponents,
  mode = 'single',
  ...props
}) {
  const defaultClassNames = {
    button_next: buttonClassNames,
    button_previous: buttonClassNames,
    caption_label: 'flex h-full items-center gap-2 text-base font-medium sm:text-sm',
    day: 'size-(--cell-size) py-px text-sm',
    day_button: cn(
      buttonClassNames,
      'in-data-disabled:pointer-events-none in-[.range-middle]:rounded-none in-[.range-end:not(.range-start)]:rounded-s-none in-[.range-start:not(.range-end)]:rounded-e-none in-[.range-middle]:in-data-selected:bg-accent in-data-selected:bg-primary in-[.range-middle]:in-data-selected:text-foreground in-data-disabled:text-muted-foreground/72 in-data-outside:text-muted-foreground/72 in-data-selected:in-data-outside:text-primary-foreground in-data-selected:text-primary-foreground in-data-disabled:line-through outline-none focus-visible:z-1 focus-visible:ring-[3px] focus-visible:ring-ring/50',
    ),
    dropdown: 'absolute inset-0 bg-popover opacity-0',
    dropdown_root: "relative h-9 rounded-lg border border-input px-[calc(--spacing(3)-1px)] shadow-xs/5 has-focus:border-ring has-focus:ring-[3px] has-focus:ring-ring/50 sm:h-8 [&_svg]:pointer-events-none [&_svg]:-me-1 [&_svg:not([class*='opacity-'])]:opacity-80 [&_svg:not([class*='size-'])]:size-4.5 sm:[&_svg:not([class*='size-'])]:size-4",
    dropdowns: 'flex h-(--cell-size) w-full items-center justify-center gap-1.5 text-base *:[span]:font-medium sm:text-sm',
    hidden: 'invisible',
    month: 'w-full',
    month_caption: 'relative z-2 mx-(--cell-size) mb-1 flex h-(--cell-size) items-center justify-center px-1',
    months: 'relative flex flex-col gap-2 sm:flex-row',
    nav: 'absolute top-0 z-1 flex w-full justify-between',
    outside: 'text-muted-foreground data-selected:bg-accent/50 data-selected:text-muted-foreground',
    range_end: 'range-end',
    range_middle: 'range-middle',
    range_start: 'range-start',
    today: '*:after:pointer-events-none *:after:absolute *:after:bottom-1 *:after:start-1/2 *:after:z-1 *:after:size-[3px] *:after:-translate-x-1/2 *:after:rounded-full *:after:bg-primary [&[data-selected]:not(.range-middle)>*]:after:bg-background [&[data-disabled]>*]:after:bg-foreground/30',
    week_number: 'size-(--cell-size) p-0 text-xs font-medium text-muted-foreground/72',
    weekday: 'size-(--cell-size) p-0 text-xs font-medium text-muted-foreground/72',
  };
  const mergedClassNames = Object.keys(defaultClassNames).reduce((accumulator, key) => {
    accumulator[key] = classNames?.[key]
      ? cn(defaultClassNames[key], classNames[key])
      : defaultClassNames[key];
    return accumulator;
  }, { ...defaultClassNames });
  const defaultComponents = {
    Chevron: ({ className: iconClassName, orientation, ...iconProps }) => {
      if (orientation === 'left') {
        return <ChevronLeftIcon aria-hidden="true" className={cn(iconClassName, 'rtl:rotate-180')} {...iconProps} />;
      }
      if (orientation === 'right') {
        return <ChevronRightIcon aria-hidden="true" className={cn(iconClassName, 'rtl:rotate-180')} {...iconProps} />;
      }
      return <ChevronsUpDownIcon aria-hidden="true" className={iconClassName} {...iconProps} />;
    },
  };

  return (
    <DayPicker
      {...props}
      className={cn('w-fit [--cell-size:--spacing(10)] sm:[--cell-size:--spacing(9)]', className)}
      classNames={mergedClassNames}
      components={{ ...defaultComponents, ...userComponents }}
      data-slot="calendar"
      formatters={{
        formatMonthDropdown: (date) => date.toLocaleString(props.locale?.code || 'default', { month: 'short' }),
        ...props.formatters,
      }}
      mode={mode}
      showOutsideDays={showOutsideDays}
    />
  );
}
