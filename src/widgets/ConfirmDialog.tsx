import React, { useEffect } from 'react';
import { X } from 'lucide-react';

interface ConfirmDialogProps {
  open: boolean;
  title: string;
  description?: string;
  onClose: () => void;
  children?: React.ReactNode;
  primaryLabel?: string;
  onPrimary?: () => void;
  primaryTone?: 'purple' | 'pink' | 'danger';
  secondaryLabel?: string;
  maxWidthClass?: string;
}

export const ConfirmDialog: React.FC<ConfirmDialogProps> = ({
  open,
  title,
  description,
  onClose,
  children,
  primaryLabel,
  onPrimary,
  primaryTone = 'purple',
  secondaryLabel,
  maxWidthClass = 'max-w-md',
}) => {
  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [open, onClose]);

  if (!open) return null;

  const primaryClass =
    primaryTone === 'danger'
      ? 'bg-[#D6456B] hover:bg-[#C0385C] text-white'
      : primaryTone === 'pink'
      ? 'bg-[#E05697] hover:bg-[#CC4685] dark:bg-[#EC7DB2] dark:hover:bg-[#F296C2] text-white dark:text-[#230E1A]'
      : 'bg-[#8B5FD6] hover:bg-[#7A4EC6] dark:bg-[#B798EE] dark:hover:bg-[#C8B0F4] text-white dark:text-[#181026]';

  return (
    <div
      className="fixed inset-0 z-50 flex items-end sm:items-center justify-center p-4 bg-[#181124]/45 dark:bg-black/65 backdrop-blur-sm animate-screen-in"
      role="dialog"
      aria-modal="true"
      aria-labelledby="dialog-title"
      onClick={onClose}
    >
      <div
        className={`w-full ${maxWidthClass} rounded-3xl bg-white dark:bg-[#1E182B] p-6 shadow-[0_20px_50px_rgba(24,17,36,0.22)] dark:shadow-[0_20px_50px_rgba(0,0,0,0.55)]`}
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-start justify-between gap-3">
          <h2
            id="dialog-title"
            className="text-lg font-bold text-[#221833] dark:text-[#F4EFFB] leading-snug"
          >
            {title}
          </h2>
          <button
            type="button"
            onClick={onClose}
            aria-label="Close"
            className="min-w-[40px] min-h-[40px] -mt-1.5 -mr-1.5 rounded-2xl flex items-center justify-center text-[#6D5F82] dark:text-[#A89BBD] hover:bg-[#F3ECFB] dark:hover:bg-[#2A223A] transition-colors cursor-pointer"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {description && (
          <p className="mt-2 text-sm text-[#5D5072] dark:text-[#B8ABC9] leading-relaxed">
            {description}
          </p>
        )}

        {children && <div className="mt-4">{children}</div>}

        {(primaryLabel || secondaryLabel) && (
          <div className="mt-6 flex items-center justify-end gap-2.5">
            {secondaryLabel && (
              <button
                type="button"
                onClick={onClose}
                className="min-h-[46px] px-5 rounded-2xl bg-[#F3ECFB] hover:bg-[#E7DBF8] dark:bg-[#2B233B] dark:hover:bg-[#352B49] text-[#3B2E54] dark:text-[#E8E0F5] font-semibold text-sm transition-colors cursor-pointer whitespace-nowrap"
              >
                {secondaryLabel}
              </button>
            )}
            {primaryLabel && onPrimary && (
              <button
                type="button"
                onClick={onPrimary}
                className={`min-h-[46px] px-6 rounded-2xl font-bold text-sm transition-all active:scale-[0.98] cursor-pointer whitespace-nowrap ${primaryClass}`}
              >
                {primaryLabel}
              </button>
            )}
          </div>
        )}
      </div>
    </div>
  );
};
