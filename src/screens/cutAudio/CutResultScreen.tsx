import React, { useEffect, useState } from 'react';
import {
  CheckCircle2,
  Play,
  Pause,
  Save,
  Scissors,
  BellRing,
  Home,
} from 'lucide-react';
import type { AudioItem } from '../../types/audio';
import type { Language } from '../../theme/appTheme';
import { getTranslations } from '../../i18n/translations';
import { formatDuration, formatPreciseTime } from '../../utils/formatTime';
import { AppHeader } from '../../widgets/AppHeader';
import { WaveformView } from '../../widgets/WaveformView';
import { ConfirmDialog } from '../../widgets/ConfirmDialog';

interface CutResultScreenProps {
  lang: Language;
  cutClip: AudioItem;
  isSaved: boolean;
  onSaveSeparately: (name: string) => void;
  onCutMore: () => void;
  onSetRingtone: () => void;
  onReturnHome: () => void;
  onBack: () => void;
}

export const CutResultScreen: React.FC<CutResultScreenProps> = ({
  lang,
  cutClip,
  isSaved,
  onSaveSeparately,
  onCutMore,
  onSetRingtone,
  onReturnHome,
  onBack,
}) => {
  const t = getTranslations(lang);
  const [isPlaying, setIsPlaying] = useState(false);
  const [playheadSec, setPlayheadSec] = useState(0);
  const [saveDialogOpen, setSaveDialogOpen] = useState(false);
  const [clipName, setClipName] = useState<string>(cutClip.name);
  const previewRef = React.useRef<HTMLAudioElement | null>(null);

  useEffect(() => {
    setClipName(cutClip.name);
    setPlayheadSec(0);
    setIsPlaying(false);
    if (previewRef.current) {
      previewRef.current.pause();
    }
  }, [cutClip.id, cutClip.name]);

  useEffect(() => {
    if (!isPlaying) {
      if (previewRef.current) previewRef.current.pause();
      return;
    }

    if (cutClip.isRealFile && cutClip.objectUrl) {
      if (!previewRef.current) previewRef.current = new Audio();
      const el = previewRef.current;
      if (el.src !== cutClip.objectUrl) {
        el.src = cutClip.objectUrl;
      }
      el.currentTime = 0;
      el.onended = () => {
        setIsPlaying(false);
        setPlayheadSec(0);
      };
      el.play().catch(() => undefined);
    }

    const timer = window.setInterval(() => {
      setPlayheadSec((prev) => {
        const next = Number((prev + 0.1).toFixed(1));
        if (next >= cutClip.durationSec) {
          setIsPlaying(false);
          return 0;
        }
        return next;
      });
    }, 100);
    return () => window.clearInterval(timer);
  }, [isPlaying, cutClip.durationSec, cutClip.isRealFile, cutClip.objectUrl]);

  useEffect(() => {
    return () => {
      if (previewRef.current) {
        previewRef.current.pause();
        previewRef.current.src = '';
      }
    };
  }, []);

  return (
    <div className="min-h-full animate-screen-in">
      <AppHeader
        title={t.cutResultTitle}
        subtitle={t.cutResultSubtitle}
        onBack={onBack}
      />

      <div className="w-full max-w-2xl mx-auto px-4 sm:px-6 lg:px-8 pt-6 pb-28 md:pb-12 space-y-5">
        {/* Success Summary Card */}
        <div className="rounded-3xl bg-gradient-to-br from-[#F1EAFC] to-[#FCEBF3] dark:from-[#261D38] dark:to-[#321E30] p-6 text-center shadow-[0_8px_28px_rgba(139,95,214,0.1)] dark:shadow-none">
          <div className="w-15 h-15 rounded-2xl bg-white dark:bg-[#1C1627] text-[#8B5FD6] dark:text-[#C8B0EE] flex items-center justify-center mx-auto mb-3.5 shadow-sm">
            <CheckCircle2 className="w-8 h-8" />
          </div>
          <h2 className="text-xl font-extrabold text-[#221833] dark:text-[#F4EFFB]">
            {cutClip.name}
          </h2>
          <p className="mt-1.5 text-sm text-[#66587A] dark:text-[#C2B6D6] tabular-nums">
            <span>{cutClip.format}</span>
            <span className="mx-2">·</span>
            <span>{formatDuration(cutClip.durationSec)}</span>
            <span className="mx-2">·</span>
            <span>{cutClip.sizeLabel}</span>
          </p>
          <p className="mt-2 text-xs text-[#6D5F82] dark:text-[#B8ABC9]">
            {t.originalSafeNote}
          </p>
          {isSaved && (
            <p className="mt-2 text-xs font-semibold text-[#C43B7B] dark:text-[#F4A9CC]">
              {t.alreadySavedLabel}
            </p>
          )}
        </div>

        {/* Waveform Mini Preview */}
        <div className="space-y-3">
          <WaveformView
            waveform={cutClip.waveform}
            durationSec={cutClip.durationSec}
            playheadSec={playheadSec}
            heightClass="h-32 sm:h-36"
          />
          <div className="flex items-center justify-between gap-3 flex-wrap">
            <span className="font-mono text-xs text-[#6D5F82] dark:text-[#A89BBD] tabular-nums">
              {formatPreciseTime(playheadSec)} / {formatPreciseTime(cutClip.durationSec)}
            </span>
            <div className="flex items-center gap-2">
              {cutClip.isRealFile && cutClip.objectUrl && (
                <a
                  href={cutClip.objectUrl}
                  download={`${cutClip.name}.${cutClip.format.toLowerCase()}`}
                  className="min-h-[46px] px-4 rounded-2xl bg-[#FCE7F1] dark:bg-[#3A2234] text-[#BE3373] dark:text-[#F4A9CC] text-xs font-bold flex items-center gap-1.5 whitespace-nowrap"
                >
                  <span>{t.downloadFileBtn}</span>
                </a>
              )}
              <button
                type="button"
                onClick={() => setIsPlaying((p) => !p)}
                className="min-h-[46px] px-6 rounded-2xl bg-[#8B5FD6] hover:bg-[#7A4EC6] dark:bg-[#B798EE] text-white dark:text-[#181026] text-sm font-bold flex items-center gap-2 active:scale-95 transition-all cursor-pointer"
              >
                {isPlaying ? (
                  <>
                    <Pause className="w-4 h-4 fill-current" />
                    <span>{t.pause}</span>
                  </>
                ) : (
                  <>
                    <Play className="w-4 h-4 fill-current" />
                    <span>{t.previewCutAudio}</span>
                  </>
                )}
              </button>
            </div>
          </div>
        </div>

        {/* Primary Action Buttons */}
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-2">
          <button
            type="button"
            onClick={() => setSaveDialogOpen(true)}
            className="min-h-[54px] px-5 rounded-2xl bg-[#8B5FD6] hover:bg-[#7A4EC6] dark:bg-[#B798EE] dark:hover:bg-[#C6ABF3] text-white dark:text-[#181026] font-bold text-sm flex items-center justify-center gap-2 shadow-[0_8px_22px_rgba(139,95,214,0.28)] active:scale-[0.98] transition-all cursor-pointer"
          >
            <Save className="w-5 h-5" />
            <span>{t.saveSeparately}</span>
          </button>

          <button
            type="button"
            onClick={onSetRingtone}
            className="min-h-[54px] px-5 rounded-2xl bg-[#E05697] hover:bg-[#CE4686] dark:bg-[#EC7DB2] dark:hover:bg-[#F296C2] text-white dark:text-[#230E1A] font-bold text-sm flex items-center justify-center gap-2 shadow-[0_8px_22px_rgba(224,86,151,0.24)] active:scale-[0.98] transition-all cursor-pointer"
          >
            <BellRing className="w-5 h-5" />
            <span>{t.setAsRingtoneBtn}</span>
          </button>

          <button
            type="button"
            onClick={onCutMore}
            className="min-h-[52px] px-5 rounded-2xl bg-white dark:bg-[#1C1627] hover:bg-[#EFE8FA] dark:hover:bg-[#28203A] text-[#3A2D52] dark:text-[#F4EFFB] font-semibold text-sm flex items-center justify-center gap-2 shadow-[0_4px_16px_rgba(91,51,155,0.06)] dark:shadow-none active:scale-[0.98] transition-all cursor-pointer"
          >
            <Scissors className="w-4 h-4" />
            <span>{t.cutMore}</span>
          </button>

          <button
            type="button"
            onClick={onReturnHome}
            className="min-h-[52px] px-5 rounded-2xl bg-white dark:bg-[#1C1627] hover:bg-[#FCE7F1] dark:hover:bg-[#311F30] text-[#3A2D52] dark:text-[#F4EFFB] font-semibold text-sm flex items-center justify-center gap-2 shadow-[0_4px_16px_rgba(91,51,155,0.06)] dark:shadow-none active:scale-[0.98] transition-all cursor-pointer"
          >
            <Home className="w-4 h-4" />
            <span>{t.returnHome}</span>
          </button>
        </div>
      </div>

      {/* Save Separately Name Dialog */}
      <ConfirmDialog
        open={saveDialogOpen}
        title={t.saveNameTitle}
        onClose={() => setSaveDialogOpen(false)}
        secondaryLabel={t.cancelBtn}
        primaryLabel={t.saveBtn}
        onPrimary={() => {
          const trimmed = clipName.trim();
          onSaveSeparately(trimmed || cutClip.name);
          setSaveDialogOpen(false);
        }}
      >
        <input
          type="text"
          value={clipName}
          onChange={(e) => setClipName(e.target.value)}
          placeholder={t.saveNamePlaceholder}
          className="w-full h-12 px-4 rounded-2xl bg-[#F6F1FC] dark:bg-[#15111E] text-sm text-[#221833] dark:text-[#F4EFFB] focus:outline-none focus:ring-2 focus:ring-[#8B5FD6]"
          autoFocus
        />
      </ConfirmDialog>
    </div>
  );
};
