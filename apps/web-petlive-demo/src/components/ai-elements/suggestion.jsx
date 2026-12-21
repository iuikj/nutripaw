"use client";

import { Button } from '@/components/ui/button';
import { cn } from '@/lib/utils';

export function Suggestions({ className, contentClassName, children, ...props }) {
  return (
    <div className={cn('relative -mr-5 overflow-hidden after:pointer-events-none after:absolute after:inset-y-0 after:right-0 after:w-10 after:bg-linear-to-l after:from-petlive-paper after:to-transparent', className)} {...props}>
      <div className={cn('no-scrollbar flex snap-x snap-mandatory gap-2 overflow-x-auto overscroll-x-contain pb-2 pr-12', contentClassName)}>{children}</div>
    </div>
  );
}

export function Suggestion({ suggestion, onClick, className, children, ...props }) {
  return (
    <Button
      className={cn('min-h-11 shrink-0 snap-start rounded-full px-4 text-xs sm:min-h-11', className)}
      onClick={() => onClick?.(suggestion)}
      type="button"
      variant="outline"
      {...props}
    >
      {children || suggestion}
    </Button>
  );
}
