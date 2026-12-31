import React from 'react';

interface AppLogoProps {
  size?: number;
}

export const AppLogo: React.FC<AppLogoProps> = ({ size = 40 }) => {
  return (
    <div
      style={{ width: size, height: size }}
      className="rounded-2xl bg-gradient-to-br from-[#8B5FD6] to-[#E05697] dark:from-[#9F77E3] dark:to-[#E86CA6] flex items-center justify-center shrink-0 shadow-[0_6px_18px_rgba(139,95,214,0.28)] dark:shadow-[0_6px_18px_rgba(0,0,0,0.4)]"
      aria-hidden="true"
    >
      <svg
        width={size * 0.58}
        height={size * 0.58}
        viewBox="0 0 28 28"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
      >
        <rect x="3" y="10" width="3" height="8" rx="1.5" fill="white" fillOpacity="0.88" />
        <rect x="8.5" y="5" width="3" height="18" rx="1.5" fill="white" />
        <rect x="14" y="8" width="3" height="12" rx="1.5" fill="white" fillOpacity="0.92" />
        <rect x="19.5" y="3.5" width="3" height="21" rx="1.5" fill="white" />
        <path
          d="M25 11.5V16.5"
          stroke="white"
          strokeOpacity="0.72"
          strokeWidth="2.4"
          strokeLinecap="round"
        />
      </svg>
    </div>
  );
};
