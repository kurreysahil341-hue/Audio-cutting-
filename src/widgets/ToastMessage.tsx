import React from 'react';
import { CheckCircle2, AlertCircle, X } from 'lucide-react';

export interface ToastState {
  message: string;
  tone: 'success' | 'error';
}

interface ToastMessageProps {
  toast: ToastState | null;
  onDismiss: () => void;
}

export const ToastMessage: React.FC<ToastMessageProps> = ({ toast, onDismiss }) => {
  if (!toast) return null;

  const isSuccess = toast.tone === 'success';

  return (
    <div
      role="status"
      aria-live="polite"
      className="fixed bottom-22 md:bottom-6 left-1/2 -translate-x-1/2 z-50 w-[calc(100%-2rem)] max-w-md animate-screen-in"
    >
      <div
        className={`rounded-2xl px-4 py-3 flex items-center gap-3 shadow-[0_12px_32px_rgba(34,24,51,0.18)] dark:shadow-[0_12px_32px_rgba(0,0,0,0.45)] ${
          isSuccess
            ? 'bg-[#2B1F42] text-white dark:bg-[#EFE8FA] dark:text-[#221833]'
            : 'bg-[#A6294F] text-white dark:bg-[#FAD6E0] dark:text-[#5B1127]'
        }`}
      >
        {isSuccess ? (
          <CheckCircle2 className="w-5 h-5 text-[#F4A9CC] dark:text-[#7244BE] shrink-0" />
        ) : (
          <AlertCircle className="w-5 h-5 text-[#FFD3E0] dark:text-[#B5284E] shrink-0" />
        )}
        <p className="text-sm font-medium flex-1 leading-snug">{toast.message}</p>
        <button
          type="button"
          onClick={onDismiss}
          aria-label="Dismiss"
          className="min-w-[36px] min-h-[36px] -mr-1.5 rounded-xl flex items-center justify-center opacity-80 hover:opacity-100 cursor-pointer"
        >
          <X className="w-4 h-4" />
        </button>
      </div>
    </div>
  );
};
