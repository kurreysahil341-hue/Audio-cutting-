import React from 'react';
import { Play, Pause, Check, Music2 } from 'lucide-react';
import type { AudioItem } from '../types/audio';
import { formatDuration } from '../utils/formatTime';

interface AudioCardProps {
  audio: AudioItem;
  isPlaying?: boolean;
  onTogglePlay?: () => void;
  onSelect?: () => void;
  selectable?: boolean;
  selected?: boolean;
  onToggleSelect?: () => void;
  trailing?: React.ReactNode;
  leadingBadge?: string;
  accent?: 'purple' | 'pink';
  subtitleExtra?: string;
}

export const AudioCard: React.FC<AudioCardProps> = ({
  audio,
  isPlaying = false,
  onTogglePlay,
  onSelect,
  selectable = false,
  selected = false,
  onToggleSelect,
  trailing,
  leadingBadge,
  accent = 'purple',
  subtitleExtra,
}) => {
  const iconAccent =
    accent === 'pink'
      ? 'bg-[#FCE7F1] text-[#C43B7B] dark:bg-[#3A2234] dark:text-[#F4A9CC]'
      : 'bg-[#EFE8FA] text-[#7244BE] dark:bg-[#2C2242] dark:text-[#C8B0EE]';

  const activePlayBg =
    accent === 'pink'
      ? 'bg-[#E05697] text-white dark:bg-[#EC7DB2] dark:text-[#230E1A]'
      : 'bg-[#8B5FD6] text-white dark:bg-[#B798EE] dark:text-[#181026]';

  return (
    <div
      className={`rounded-2xl p-3.5 sm:p-4 transition-all duration-150 flex items-center gap-3 ${
        selected
          ? 'bg-[#F0E7FC] dark:bg-[#2A203E] shadow-[0_0_0_1.5px_#8B5FD6] dark:shadow-[0_0_0_1.5px_#B798EE]'
          : 'bg-white dark:bg-[#1C1627] shadow-[0_4px_18px_rgba(91,51,155,0.055)] dark:shadow-[0_4px_18px_rgba(0,0,0,0.22)] hover:bg-[#FAF7FE] dark:hover:bg-[#221B30]'
      }`}
    >
      {selectable && (
        <button
          type="button"
          onClick={onToggleSelect}
          aria-pressed={selected}
          aria-label={`Select ${audio.name}`}
          className={`min-w-[44px] min-h-[44px] -ml-1.5 flex items-center justify-center rounded-xl shrink-0 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#8B5FD6]`}
        >
          <span
            className={`w-6 h-6 rounded-lg flex items-center justify-center transition-colors ${
              selected
                ? 'bg-[#8B5FD6] dark:bg-[#B798EE] text-white dark:text-[#181026]'
                : 'border-2 border-[#CBBCE2] dark:border-[#4A3D63] bg-transparent'
            }`}
          >
            {selected && <Check className="w-4 h-4 stroke-[3]" />}
          </span>
        </button>
      )}

      {leadingBadge && (
        <div className="w-9 h-9 rounded-xl bg-[#EFE8FA] dark:bg-[#2D2342] text-[#663BB0] dark:text-[#D5C1F4] flex items-center justify-center font-mono text-xs font-semibold tabular-nums shrink-0">
          {leadingBadge}
        </div>
      )}

      {onTogglePlay ? (
        <button
          type="button"
          onClick={onTogglePlay}
          aria-label={isPlaying ? `Pause ${audio.name}` : `Play ${audio.name}`}
          className={`min-w-[44px] min-h-[44px] rounded-2xl flex items-center justify-center shrink-0 transition-all active:scale-95 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#8B5FD6] ${
            isPlaying ? activePlayBg : iconAccent
          }`}
        >
          {isPlaying ? (
            <Pause className="w-4 h-4 fill-current" />
          ) : (
            <Play className="w-4 h-4 fill-current ml-0.5" />
          )}
        </button>
      ) : (
        <div
          className={`w-11 h-11 rounded-2xl flex items-center justify-center shrink-0 ${iconAccent}`}
        >
          <Music2 className="w-5 h-5" />
        </div>
      )}

      {onSelect ? (
        <button
          type="button"
          onClick={onSelect}
          className="flex-1 min-w-0 text-left py-1 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#8B5FD6] rounded-lg"
        >
          <p className="text-[15px] font-semibold text-[#221833] dark:text-[#F4EFFB] truncate">
            {audio.name}
          </p>
          <p className="mt-0.5 text-xs text-[#6D5F82] dark:text-[#A89BBD] tabular-nums truncate">
            <span>{audio.format}</span>
            <span className="mx-1.5" aria-hidden="true">·</span>
            <span>{formatDuration(audio.durationSec)}</span>
            <span className="mx-1.5" aria-hidden="true">·</span>
            <span>{subtitleExtra || audio.sizeLabel}</span>
          </p>
        </button>
      ) : (
        <div className="flex-1 min-w-0 py-1">
          <p className="text-[15px] font-semibold text-[#221833] dark:text-[#F4EFFB] truncate">
            {audio.name}
          </p>
          <p className="mt-0.5 text-xs text-[#6D5F82] dark:text-[#A89BBD] tabular-nums truncate">
            <span>{audio.format}</span>
            <span className="mx-1.5" aria-hidden="true">·</span>
            <span>{formatDuration(audio.durationSec)}</span>
            <span className="mx-1.5" aria-hidden="true">·</span>
            <span>{subtitleExtra || audio.sizeLabel}</span>
          </p>
        </div>
      )}

      {trailing && <div className="shrink-0 flex items-center gap-1">{trailing}</div>}
    </div>
  );
};
