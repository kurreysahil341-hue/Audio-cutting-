import React, { useEffect, useState } from 'react';
import { Play, Pause, Save, ArrowLeftRight } from 'lucide-react';
import type { AudioItem } from '../../types/audio';
import type { Language } from '../../theme/appTheme';
import { getTranslations } from '../../i18n/translations';
import { formatDuration, formatPreciseTime } from '../../utils/formatTime';
import { AppHeader } from '../../widgets/AppHeader';
import { ConfirmDialog } from '../../widgets/ConfirmDialog';

interface JoinPreviewScreenProps {
  lang: Language;
  clips: AudioItem[];
  isProcessing?: boolean;
  onJoinAndSave: (name: string) => void;
  onBack: () => void;
}

export const JoinPreviewScreen: React.FC<JoinPreviewScreenProps> = ({
  lang,
  clips,
  isProcessing = false,
  onJoinAndSave,
  onBack,
}) => {
  const t = getTranslations(lang);
  const totalDuration = Math.max(
    1,
    clips.reduce((sum, clip) => sum + clip.durationSec, 0)
  );
  const [isPlaying, setIsPlaying] = useState(false);
  const [elapsedSec, setElapsedSec] = useState(0);
  const [saveDialogOpen, setSaveDialogOpen] = useState(false);
  const [joinName, setJoinName] = useState<string>(t.joinedDefaultName);
  const audioRef = React.useRef<HTMLAudioElement | null>(null);

  // Determine which clip is currently active
  let runningTotal = 0;
  let activeClipIndex = 0;
  let activeOffset = 0;
  for (let i = 0; i < clips.length; i++) {
    const startOfClip = runningTotal;
    runningTotal += clips[i].durationSec;
    if (elapsedSec < runningTotal) {
      activeClipIndex = i;
      activeOffset = Math.max(0, elapsedSec - startOfClip);
      break;
    }
  }
  const activeClip = clips[activeClipIndex];

  useEffect(() => {
    if (!isPlaying) {
      if (audioRef.current) audioRef.current.pause();
      return;
    }

    if (activeClip?.isRealFile && activeClip.objectUrl) {
      if (!audioRef.current) audioRef.current = new Audio();
      const el = audioRef.current;
      if (el.src !== activeClip.objectUrl) {
        el.src = activeClip.objectUrl;
        el.currentTime = activeOffset;
      }
      el.play().catch(() => undefined);
    } else if (audioRef.current) {
      audioRef.current.pause();
    }
  }, [isPlaying, activeClipIndex, activeClip?.objectUrl, activeClip?.isRealFile]);

  useEffect(() => {
    if (!isPlaying) return;
    const timer = window.setInterval(() => {
      setElapsedSec((prev) => {
        const next = Number((prev + 0.1).toFixed(1));
        if (next >= totalDuration) {
          setIsPlaying(false);
          return 0;
        }
        return next;
      });
    }, 100);
    return () => window.clearInterval(timer);
  }, [isPlaying, totalDuration]);

  useEffect(() => {
    return () => {
      if (audioRef.current) {
        audioRef.current.pause();
        audioRef.current.src = '';
      }
    };
  }, []);

  const progressPct = Math.min(100, (elapsedSec / totalDuration) * 100);

  return (
    <div className="min-h-full animate-screen-in">
      <AppHeader
        title={t.joinPreviewTitle}
        subtitle={t.joinPreviewSubtitle}
        onBack={onBack}
      />

      <div className="w-full max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 pt-6 pb-28 md:pb-12 space-y-5">
        {/* Sequential Timeline Bar */}
        <div className="rounded-3xl bg-white dark:bg-[#1C1627] p-5 shadow-[0_8px_28px_rgba(91,51,155,0.08)] dark:shadow-none">
          <div className="flex items-center justify-between text-xs font-mono tabular-nums text-[#6D5F82] dark:text-[#A89BBD] mb-3">
            <span>{formatPreciseTime(elapsedSec)}</span>
            <span>{formatPreciseTime(totalDuration)}</span>
          </div>

          <div className="relative h-16 rounded-2xl overflow-hidden flex gap-1 bg-[#F3ECFB] dark:bg-[#14101D] p-1">
            {clips.map((clip, index) => {
              const widthPct = (clip.durationSec / totalDuration) * 100;
              const isPink = index % 2 === 1;
              const isActive = index === activeClipIndex && (isPlaying || elapsedSec > 0);
              return (
                <div
                  key={clip.id}
                  style={{ width: `${widthPct}%` }}
                  className={`h-full rounded-xl flex items-center justify-center text-xs font-bold transition-all min-w-[28px] ${
                    isPink
                      ? isActive
                        ? 'bg-[#E05697] text-white'
                        : 'bg-[#F7C7DE] dark:bg-[#49283D] text-[#7D1D4C] dark:text-[#F8C4DC]'
                      : isActive
                      ? 'bg-[#8B5FD6] text-white'
                      : 'bg-[#DACAF5] dark:bg-[#362853] text-[#4C2A87] dark:text-[#E2D4FA]'
                  }`}
                >
                  {String(index + 1).padStart(2, '0')}
                </div>
              );
            })}

            {/* Moving Playhead */}
            <div
              className="absolute top-0 bottom-0 w-[2.5px] bg-[#221833] dark:bg-white pointer-events-none"
              style={{ left: `${progressPct}%` }}
            />
          </div>

          {activeClip && (
            <div className="mt-4 flex items-center justify-between gap-3">
              <div className="min-w-0">
                <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD]">
                  {t.currentlyPlaying}
                </p>
                <p className="text-sm font-bold text-[#221833] dark:text-[#F4EFFB] truncate">
                  {String(activeClipIndex + 1).padStart(2, '0')}. {activeClip.name}
                </p>
              </div>
              <button
                type="button"
                onClick={() => setIsPlaying((p) => !p)}
                className="min-h-[48px] px-6 rounded-2xl bg-[#8B5FD6] hover:bg-[#7A4EC6] dark:bg-[#B798EE] text-white dark:text-[#181026] font-bold text-sm flex items-center gap-2 shrink-0 active:scale-95 transition-all cursor-pointer"
              >
                {isPlaying ? (
                  <>
                    <Pause className="w-4 h-4 fill-current" />
                    <span>{t.pause}</span>
                  </>
                ) : (
                  <>
                    <Play className="w-4 h-4 fill-current" />
                    <span>{t.play}</span>
                  </>
                )}
              </button>
            </div>
          )}
        </div>

        {/* Ordered clip sequence breakdown */}
        <div className="space-y-2.5">
          {clips.map((clip, idx) => {
            const active = idx === activeClipIndex && (isPlaying || elapsedSec > 0);
            return (
              <div
                key={clip.id}
                className={`rounded-2xl p-3.5 flex items-center justify-between gap-3 transition-colors ${
                  active
                    ? 'bg-[#EFE8FA] dark:bg-[#2E2444]'
                    : 'bg-white dark:bg-[#1C1627]'
                }`}
              >
                <div className="flex items-center gap-3 min-w-0">
                  <span className="w-8 h-8 rounded-xl bg-[#F3ECFB] dark:bg-[#2B2140] text-[#663BB0] dark:text-[#D5C1F4] font-mono text-xs font-bold flex items-center justify-center tabular-nums shrink-0">
                    {String(idx + 1).padStart(2, '0')}
                  </span>
                  <div className="min-w-0">
                    <p className="text-sm font-semibold text-[#221833] dark:text-[#F4EFFB] truncate">
                      {clip.name}
                    </p>
                    <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] tabular-nums">
                      {clip.format} · {formatDuration(clip.durationSec)}
                    </p>
                  </div>
                </div>
              </div>
            );
          })}
        </div>

        {/* Actions */}
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-2">
          <button
            type="button"
            onClick={onBack}
            className="min-h-[52px] px-5 rounded-2xl bg-white dark:bg-[#1C1627] text-[#3A2D52] dark:text-[#F4EFFB] font-semibold text-sm flex items-center justify-center gap-2 cursor-pointer"
          >
            <ArrowLeftRight className="w-4 h-4" />
            <span>{t.backToArrange}</span>
          </button>

          <button
            type="button"
            disabled={isProcessing}
            onClick={() => {
              setIsPlaying(false);
              setJoinName(t.joinedDefaultName);
              setSaveDialogOpen(true);
            }}
            className="min-h-[52px] px-5 rounded-2xl bg-gradient-to-r from-[#8B5FD6] to-[#E05697] disabled:opacity-60 text-white font-bold text-sm flex items-center justify-center gap-2 shadow-[0_8px_24px_rgba(139,95,214,0.28)] cursor-pointer"
          >
            <Save className="w-4 h-4" />
            <span>{isProcessing ? t.processingJoin : t.joinAndSaveBtn}</span>
          </button>
        </div>
      </div>

      <ConfirmDialog
        open={saveDialogOpen}
        title={t.joinedNameTitle}
        onClose={() => setSaveDialogOpen(false)}
        secondaryLabel={t.cancelBtn}
        primaryLabel={t.saveBtn}
        onPrimary={() => {
          onJoinAndSave(joinName.trim() || t.joinedDefaultName);
          setSaveDialogOpen(false);
        }}
      >
        <input
          type="text"
          value={joinName}
          onChange={(e) => setJoinName(e.target.value)}
          className="w-full h-12 px-4 rounded-2xl bg-[#F6F1FC] dark:bg-[#15111E] text-sm text-[#221833] dark:text-[#F4EFFB] focus:outline-none focus:ring-2 focus:ring-[#8B5FD6]"
          autoFocus
        />
      </ConfirmDialog>
    </div>
  );
};
