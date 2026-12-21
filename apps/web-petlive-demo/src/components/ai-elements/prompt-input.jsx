"use client";

import { SendIcon, SquareIcon } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { Spinner } from '@/components/ui/spinner';
import { Textarea } from '@/components/ui/textarea';
import { cn } from '@/lib/utils';

export function PromptInput({ onSubmit, children, className, ...props }) {
  const handleSubmit = (event) => {
    event.preventDefault();
    const formData = new FormData(event.currentTarget);
    onSubmit?.({ text: String(formData.get('message') || '') }, event);
  };
  return <form className={cn('rounded-[22px] border bg-background p-2 shadow-sm', className)} onSubmit={handleSubmit} {...props}>{children}</form>;
}

export function PromptInputBody({ className, ...props }) {
  return <div className={cn('flex items-end gap-2', className)} {...props} />;
}

export function PromptInputTextarea({ className, ...props }) {
  return <Textarea className={cn('flex-1 border-0 bg-transparent shadow-none before:hidden', className)} name="message" {...props} />;
}

export function PromptInputFooter({ className, ...props }) {
  return <div className={cn('mt-1 flex items-center justify-between gap-2 px-1 pb-1', className)} {...props} />;
}

export function PromptInputTools({ className, ...props }) {
  return <div className={cn('flex items-center gap-1', className)} {...props} />;
}

export function PromptInputSubmit({ status = 'ready', label = 'Send', className, ...props }) {
  return (
    <Button aria-label={label} className={cn('size-11 rounded-full sm:size-11', className)} size="icon-xl" type="submit" {...props}>
      {status === 'submitted' ? <Spinner /> : status === 'streaming' ? <SquareIcon className="size-4" /> : <SendIcon className="size-4" />}
      <span className="sr-only">{label}</span>
    </Button>
  );
}
