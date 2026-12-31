import React from 'react';
import { ChevronRight } from 'lucide-react';

interface MainFeatureCardProps {
  title: string;
  description: string;
  icon: React.ReactNode;
  accent: 'purple' | 'pink' | 'lavender' | 'rose';
  meta?: string;
  onClick: () => void;
}

const ACCENT_STYLES: Record<
  MainFeatureCardProps['accent'],
  { cardBg: string; iconWrap: string; iconColor: string; arrow: string }
> = {
  purple: {
    cardBg:
      'bg-[#F1EAFC] hover:bg-[#E8DDF9] dark:bg-[#241C36] dark:hover:bg-[#2D2344]',
    iconWrap:
      'bg-[#8B5FD6] text-white dark:bg-[#9D74E3] dark:text-[#160F24] shadow-[0_6px_16px_rgba(139,95,214,0.28)]',
    iconColor: 'text-white',
    arrow: 'text-[#7244BE] dark:text-[#C8B0EE]',
  },
  pink: {
    cardBg:
      'bg-[#FCEBF3] hover:bg-[#F9DEEC] dark:bg-[#2C1B2B] dark:hover:bg-[#382236]',
    iconWrap:
      'bg-[#E05697] text-white dark:bg-[#EC7DB2] dark:text-[#230E1A] shadow-[0_6px_16px_rgba(224,86,151,0.26)]',
    iconColor: 'text-white',
    arrow: 'text-[#C43B7B] dark:text-[#F4A9CC]',
  },
  lavender: {
    cardBg:
      'bg-[#FFFFFF] hover:bg-[#F5F0FC] dark:bg-[#1E182B] dark:hover:bg-[#272038]',
    iconWrap:
      'bg-[#E5D7FA] text-[#663BB0] dark:bg-[#35294F] dark:text-[#D5C1F4]',
    iconColor: '',
    arrow: 'text-[#7244BE] dark:text-[#C8B0EE]',
  },
  rose: {
    cardBg:
      'bg-[#FFFFFF] hover:bg-[#FDF2F7] dark:bg-[#211828] dark:hover:bg-[#2C1F35]',
    iconWrap:
      'bg-[#FAD9E9] text-[#BE3373] dark:bg-[#44253B] dark:text-[#F7B7D6]',
    iconColor: '',
    arrow: 'text-[#C43B7B] dark:text-[#F4A9CC]',
  },
};

export const MainFeatureCard: React.FC<MainFeatureCardProps> = ({
  title,
  description,
  icon,
  accent,
  meta,
  onClick,
}) => {
  const styles = ACCENT_STYLES[accent];

  return (
    <button
      type="button"
      onClick={onClick}
      className={`group w-full text-left rounded-3xl p-5 sm:p-6 transition-all duration-150 active:scale-[0.985] cursor-pointer shadow-[0_6px_22px_rgba(91,51,155,0.06)] dark:shadow-[0_8px_24px_rgba(0,0,0,0.26)] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#8B5FD6] flex flex-col justify-between min-h-[156px] sm:min-h-[168px] ${styles.cardBg}`}
    >
      <div className="flex items-start justify-between gap-3 w-full">
        <div
          className={`w-13 h-13 rounded-2xl flex items-center justify-center shrink-0 transition-transform duration-150 group-hover:scale-105 ${styles.iconWrap}`}
        >
          {icon}
        </div>
        <div
          className={`w-9 h-9 rounded-full flex items-center justify-center opacity-75 group-hover:opacity-100 group-hover:translate-x-0.5 transition-all shrink-0 ${styles.arrow}`}
        >
          <ChevronRight className="w-5 h-5" />
        </div>
      </div>

      <div className="mt-5 w-full">
        <h2 className="text-[17px] sm:text-lg font-bold text-[#221833] dark:text-[#F4EFFB] leading-snug">
          {title}
        </h2>
        <p className="mt-1 text-[13px] text-[#66587A] dark:text-[#B4A7C9] leading-relaxed line-clamp-2">
          {description}
        </p>
        {meta && (
          <p className="mt-2.5 text-xs font-medium text-[#7244BE] dark:text-[#CEB9F0] tabular-nums">
            {meta}
          </p>
        )}
      </div>
    </button>
  );
};
