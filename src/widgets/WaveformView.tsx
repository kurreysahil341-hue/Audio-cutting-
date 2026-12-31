import React, { useRef, useState } from 'react';
import { GripVertical } from 'lucide-react';
import { formatPreciseTime } from '../utils/formatTime';

interface WaveformViewProps {
  waveform: number[];
  durationSec: number;
  startSec?: number;
  endSec?: number;
  playheadSec?: number;
  zoom?: number;
  interactive?: boolean;
  onRangeChange?: (startSec: number, endSec: number) => void;
  startLabel?: string;
  endLabel?: string;
  heightClass?: string;
}

export const WaveformView: React.FC<WaveformViewProps> = ({
  waveform,
  durationSec,
  startSec = 0,
  endSec = durationSec,
  playheadSec,
  zoom = 1,
  interactive = false,
  onRangeChange,
  startLabel = 'Start',
  endLabel = 'End',
  heightClass = 'h-52 sm:h-60',
}) => {
  const trackRef = useRef<HTMLDivElement | null>(null);
  const [dragging, setDragging] = useState<'start' | 'end' | null>(null);

  const safeDuration = Math.max(1, durationSec);
  const minGap = Math.min(2, safeDuration * 0.08);
  const startPct = Math.max(0, Math.min(100, (startSec / safeDuration) * 100));
  const endPct = Math.max(startPct, Math.min(100, (endSec / safeDuration) * 100));
  const playheadPct =
    playheadSec !== undefined
      ? Math.max(0, Math.min(100, (playheadSec / safeDuration) * 100))
      : undefined;

  const updateFromClientX = (clientX: number, handle: 'start' | 'end') => {
    if (!trackRef.current || !onRangeChange) return;
    const rect = trackRef.current.getBoundingClientRect();
    const ratio = Math.max(0, Math.min(1, (clientX - rect.left) / rect.width));
    const sec = Number((ratio * safeDuration).toFixed(1));
    if (handle === 'start') {
      const nextStart = Math.max(0, Math.min(sec, endSec - minGap));
      onRangeChange(Number(nextStart.toFixed(1)), endSec);
    } else {
      const nextEnd = Math.min(safeDuration, Math.max(sec, startSec + minGap));
      onRangeChange(startSec, Number(nextEnd.toFixed(1)));
    }
  };

  const handlePointerDown = (
    e: React.PointerEvent<HTMLButtonElement>,
    handle: 'start' | 'end'
  ) => {
    if (!interactive) return;
    e.preventDefault();
    e.stopPropagation();
    e.currentTarget.setPointerCapture(e.pointerId);
    setDragging(handle);
    updateFromClientX(e.clientX, handle);
  };

  const handlePointerMove = (
    e: React.PointerEvent<HTMLButtonElement>,
    handle: 'start' | 'end'
  ) => {
    if (dragging !== handle) return;
    updateFromClientX(e.clientX, handle);
  };

  const handlePointerUp = (e: React.PointerEvent<HTMLButtonElement>) => {
    if (dragging) {
      e.currentTarget.releasePointerCapture(e.pointerId);
      setDragging(null);
    }
  };

  const timelineMarks = [0, 0.25, 0.5, 0.75, 1];

  return (
    <div className="w-full overflow-x-auto pb-2 rounded-3xl bg-white dark:bg-[#1C1627] shadow-[0_8px_28px_rgba(91,51,155,0.08)] dark:shadow-[0_8px_28px_rgba(0,0,0,0.3)] p-4 sm:p-5">
      <div
        className="relative select-none"
        style={{
          width: zoom > 1 ? `${zoom * 100}%` : '100%',
          minWidth: '100%',
        }}
      >
        {/* Top time markers */}
        <div className="flex items-center justify-between text-[11px] font-mono tabular-nums text-[#7C6D92] dark:text-[#9E90B5] mb-3 px-1">
          {timelineMarks.map((mark) => (
            <span key={mark}>{formatPreciseTime(safeDuration * mark).slice(0, 5)}</span>
          ))}
        </div>

        {/* Track Container */}
        <div
          ref={trackRef}
          className={`relative w-full ${heightClass} rounded-2xl bg-[#F6F1FC] dark:bg-[#15111E] overflow-hidden flex items-center px-1.5`}
        >
          {/* Dimmed left excluded overlay */}
          <div
            className="absolute top-0 bottom-0 left-0 bg-[#E6DDF5]/65 dark:bg-[#0D0A14]/70 pointer-events-none z-10"
            style={{ width: `${startPct}%` }}
          />

          {/* Dimmed right excluded overlay */}
          <div
            className="absolute top-0 bottom-0 right-0 bg-[#E6DDF5]/65 dark:bg-[#0D0A14]/70 pointer-events-none z-10"
            style={{ width: `${Math.max(0, 100 - endPct)}%` }}
          />

          {/* Selected highlight band */}
          <div
            className="absolute top-0 bottom-0 bg-gradient-to-r from-[#8B5FD6]/12 via-[#B565C0]/10 to-[#E05697]/14 dark:from-[#B798EE]/18 dark:to-[#F18CBC]/18 border-y-2 border-[#8B5FD6]/50 dark:border-[#B798EE]/50 pointer-events-none z-0"
            style={{
              left: `${startPct}%`,
              width: `${Math.max(0, endPct - startPct)}%`,
            }}
          />

          {/* Waveform bars */}
          <div className="relative z-[5] w-full h-full flex items-center justify-between gap-[2px] sm:gap-[3px] px-1">
            {waveform.map((amp, idx) => {
              const barPct = (idx / Math.max(1, waveform.length - 1)) * 100;
              const inSelection = barPct >= startPct && barPct <= endPct;
              const isPastPlayhead =
                playheadPct !== undefined && barPct <= playheadPct && inSelection;
              return (
                <div
                  key={idx}
                  className="flex-1 h-full flex items-center justify-center"
                >
                  <div
                    className={`w-full rounded-full transition-colors duration-100 ${
                      isPastPlayhead
                        ? 'bg-[#E05697] dark:bg-[#F18CBC]'
                        : inSelection
                        ? 'bg-gradient-to-b from-[#8B5FD6] to-[#D95B9B] dark:from-[#B798EE] dark:to-[#EC7DB2]'
                        : 'bg-[#CFC2E3] dark:bg-[#3A304E]'
                    }`}
                    style={{
                      height: `${Math.max(14, amp * 82)}%`,
                      minWidth: '2px',
                    }}
                  />
                </div>
              );
            })}
          </div>

          {/* Playhead line */}
          {playheadPct !== undefined && (
            <div
              className="absolute top-0 bottom-0 w-[2.5px] bg-[#221833] dark:bg-white z-20 pointer-events-none"
              style={{ left: `${playheadPct}%` }}
            >
              <div className="w-3 h-3 rounded-full bg-[#221833] dark:bg-white -ml-[4.5px] -mt-0.5 shadow-sm" />
            </div>
          )}

          {/* Start Handle */}
          {interactive && (
            <button
              type="button"
              aria-label={startLabel}
              onPointerDown={(e) => handlePointerDown(e, 'start')}
              onPointerMove={(e) => handlePointerMove(e, 'start')}
              onPointerUp={handlePointerUp}
              onPointerCancel={handlePointerUp}
              style={{ left: `${startPct}%` }}
              className="absolute top-0 bottom-0 -translate-x-1/2 z-30 w-11 flex items-center justify-center cursor-ew-resize touch-none focus-visible:outline-none group"
            >
              <div className="w-[3px] h-full bg-[#8B5FD6] dark:bg-[#B798EE] rounded-full relative flex items-center justify-center">
                <div
                  className={`w-7 h-12 rounded-xl bg-[#8B5FD6] dark:bg-[#B798EE] text-white dark:text-[#181026] shadow-[0_6px_16px_rgba(139,95,214,0.38)] flex items-center justify-center transition-transform ${
                    dragging === 'start' ? 'scale-110' : 'group-hover:scale-105'
                  }`}
                >
                  <GripVertical className="w-4 h-4" />
                </div>
              </div>
            </button>
          )}

          {/* End Handle */}
          {interactive && (
            <button
              type="button"
              aria-label={endLabel}
              onPointerDown={(e) => handlePointerDown(e, 'end')}
              onPointerMove={(e) => handlePointerMove(e, 'end')}
              onPointerUp={handlePointerUp}
              onPointerCancel={handlePointerUp}
              style={{ left: `${endPct}%` }}
              className="absolute top-0 bottom-0 -translate-x-1/2 z-30 w-11 flex items-center justify-center cursor-ew-resize touch-none focus-visible:outline-none group"
            >
              <div className="w-[3px] h-full bg-[#E05697] dark:bg-[#F18CBC] rounded-full relative flex items-center justify-center">
                <div
                  className={`w-7 h-12 rounded-xl bg-[#E05697] dark:bg-[#F18CBC] text-white dark:text-[#230E1A] shadow-[0_6px_16px_rgba(224,86,151,0.38)] flex items-center justify-center transition-transform ${
                    dragging === 'end' ? 'scale-110' : 'group-hover:scale-105'
                  }`}
                >
                  <GripVertical className="w-4 h-4" />
                </div>
              </div>
            </button>
          )}
        </div>
      </div>
    </div>
  );
};
