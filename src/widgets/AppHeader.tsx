import React from 'react';
import { ArrowLeft } from 'lucide-react';

interface AppHeaderProps {
  title: string;
  subtitle?: string;
  onBack?: () => void;
  backLabel?: string;
  rightAction?: React.ReactNode;
}

export const AppHeader: React.FC<AppHeaderProps> = ({
  title,
  subtitle,
  onBack,
  backLabel = 'Back',
  rightAction,
}) => {
  return (
    <header className="sticky top-0 z-30 bg-[#F8F5FC]/90 dark:bg-[#13101A]/90 backdrop-blur-md border-b border-[#E7DFF3] dark:border-[#2C243D] px-4 lg:px-8 h-16 flex items-center justify-between gap-3 pt-safe">
      <div className="flex items-center gap-3 min-w-0">
        {onBack && (
          <button
            type="button"
            onClick={onBack}
            aria-label={backLabel}
            className="min-w-[44px] min-h-[44px] -ml-1.5 rounded-2xl flex items-center justify-center text-[#3A2D52] dark:text-[#E8E0F5] hover:bg-[#EFE8FA] dark:hover:bg-[#241D32] active:scale-95 transition-all cursor-pointer shrink-0 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#8B5FD6]"
          >
            <ArrowLeft className="w-5 h-5" />
          </button>
        )}
        <div className="min-w-0">
          <p className="text-[10px] font-semibold text-[#7244BE] dark:text-[#D5C1F4] leading-tight truncate">
            ऐप निर्माता: साहिल कुर्रे
          </p>
          <h1 className="text-[17px] font-bold tracking-tight text-[#221833] dark:text-[#F4EFFB] truncate leading-tight">
            {title}
          </h1>
          {subtitle && (
            <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] truncate hidden sm:block">
              {subtitle}
            </p>
          )}
        </div>
      </div>
      {rightAction && <div className="shrink-0 flex items-center gap-2">{rightAction}</div>}
    </header>
  );
};
