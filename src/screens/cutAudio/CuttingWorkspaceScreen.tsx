import React, { useEffect, useState } from 'react';
import { Scissors, Minus, Plus, Music2, ArrowRightLeft } from 'lucide-react';
import type { AudioItem } from '../../types/audio';
import type { Language } from '../../theme/appTheme';
import { getTranslations } from '../../i18n/translations';
import { formatPreciseTime, formatDuration } from '../../utils/formatTime';
import { AppHeader } from '../../widgets/AppHeader';
import { WaveformView } from '../../widgets/WaveformView';
import { AudioControls } from '../../widgets/AudioControls';

interface CuttingWorkspaceScreenProps {
  lang: Language;
  audio: AudioItem;
  isProcessing?: boolean;
  onCut: (startSec: number, endSec: number) => void;
  onChangeFile: () => void;
  onBack: () => void;
}

const ZOOM_STEPS = [1, 1.5, 2, 3];

export const CuttingWorkspaceScreen: React.FC<CuttingWorkspaceScreenProps> = ({
  lang,
  audio,
  isProcessing = false,
  onCut,
  onChangeFile,
  onBack,
}) => {
  const t = getTranslations(lang);
  const safeDur = Math.max(1, audio.durationSec);
  const defaultStart = Number((safeDur * 0.2).toFixed(1));
  const defaultEnd = Number((safeDur * 0.72).toFixed(1));

  const [startSec, setStartSec] = useState(defaultStart);
  const [endSec, setEndSec] = useState(defaultEnd);
  const [zoomIndex, setZoomIndex] = useState(0);
  const [isPlaying, setIsPlaying] = useState(false);
  const [playheadSec, setPlayheadSec] = useState(defaultStart);
  const previewAudioRef = React.useRef<HTMLAudioElement | null>(null);

  // Reset range if audio changes
  useEffect(() => {
    const d = Math.max(1, audio.durationSec);
    const nextStart = Number((d * 0.2).toFixed(1));
    const nextEnd = Number((d * 0.72).toFixed(1));
    setStartSec(nextStart);
    setEndSec(nextEnd);
    setPlayheadSec(nextStart);
    setIsPlaying(false);
    setZoomIndex(0);
    if (previewAudioRef.current) {
      previewAudioRef.current.pause();
    }
  }, [audio.id, audio.durationSec]);

  // Real audio range playback for device files + animated playhead for all items
  useEffect(() => {
    if (!isPlaying) {
      if (previewAudioRef.current) {
        previewAudioRef.current.pause();
      }
      return;
    }

    if (audio.isRealFile && audio.objectUrl) {
      if (!previewAudioRef.current) {
        previewAudioRef.current = new Audio();
      }
      const el = previewAudioRef.current;
      if (el.src !== audio.objectUrl) {
        el.src = audio.objectUrl;
      }
      el.currentTime = startSec;
      el.play().catch(() => undefined);
    }

    const timer = window.setInterval(() => {
      setPlayheadSec((prev) => {
        const next = Number((prev + 0.1).toFixed(1));
        if (next >= endSec) {
          if (previewAudioRef.current) {
            previewAudioRef.current.currentTime = startSec;
          }
          return startSec;
        }
        return next;
      });
    }, 100);
    return () => {
      window.clearInterval(timer);
    };
  }, [isPlaying, startSec, endSec, audio.isRealFile, audio.objectUrl]);

  useEffect(() => {
    return () => {
      if (previewAudioRef.current) {
        previewAudioRef.current.pause();
        previewAudioRef.current.src = '';
      }
    };
  }, []);

  const handleRangeChange = (nextStart: number, nextEnd: number) => {
    setStartSec(nextStart);
    setEndSec(nextEnd);
    if (playheadSec < nextStart || playheadSec > nextEnd) {
      setPlayheadSec(nextStart);
    }
  };

  const nudgeStart = (delta: number) => {
    const next = Math.max(0, Math.min(endSec - 0.5, Number((startSec + delta).toFixed(1))));
    handleRangeChange(next, endSec);
  };

  const nudgeEnd = (delta: number) => {
    const next = Math.min(
      safeDur,
      Math.max(startSec + 0.5, Number((endSec + delta).toFixed(1)))
    );
    handleRangeChange(startSec, next);
  };

  const handleReset = () => {
    setIsPlaying(false);
    setStartSec(defaultStart);
    setEndSec(defaultEnd);
    setPlayheadSec(defaultStart);
    setZoomIndex(0);
  };

  const selectedDuration = Math.max(0, endSec - startSec);
  const isRangeValid = startSec >= 0 && endSec <= safeDur + 0.05 && endSec - startSec >= 0.5;
  const isMiddleCut = startSec > 0.5 && endSec < safeDur - 0.5;

  return (
    <div className="min-h-full animate-screen-in">
      <AppHeader
        title={t.workspaceTitle}
        subtitle={audio.name}
        onBack={onBack}
        rightAction={
          <button
            type="button"
            onClick={onChangeFile}
            className="min-h-[40px] px-3 rounded-xl bg-[#EFE8FA] dark:bg-[#272038] text-[#5B339B] dark:text-[#D5C1F4] text-xs font-semibold flex items-center gap-1.5 cursor-pointer whitespace-nowrap"
          >
            <ArrowRightLeft className="w-3.5 h-3.5" />
            <span>{t.changeFile}</span>
          </button>
        }
      />

      <div className="w-full max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 pt-5 pb-28 md:pb-12 space-y-5">
        {/* Selected File Summary */}
        <div className="rounded-3xl bg-white dark:bg-[#1C1627] p-4 flex items-center gap-3.5 shadow-[0_4px_18px_rgba(91,51,155,0.06)] dark:shadow-[0_4px_18px_rgba(0,0,0,0.22)]">
          <div className="w-12 h-12 rounded-2xl bg-[#EFE8FA] dark:bg-[#2C2242] text-[#7244BE] dark:text-[#C8B0EE] flex items-center justify-center shrink-0">
            <Music2 className="w-5 h-5" />
          </div>
          <div className="min-w-0 flex-1">
            <p className="text-[15px] font-bold text-[#221833] dark:text-[#F4EFFB] truncate">
              {audio.name}
            </p>
            <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] tabular-nums mt-0.5">
              <span>{audio.format}</span>
              <span className="mx-1.5">·</span>
              <span>{formatDuration(audio.durationSec)}</span>
              <span className="mx-1.5">·</span>
              <span>{audio.sizeLabel}</span>
            </p>
          </div>
          {isMiddleCut && (
            <span className="hidden sm:inline text-xs font-medium text-[#C43B7B] dark:text-[#F4A9CC] whitespace-nowrap">
              {t.middleCutNote}
            </span>
          )}
        </div>

        {/* Waveform Editor */}
        <div>
          <WaveformView
            waveform={audio.waveform}
            durationSec={audio.durationSec}
            startSec={startSec}
            endSec={endSec}
            playheadSec={playheadSec}
            zoom={ZOOM_STEPS[zoomIndex]}
            interactive
            onRangeChange={handleRangeChange}
            startLabel={t.startTime}
            endLabel={t.endTime}
          />
          <p className="mt-2.5 text-xs text-center text-[#6D5F82] dark:text-[#A89BBD]">
            {t.waveformHint}
          </p>
        </div>

        {/* Start / Selected Duration / End Cards */}
        <div className="grid grid-cols-3 gap-2.5 sm:gap-4">
          <div className="rounded-2xl bg-white dark:bg-[#1C1627] p-3.5 text-center shadow-[0_4px_16px_rgba(91,51,155,0.05)] dark:shadow-none">
            <p className="text-[11px] font-semibold text-[#7244BE] dark:text-[#C8B0EE] mb-1">
              {t.startTime}
            </p>
            <p className="font-mono text-base sm:text-xl font-semibold text-[#221833] dark:text-[#F4EFFB] tabular-nums">
              {formatPreciseTime(startSec)}
            </p>
            <div className="mt-2 flex items-center justify-center gap-1.5">
              <button
                type="button"
                onClick={() => nudgeStart(-0.5)}
                aria-label={`${t.startTime} -0.5s`}
                className="w-8 h-8 rounded-xl bg-[#F3ECFB] dark:bg-[#2A213C] text-[#5B339B] dark:text-[#D5C1F4] flex items-center justify-center cursor-pointer active:scale-95"
              >
                <Minus className="w-3.5 h-3.5" />
              </button>
              <button
                type="button"
                onClick={() => nudgeStart(0.5)}
                aria-label={`${t.startTime} +0.5s`}
                className="w-8 h-8 rounded-xl bg-[#F3ECFB] dark:bg-[#2A213C] text-[#5B339B] dark:text-[#D5C1F4] flex items-center justify-center cursor-pointer active:scale-95"
              >
                <Plus className="w-3.5 h-3.5" />
              </button>
            </div>
          </div>

          <div className="rounded-2xl bg-gradient-to-b from-[#F1EAFC] to-[#FCEBF3] dark:from-[#29203C] dark:to-[#321F31] p-3.5 text-center flex flex-col justify-center">
            <p className="text-[11px] font-semibold text-[#663BB0] dark:text-[#D5C1F4] mb-1">
              {t.selectedDuration}
            </p>
            <p className="font-mono text-lg sm:text-2xl font-bold text-[#221833] dark:text-white tabular-nums">
              {formatPreciseTime(selectedDuration)}
            </p>
            <p className="text-[11px] text-[#6D5F82] dark:text-[#B8ABC9] mt-1 tabular-nums">
              {ZOOM_STEPS[zoomIndex]}x
            </p>
          </div>

          <div className="rounded-2xl bg-white dark:bg-[#1C1627] p-3.5 text-center shadow-[0_4px_16px_rgba(91,51,155,0.05)] dark:shadow-none">
            <p className="text-[11px] font-semibold text-[#C43B7B] dark:text-[#F4A9CC] mb-1">
              {t.endTime}
            </p>
            <p className="font-mono text-base sm:text-xl font-semibold text-[#221833] dark:text-[#F4EFFB] tabular-nums">
              {formatPreciseTime(endSec)}
            </p>
            <div className="mt-2 flex items-center justify-center gap-1.5">
              <button
                type="button"
                onClick={() => nudgeEnd(-0.5)}
                aria-label={`${t.endTime} -0.5s`}
                className="w-8 h-8 rounded-xl bg-[#FCE7F1] dark:bg-[#3A2234] text-[#C43B7B] dark:text-[#F4A9CC] flex items-center justify-center cursor-pointer active:scale-95"
              >
                <Minus className="w-3.5 h-3.5" />
              </button>
              <button
                type="button"
                onClick={() => nudgeEnd(0.5)}
                aria-label={`${t.endTime} +0.5s`}
                className="w-8 h-8 rounded-xl bg-[#FCE7F1] dark:bg-[#3A2234] text-[#C43B7B] dark:text-[#F4A9CC] flex items-center justify-center cursor-pointer active:scale-95"
              >
                <Plus className="w-3.5 h-3.5" />
              </button>
            </div>
          </div>
        </div>

        {/* Zoom / Play / Reset Controls */}
        <div className="pt-1">
          <AudioControls
            isPlaying={isPlaying}
            onTogglePlay={() => setIsPlaying((prev) => !prev)}
            onZoomOut={() => setZoomIndex((i) => Math.max(0, i - 1))}
            onZoomIn={() => setZoomIndex((i) => Math.min(ZOOM_STEPS.length - 1, i + 1))}
            onReset={handleReset}
            canZoomOut={zoomIndex > 0}
            canZoomIn={zoomIndex < ZOOM_STEPS.length - 1}
            playLabel={t.play}
            pauseLabel={t.pause}
            zoomInLabel={t.zoomIn}
            zoomOutLabel={t.zoomOut}
            resetLabel={t.resetSelection}
          />
        </div>

        {/* Range Validation Error (if invalid) */}
        {!isRangeValid && (
          <p className="text-xs font-semibold text-center text-[#B5284E] dark:text-[#F7A3BC]">
            {t.errorInvalidRange}
          </p>
        )}

        {/* Primary Cut Audio CTA */}
        <button
          type="button"
          disabled={!isRangeValid || isProcessing}
          onClick={() => {
            setIsPlaying(false);
            onCut(startSec, endSec);
          }}
          className="w-full min-h-[56px] rounded-2xl bg-gradient-to-r from-[#8B5FD6] to-[#E05697] hover:from-[#7A4EC6] hover:to-[#CF4888] disabled:opacity-55 disabled:pointer-events-none text-white font-bold text-base flex items-center justify-center gap-2.5 shadow-[0_10px_28px_rgba(139,95,214,0.3)] active:scale-[0.985] transition-all cursor-pointer"
        >
          <Scissors className="w-5 h-5" />
          <span>{isProcessing ? t.processingTrim : t.cutAudioAction}</span>
        </button>
      </div>
    </div>
  );
};
