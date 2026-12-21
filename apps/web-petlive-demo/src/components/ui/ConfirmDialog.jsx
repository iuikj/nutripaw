import React from 'react';
import {
    AlertDialog,
    AlertDialogAction,
    AlertDialogCancel,
    AlertDialogContent,
    AlertDialogDescription,
    AlertDialogFooter,
    AlertDialogHeader,
    AlertDialogTitle,
} from '@/components/ui/alert-dialog';

/**
 * 通用确认弹窗，基于 COSS/Base UI AlertDialog。
 *
 * @param {object} props
 * @param {boolean} props.open
 * @param {function} props.onOpenChange
 * @param {string} props.title
 * @param {string} props.description
 * @param {string} [props.confirmText='确认']
 * @param {string} [props.cancelText='取消']
 * @param {function} props.onConfirm
 * @param {boolean} [props.destructive=false]
 */
export default function ConfirmDialog({
    open,
    onOpenChange,
    title,
    description,
    confirmText = '确认',
    cancelText = '取消',
    onConfirm,
    destructive = false,
}) {
    const handleConfirm = () => {
        onConfirm?.();
        onOpenChange?.(false);
    };

    return (
        <AlertDialog open={open} onOpenChange={onOpenChange}>
            <AlertDialogContent className="mx-4 max-w-sm rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised shadow-petlive-sticky">
                <AlertDialogHeader className="text-center">
                    <AlertDialogTitle className="text-lg font-bold text-petlive-ink">
                        {title}
                    </AlertDialogTitle>
                    <AlertDialogDescription className="text-sm text-petlive-muted">
                        {description}
                    </AlertDialogDescription>
                </AlertDialogHeader>
                <AlertDialogFooter className="flex-row gap-3 sm:flex-row">
                    <AlertDialogCancel className="mt-0 min-h-11 flex-1 rounded-petlive-control border border-petlive-rule bg-petlive-paper-2 font-medium text-petlive-ink">
                        {cancelText}
                    </AlertDialogCancel>
                    <AlertDialogAction
                        onClick={handleConfirm}
                        className={`min-h-11 flex-1 rounded-petlive-control border-0 font-bold ${
                            destructive
                                ? 'bg-petlive-destructive text-petlive-paper-raised'
                                : 'bg-petlive-ink text-petlive-paper-raised'
                        }`}
                    >
                        {confirmText}
                    </AlertDialogAction>
                </AlertDialogFooter>
            </AlertDialogContent>
        </AlertDialog>
    );
}
