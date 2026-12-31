import React, { useState } from 'react';
import {
  ArrowUp,
  ArrowDown,
  Trash2,
  Plus,
  Play,
  Layers,
  Check,
  Save,
} from 'lucide-react';
import type { AudioItem } from '../../types/audio';
import type { Language } from '../../theme/appTheme';
import { getTranslations } from '../../i18n/translations';
import { formatDuration } from '../../utils/formatTime';
import { AppHeader } from '../../widgets/AppHeader';
import { AudioCard } from '../../widgets/AudioCard';
import { ConfirmDialog } from '../../widgets/ConfirmDialog';

interface JoinCutsScreenProps {
  lang: Language;
  availableClips: AudioItem[];
  orderedIds: string[];
  playingId: string | null;
  isProcessing?: boolean;
  onTogglePlay: (audio: AudioItem) => void;
  onMoveClip: (index: number, direction: 'up' | 'down') => void;
  onReorderClip: (fromIndex: number, toIndex: number) => void;
  onRemoveClip: (id: string) => void;
  onToggleClipInJoin: (id: string) => void;
  onPreviewCombined: () => void;
  onJoinAndSave: (name: string) => void;
  onNotifyError: (message: string) => void;
  onBack: () => void;
}

export const JoinCutsScreen: React.FC<JoinCutsScreenProps> = ({
  lang,
  availableClips,
  orderedIds,
  playingId,
  isProcessing = false,
  onTogglePlay,
  onMoveClip,
  onReorderClip,
  onRemoveClip,
  onToggleClipInJoin,
  onPreviewCombined,
  onJoinAndSave,
  onNotifyError,
  onBack,
}) => {
  const t = getTranslations(lang);
  const [pickerOpen, setPickerOpen] = useState(false);
  const [saveDialogOpen, setSaveDialogOpen] = useState(false);
  const [joinName, setJoinName] = useState<string>(t.joinedDefaultName);
  const [dragIndex, setDragIndex] = useState<number | null>(null);

  const orderedClips = orderedIds
    .map((id) => availableClips.find((clip) => clip.id === id))
    .filter((clip): clip is AudioItem => Boolean(clip));

  const totalDuration = orderedClips.reduce((sum, clip) => sum + clip.durationSec, 0);

  const handleOpenPreview = () => {
    if (orderedClips.length < 2) {
      onNotifyError(t.joinNeedTwoError);
      return;
    }
    onPreviewCombined();
  };

  const handleOpenSave = () => {
    if (orderedClips.length < 2) {
      onNotifyError(t.joinNeedTwoError);
      return;
    }
    setJoinName(t.joinedDefaultName);
    setSaveDialogOpen(true);
  };

  return (
    <div className="min-h-full animate-screen-in">
      <AppHeader
        title={t.joinCutsTitle}
        subtitle={t.joinCutsSubtitle}
        onBack={onBack}
        rightAction={
          <button
            type="button"
            onClick={() => setPickerOpen(true)}
            className="min-h-[40px] px-3.5 rounded-xl bg-[#EFE8FA] dark:bg-[#2B2140] text-[#5B339B] dark:text-[#D5C1F4] text-xs font-bold flex items-center gap-1.5 cursor-pointer whitespace-nowrap"
          >
            <Plus className="w-4 h-4" />
            <span>{t.addMoreClips}</span>
          </button>
        }
      />

      <div className="w-full max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 pt-5 pb-36 md:pb-14 space-y-5">
        {orderedClips.length === 0 ? (
          <div className="rounded-3xl bg-white dark:bg-[#1C1627] p-10 text-center shadow-[0_6px_22px_rgba(91,51,155,0.06)] dark:shadow-none">
            <div className="w-16 h-16 rounded-3xl bg-[#EFE8FA] dark:bg-[#2C2242] text-[#7244BE] dark:text-[#C8B0EE] flex items-center justify-center mx-auto mb-4">
              <Layers className="w-8 h-8" />
            </div>
            <h2 className="text-lg font-bold text-[#221833] dark:text-[#F4EFFB]">
              {t.joinEmptyTitle}
            </h2>
            <p className="mt-1.5 text-sm text-[#6D5F82] dark:text-[#A89BBD] max-w-xs mx-auto">
              {t.joinEmptyDesc}
            </p>
            <button
              type="button"
              onClick={() => setPickerOpen(true)}
              className="mt-6 min-h-[50px] px-7 rounded-2xl bg-[#8B5FD6] hover:bg-[#7A4EC6] dark:bg-[#B798EE] text-white dark:text-[#181026] font-bold text-sm inline-flex items-center gap-2 cursor-pointer"
            >
              <Plus className="w-4 h-4" />
              <span>{t.pickClipsBtn}</span>
            </button>
          </div>
        ) : (
          <>
            {/* Order List with Drag & Drop + Move Up/Down */}
            <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] px-1">
              {t.dragHint}
            </p>
            <div className="space-y-3">
              {orderedClips.map((clip, index) => (
                <div
                  key={clip.id}
                  draggable
                  onDragStart={() => setDragIndex(index)}
                  onDragOver={(e) => e.preventDefault()}
                  onDrop={() => {
                    if (dragIndex !== null && dragIndex !== index) {
                      onReorderClip(dragIndex, index);
                    }
                    setDragIndex(null);
                  }}
                  onDragEnd={() => setDragIndex(null)}
                  className={`relative rounded-2xl transition-opacity cursor-grab active:cursor-grabbing ${
                    dragIndex === index ? 'opacity-60' : 'opacity-100'
                  }`}
                >
                  <AudioCard
                    audio={clip}
                    accent={index % 2 === 1 ? 'pink' : 'purple'}
                    leadingBadge={String(index + 1).padStart(2, '0')}
                    isPlaying={playingId === clip.id}
                    onTogglePlay={() => onTogglePlay(clip)}
                    trailing={
                      <div className="flex items-center gap-0.5 sm:gap-1">
                        <button
                          type="button"
                          onClick={() => onMoveClip(index, 'up')}
                          disabled={index === 0}
                          aria-label={t.moveUp}
                          className="min-w-[38px] min-h-[38px] rounded-xl text-[#5B339B] dark:text-[#D5C1F4] hover:bg-[#EFE8FA] dark:hover:bg-[#2C2242] disabled:opacity-30 disabled:pointer-events-none flex items-center justify-center cursor-pointer"
                        >
                          <ArrowUp className="w-4 h-4" />
                        </button>
                        <button
                          type="button"
                          onClick={() => onMoveClip(index, 'down')}
                          disabled={index === orderedClips.length - 1}
                          aria-label={t.moveDown}
                          className="min-w-[38px] min-h-[38px] rounded-xl text-[#5B339B] dark:text-[#D5C1F4] hover:bg-[#EFE8FA] dark:hover:bg-[#2C2242] disabled:opacity-30 disabled:pointer-events-none flex items-center justify-center cursor-pointer"
                        >
                          <ArrowDown className="w-4 h-4" />
                        </button>
                        <button
                          type="button"
                          onClick={() => onRemoveClip(clip.id)}
                          aria-label={t.removeClip}
                          className="min-w-[38px] min-h-[38px] rounded-xl text-[#BE3373] dark:text-[#F4A9CC] hover:bg-[#FCE7F1] dark:hover:bg-[#3A2234] flex items-center justify-center cursor-pointer"
                        >
                          <Trash2 className="w-4 h-4" />
                        </button>
                      </div>
                    }
                  />
                </div>
              ))}
            </div>

            {/* Total Combined Duration Summary */}
            <div className="rounded-3xl bg-gradient-to-r from-[#F1EAFC] to-[#FCEBF3] dark:from-[#261D38] dark:to-[#321E30] p-5 flex items-center justify-between gap-4">
              <div>
                <p className="text-xs font-semibold text-[#66587A] dark:text-[#C2B6D6]">
                  {t.totalCombinedDuration}
                </p>
                <p className="mt-1 text-xs text-[#7C6D92] dark:text-[#A89BBD] tabular-nums">
                  {orderedClips.length} {t.clipsCount}
                </p>
              </div>
              <p className="font-mono text-2xl sm:text-3xl font-bold text-[#221833] dark:text-white tabular-nums">
                {formatDuration(totalDuration)}
              </p>
            </div>

            {/* Bottom Actions */}
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-1">
              <button
                type="button"
                onClick={handleOpenPreview}
                className="min-h-[54px] px-5 rounded-2xl bg-white dark:bg-[#1C1627] hover:bg-[#EFE8FA] dark:hover:bg-[#2A213C] text-[#5B339B] dark:text-[#D5C1F4] font-bold text-sm flex items-center justify-center gap-2 shadow-[0_6px_20px_rgba(91,51,155,0.08)] dark:shadow-none active:scale-[0.98] transition-all cursor-pointer"
              >
                <Play className="w-4 h-4 fill-current" />
                <span>{t.previewCombinedBtn}</span>
              </button>

              <button
                type="button"
                disabled={isProcessing}
                onClick={handleOpenSave}
                className="min-h-[54px] px-5 rounded-2xl bg-gradient-to-r from-[#8B5FD6] to-[#E05697] hover:from-[#7A4EC6] hover:to-[#CF4888] disabled:opacity-60 text-white font-bold text-sm flex items-center justify-center gap-2 shadow-[0_10px_26px_rgba(139,95,214,0.28)] active:scale-[0.98] transition-all cursor-pointer"
              >
                <Save className="w-4 h-4" />
                <span>{isProcessing ? t.processingJoin : t.joinAndSaveBtn}</span>
              </button>
            </div>
          </>
        )}
      </div>

      {/* Pick Clips Dialog */}
      <ConfirmDialog
        open={pickerOpen}
        title={t.pickClipsTitle}
        onClose={() => setPickerOpen(false)}
        primaryLabel={t.doneBtn}
        onPrimary={() => setPickerOpen(false)}
      >
        <div className="max-h-72 overflow-y-auto space-y-2 pr-1">
          {availableClips.map((clip) => {
            const included = orderedIds.includes(clip.id);
            return (
              <button
                key={clip.id}
                type="button"
                onClick={() => onToggleClipInJoin(clip.id)}
                className={`w-full rounded-2xl p-3 flex items-center justify-between gap-3 text-left transition-colors cursor-pointer ${
                  included
                    ? 'bg-[#EFE8FA] dark:bg-[#2F2445] text-[#221833] dark:text-[#F4EFFB]'
                    : 'bg-[#F8F5FC] dark:bg-[#16121E] text-[#3A2D52] dark:text-[#C8BBD9]'
                }`}
              >
                <div className="min-w-0">
                  <p className="text-sm font-semibold truncate">{clip.name}</p>
                  <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] tabular-nums">
                    {clip.format} · {formatDuration(clip.durationSec)}
                  </p>
                </div>
                <span
                  className={`w-6 h-6 rounded-lg flex items-center justify-center shrink-0 ${
                    included
                      ? 'bg-[#8B5FD6] dark:bg-[#B798EE] text-white dark:text-[#181026]'
                      : 'border-2 border-[#CBBCE2] dark:border-[#4A3D63]'
                  }`}
                >
                  {included && <Check className="w-4 h-4 stroke-[3]" />}
                </span>
              </button>
            );
          })}
        </div>
      </ConfirmDialog>

      {/* Join & Save Name Dialog */}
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
