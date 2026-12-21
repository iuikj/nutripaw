import { memo } from 'react';
import { cn } from '@/lib/utils';

export function Message({ className, from, ...props }) {
  return <div className={cn('group flex w-full max-w-[95%] flex-col gap-2', from === 'user' ? 'ml-auto items-end' : 'items-start', className)} {...props} />;
}

export function MessageContent({ className, ...props }) {
  return <div className={cn('w-fit min-w-0 max-w-full overflow-hidden text-sm', className)} {...props} />;
}

export const MessageResponse = memo(function MessageResponse({ className, children, ...props }) {
  return <p className={cn('whitespace-pre-wrap leading-6', className)} {...props}>{children}</p>;
});
