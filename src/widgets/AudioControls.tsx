import React from 'react';
import { Play, Pause, ZoomIn, ZoomOut, RotateCcw } from 'lucide-react';

interface AudioControlsProps {
  isPlaying: boolean;
  onTogglePlay: () => void;
  onZoomIn?: () => void;
  onZoomOut?: () => void;
  onReset?: () => void;
  canZoomIn?: boolean;
  canZoomOut?: boolean;
  playLabel: string;
  pauseLabel: string;
  zoomInLabel?: string;
  zoomOutLabel?: string;
  resetLabel?: string;
}

export const AudioControls: React.FC<AudioControlsProps> = ({
  isPlaying,
  onTogglePlay,
  onZoomIn,
  onZoomOut,
  onReset,
  canZoomIn = true,
  canZoomOut = true,
  playLabel,
  pauseLabel,
  zoomInLabel = 'Zoom In',
  zoomOutLabel = 'Zoom Out',
  resetLabel = 'Reset',
}) => {
  return (
    <div className="flex items-center justify-between gap-2 sm:gap-3 flex-wrap">
      <div className="flex items-center gap-2">
        {onZoomOut && (
          <button
            type="button"
            onClick={onZoomOut}
            disabled={!canZoomOut}
            aria-label={zoomOutLabel}
            className="min-w-[44px] min-h-[44px] px-3 rounded-2xl bg-white dark:bg-[#1C1627] text-[#3A2D52] dark:text-[#E8E0F5] hover:bg-[#EFE8FA] dark:hover:bg-[#272038] disabled:opacity-40 disabled:pointer-events-none flex items-center justify-center gap-1.5 text-xs font-semibold shadow-[0_4px_14px_rgba(91,51,155,0.06)] dark:shadow-none transition-all active:scale-95 cursor-pointer whitespace-nowrap"
          >
            <ZoomOut className="w-4 h-4" />
            <span className="hidden sm:inline">{zoomOutLabel}</span>
          </button>
        )}
        {onZoomIn && (
          <button
            type="button"
            onClick={onZoomIn}
            disabled={!canZoomIn}
            aria-label={zoomInLabel}
            className="min-w-[44px] min-h-[44px] px-3 rounded-2xl bg-white dark:bg-[#1C1627] text-[#3A2D52] dark:text-[#E8E0F5] hover:bg-[#EFE8FA] dark:hover:bg-[#272038] disabled:opacity-40 disabled:pointer-events-none flex items-center justify-center gap-1.5 text-xs font-semibold shadow-[0_4px_14px_rgba(91,51,155,0.06)] dark:shadow-none transition-all active:scale-95 cursor-pointer whitespace-nowrap"
          >
            <ZoomIn className="w-4 h-4" />
            <span className="hidden sm:inline">{zoomInLabel}</span>
          </button>
        )}
      </div>

      <button
        type="button"
        onClick={onTogglePlay}
        className="min-h-[52px] px-7 rounded-2xl bg-[#8B5FD6] hover:bg-[#7A4EC6] dark:bg-[#B798EE] dark:hover:bg-[#C6ABF3] text-white dark:text-[#181026] font-bold text-sm flex items-center justify-center gap-2.5 shadow-[0_8px_22px_rgba(139,95,214,0.3)] active:scale-[0.97] transition-all cursor-pointer whitespace-nowrap"
      >
        {isPlaying ? (
          <>
            <Pause className="w-5 h-5 fill-current" />
            <span>{pauseLabel}</span>
          </>
        ) : (
          <>
            <Play className="w-5 h-5 fill-current" />
            <span>{playLabel}</span>
          </>
        )}
      </button>

      {onReset && (
        <button
          type="button"
          onClick={onReset}
          aria-label={resetLabel}
          className="min-w-[44px] min-h-[44px] px-3.5 rounded-2xl bg-[#FCE7F1] hover:bg-[#F9D5E6] dark:bg-[#362032] dark:hover:bg-[#442840] text-[#B4326F] dark:text-[#F4A9CC] flex items-center justify-center gap-1.5 text-xs font-semibold transition-all active:scale-95 cursor-pointer whitespace-nowrap"
        >
          <RotateCcw className="w-4 h-4" />
          <span>{resetLabel}</span>
        </button>
      )}
    </div>
  );
};
