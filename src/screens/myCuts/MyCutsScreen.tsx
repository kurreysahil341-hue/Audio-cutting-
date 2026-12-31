import React, { useState } from 'react';
import {
  Pencil,
  Trash2,
  FolderOpen,
  Scissors,
  Layers,
  CheckSquare,
  Square,
} from 'lucide-react';
import type { AudioItem } from '../../types/audio';
import type { Language } from '../../theme/appTheme';
import { getTranslations } from '../../i18n/translations';
import { AppHeader } from '../../widgets/AppHeader';
import { AudioCard } from '../../widgets/AudioCard';
import { ConfirmDialog } from '../../widgets/ConfirmDialog';

interface MyCutsScreenProps {
  lang: Language;
  clips: AudioItem[];
  selectedIds: string[];
  playingId: string | null;
  onTogglePlay: (audio: AudioItem) => void;
  onToggleSelect: (id: string) => void;
  onSelectAll: () => void;
  onClearSelection: () => void;
  onRename: (id: string, newName: string) => void;
  onDelete: (id: string) => void;
  onJoinSelected: () => void;
  onGoCutAudio: () => void;
  onBack: () => void;
}

export const MyCutsScreen: React.FC<MyCutsScreenProps> = ({
  lang,
  clips,
  selectedIds,
  playingId,
  onTogglePlay,
  onToggleSelect,
  onSelectAll,
  onClearSelection,
  onRename,
  onDelete,
  onJoinSelected,
  onGoCutAudio,
  onBack,
}) => {
  const t = getTranslations(lang);
  const [renameTarget, setRenameTarget] = useState<AudioItem | null>(null);
  const [renameValue, setRenameValue] = useState('');
  const [deleteTarget, setDeleteTarget] = useState<AudioItem | null>(null);

  const allSelected = clips.length > 0 && selectedIds.length === clips.length;

  return (
    <div className="min-h-full animate-screen-in">
      <AppHeader
        title={t.myCutsTitle}
        subtitle={`${clips.length} ${t.clipsCount}`}
        onBack={onBack}
      />

      <div className="w-full max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 pt-5 pb-32 md:pb-12">
        {clips.length === 0 ? (
          /* Empty State */
          <div className="rounded-3xl bg-white dark:bg-[#1C1627] p-10 text-center shadow-[0_6px_24px_rgba(91,51,155,0.06)] dark:shadow-none mt-4">
            <div className="w-16 h-16 rounded-3xl bg-[#FCE7F1] dark:bg-[#3A2234] text-[#C43B7B] dark:text-[#F4A9CC] flex items-center justify-center mx-auto mb-4">
              <FolderOpen className="w-8 h-8" />
            </div>
            <h2 className="text-lg font-bold text-[#221833] dark:text-[#F4EFFB]">
              {t.emptyCutsTitle}
            </h2>
            <p className="mt-1.5 text-sm text-[#6D5F82] dark:text-[#A89BBD] max-w-xs mx-auto">
              {t.emptyCutsDesc}
            </p>
            <button
              type="button"
              onClick={onGoCutAudio}
              className="mt-6 min-h-[50px] px-7 rounded-2xl bg-[#8B5FD6] hover:bg-[#7A4EC6] dark:bg-[#B798EE] text-white dark:text-[#181026] font-bold text-sm inline-flex items-center gap-2 shadow-[0_8px_22px_rgba(139,95,214,0.28)] cursor-pointer active:scale-95 transition-all"
            >
              <Scissors className="w-4 h-4" />
              <span>{t.startCuttingBtn}</span>
            </button>
          </div>
        ) : (
          <>
            {/* Multi-select toolbar */}
            <div className="flex flex-wrap items-center justify-between gap-2.5 mb-4 p-3 rounded-2xl bg-white dark:bg-[#1C1627] shadow-[0_4px_16px_rgba(91,51,155,0.05)] dark:shadow-none">
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={allSelected ? onClearSelection : onSelectAll}
                  className="min-h-[40px] px-3.5 rounded-xl bg-[#F3ECFB] hover:bg-[#E7DBF8] dark:bg-[#2A213C] dark:hover:bg-[#34294A] text-[#5B339B] dark:text-[#D5C1F4] text-xs font-semibold flex items-center gap-1.5 cursor-pointer whitespace-nowrap"
                >
                  {allSelected ? (
                    <Square className="w-4 h-4" />
                  ) : (
                    <CheckSquare className="w-4 h-4" />
                  )}
                  <span>{allSelected ? t.clearSelection : t.selectAll}</span>
                </button>

                {selectedIds.length > 0 && !allSelected && (
                  <button
                    type="button"
                    onClick={onClearSelection}
                    className="min-h-[40px] px-3 rounded-xl text-[#6D5F82] dark:text-[#A89BBD] hover:bg-[#F6F1FC] dark:hover:bg-[#261E34] text-xs font-semibold cursor-pointer whitespace-nowrap"
                  >
                    {t.clearSelection}
                  </button>
                )}
              </div>

              <div className="flex items-center gap-2.5">
                {selectedIds.length > 0 && (
                  <span className="text-xs font-semibold text-[#6D5F82] dark:text-[#B8ABC9] tabular-nums">
                    {selectedIds.length} {t.selectedLabel}
                  </span>
                )}
                {selectedIds.length >= 2 && (
                  <button
                    type="button"
                    onClick={onJoinSelected}
                    className="min-h-[40px] px-4 rounded-xl bg-[#E05697] hover:bg-[#CC4685] dark:bg-[#EC7DB2] text-white dark:text-[#230E1A] text-xs font-bold flex items-center gap-1.5 cursor-pointer whitespace-nowrap active:scale-95 transition-all"
                  >
                    <Layers className="w-3.5 h-3.5" />
                    <span>{t.joinSelected}</span>
                  </button>
                )}
              </div>
            </div>

            {/* Clip List */}
            <div className="space-y-3">
              {clips.map((clip, idx) => (
                <AudioCard
                  key={clip.id}
                  audio={clip}
                  accent={idx % 2 === 1 ? 'pink' : 'purple'}
                  selectable
                  selected={selectedIds.includes(clip.id)}
                  onToggleSelect={() => onToggleSelect(clip.id)}
                  isPlaying={playingId === clip.id}
                  onTogglePlay={() => onTogglePlay(clip)}
                  trailing={
                    <div className="flex items-center gap-1">
                      <button
                        type="button"
                        onClick={() => {
                          setRenameTarget(clip);
                          setRenameValue(clip.name);
                        }}
                        aria-label={`${t.rename} ${clip.name}`}
                        className="min-w-[40px] min-h-[40px] rounded-xl text-[#6D5F82] dark:text-[#B4A7C9] hover:bg-[#EFE8FA] hover:text-[#663BB0] dark:hover:bg-[#2C2242] dark:hover:text-[#D5C1F4] flex items-center justify-center transition-colors cursor-pointer"
                      >
                        <Pencil className="w-4 h-4" />
                      </button>
                      <button
                        type="button"
                        onClick={() => setDeleteTarget(clip)}
                        aria-label={`${t.delete} ${clip.name}`}
                        className="min-w-[40px] min-h-[40px] rounded-xl text-[#8A6D7E] dark:text-[#C9A6BA] hover:bg-[#FCE7F1] hover:text-[#BE3373] dark:hover:bg-[#3A2234] dark:hover:text-[#F4A9CC] flex items-center justify-center transition-colors cursor-pointer"
                      >
                        <Trash2 className="w-4 h-4" />
                      </button>
                    </div>
                  }
                />
              ))}
            </div>
          </>
        )}
      </div>

      {/* Rename Dialog */}
      <ConfirmDialog
        open={Boolean(renameTarget)}
        title={t.renameTitle}
        onClose={() => setRenameTarget(null)}
        secondaryLabel={t.cancelBtn}
        primaryLabel={t.saveBtn}
        onPrimary={() => {
          if (renameTarget && renameValue.trim()) {
            onRename(renameTarget.id, renameValue.trim());
          }
          setRenameTarget(null);
        }}
      >
        <input
          type="text"
          value={renameValue}
          onChange={(e) => setRenameValue(e.target.value)}
          className="w-full h-12 px-4 rounded-2xl bg-[#F6F1FC] dark:bg-[#15111E] text-sm text-[#221833] dark:text-[#F4EFFB] focus:outline-none focus:ring-2 focus:ring-[#8B5FD6]"
          autoFocus
        />
      </ConfirmDialog>

      {/* Delete Confirmation Dialog */}
      <ConfirmDialog
        open={Boolean(deleteTarget)}
        title={t.deleteConfirmTitle}
        description={
          deleteTarget
            ? `${t.deleteConfirmMessage} (${deleteTarget.name})`
            : t.deleteConfirmMessage
        }
        onClose={() => setDeleteTarget(null)}
        secondaryLabel={t.cancelBtn}
        primaryLabel={t.delete}
        primaryTone="danger"
        onPrimary={() => {
          if (deleteTarget) onDelete(deleteTarget.id);
          setDeleteTarget(null);
        }}
      />
    </div>
  );
};
