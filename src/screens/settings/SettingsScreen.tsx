import React, { useState } from 'react';
import {
  Languages,
  Sun,
  Moon,
  FolderClosed,
  Info,
  ShieldCheck,
  ChevronRight,
  Check,
} from 'lucide-react';
import {
  SAVE_LOCATIONS,
  type Language,
  type ThemeMode,
} from '../../theme/appTheme';
import type { PermissionStatus } from '../../types/audio';
import { getTranslations } from '../../i18n/translations';
import { AppHeader } from '../../widgets/AppHeader';
import { ConfirmDialog } from '../../widgets/ConfirmDialog';

interface SettingsScreenProps {
  lang: Language;
  theme: ThemeMode;
  saveLocationId: string;
  permissionStatus: PermissionStatus;
  onChangeLanguage: (lang: Language) => void;
  onChangeTheme: (theme: ThemeMode) => void;
  onChangeSaveLocation: (id: string) => void;
  onOpenPermissions: () => void;
  onBack: () => void;
}

export const SettingsScreen: React.FC<SettingsScreenProps> = ({
  lang,
  theme,
  saveLocationId,
  permissionStatus,
  onChangeLanguage,
  onChangeTheme,
  onChangeSaveLocation,
  onOpenPermissions,
  onBack,
}) => {
  const t = getTranslations(lang);
  const [infoModal, setInfoModal] = useState<'about' | 'privacy' | 'location' | null>(null);

  const currentLocation =
    SAVE_LOCATIONS.find((loc) => loc.id === saveLocationId) ?? SAVE_LOCATIONS[0];

  return (
    <div className="min-h-full animate-screen-in">
      <AppHeader title={t.settingsTitle} onBack={onBack} />

      <div className="w-full max-w-2xl mx-auto px-4 sm:px-6 lg:px-8 pt-5 pb-28 md:pb-12 space-y-6">
        {/* Language & Theme */}
        <section className="space-y-3">
          <h2 className="text-xs font-bold text-[#6D5F82] dark:text-[#A89BBD] px-1">
            {t.settingsAppearanceSection}
          </h2>

          {/* Language Card */}
          <div className="rounded-3xl bg-white dark:bg-[#1C1627] p-4 sm:p-5 shadow-[0_6px_20px_rgba(91,51,155,0.06)] dark:shadow-none">
            <div className="flex items-start gap-3.5 mb-3.5">
              <div className="w-11 h-11 rounded-2xl bg-[#EFE8FA] dark:bg-[#2C2242] text-[#6E42BA] dark:text-[#C8B0EE] flex items-center justify-center shrink-0">
                <Languages className="w-5 h-5" />
              </div>
              <div className="min-w-0">
                <p className="text-[15px] font-bold text-[#221833] dark:text-[#F4EFFB]">
                  {t.languageLabel}
                </p>
                <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] mt-0.5">
                  {t.languageDesc}
                </p>
              </div>
            </div>

            <div className="grid grid-cols-2 gap-1.5 p-1.5 rounded-2xl bg-[#F4EFFB] dark:bg-[#14101D]">
              <button
                type="button"
                onClick={() => onChangeLanguage('hi')}
                className={`min-h-[44px] rounded-xl text-sm font-bold transition-all cursor-pointer ${
                  lang === 'hi'
                    ? 'bg-[#8B5FD6] dark:bg-[#B798EE] text-white dark:text-[#181026] shadow-sm'
                    : 'text-[#5D5072] dark:text-[#A89BBD] hover:text-[#221833] dark:hover:text-white'
                }`}
              >
                {t.hindiOption}
              </button>
              <button
                type="button"
                onClick={() => onChangeLanguage('en')}
                className={`min-h-[44px] rounded-xl text-sm font-bold transition-all cursor-pointer ${
                  lang === 'en'
                    ? 'bg-[#8B5FD6] dark:bg-[#B798EE] text-white dark:text-[#181026] shadow-sm'
                    : 'text-[#5D5072] dark:text-[#A89BBD] hover:text-[#221833] dark:hover:text-white'
                }`}
              >
                {t.englishOption}
              </button>
            </div>
          </div>

          {/* Theme Card */}
          <div className="rounded-3xl bg-white dark:bg-[#1C1627] p-4 sm:p-5 shadow-[0_6px_20px_rgba(91,51,155,0.06)] dark:shadow-none">
            <div className="flex items-start gap-3.5 mb-3.5">
              <div className="w-11 h-11 rounded-2xl bg-[#FCE7F1] dark:bg-[#3A2234] text-[#C43B7B] dark:text-[#F4A9CC] flex items-center justify-center shrink-0">
                {theme === 'light' ? (
                  <Sun className="w-5 h-5" />
                ) : (
                  <Moon className="w-5 h-5" />
                )}
              </div>
              <div className="min-w-0">
                <p className="text-[15px] font-bold text-[#221833] dark:text-[#F4EFFB]">
                  {t.themeLabel}
                </p>
                <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] mt-0.5">
                  {t.themeDesc}
                </p>
              </div>
            </div>

            <div className="grid grid-cols-2 gap-1.5 p-1.5 rounded-2xl bg-[#FBF0F5] dark:bg-[#14101D]">
              <button
                type="button"
                onClick={() => onChangeTheme('light')}
                className={`min-h-[44px] rounded-xl text-sm font-bold flex items-center justify-center gap-2 transition-all cursor-pointer ${
                  theme === 'light'
                    ? 'bg-[#E05697] text-white shadow-sm'
                    : 'text-[#6D5F82] dark:text-[#A89BBD] hover:text-[#221833] dark:hover:text-white'
                }`}
              >
                <Sun className="w-4 h-4" />
                <span>{t.lightMode}</span>
              </button>
              <button
                type="button"
                onClick={() => onChangeTheme('dark')}
                className={`min-h-[44px] rounded-xl text-sm font-bold flex items-center justify-center gap-2 transition-all cursor-pointer ${
                  theme === 'dark'
                    ? 'bg-[#EC7DB2] text-[#230E1A] shadow-sm'
                    : 'text-[#6D5F82] dark:text-[#A89BBD] hover:text-[#221833] dark:hover:text-white'
                }`}
              >
                <Moon className="w-4 h-4" />
                <span>{t.darkMode}</span>
              </button>
            </div>
          </div>
        </section>

        {/* Storage */}
        <section className="space-y-3">
          <h2 className="text-xs font-bold text-[#6D5F82] dark:text-[#A89BBD] px-1">
            {t.settingsStorageSection}
          </h2>
          <div className="rounded-3xl bg-white dark:bg-[#1C1627] overflow-hidden shadow-[0_6px_20px_rgba(91,51,155,0.06)] dark:shadow-none divide-y divide-[#F0EAF8] dark:divide-[#2A223A]">
            <button
              type="button"
              onClick={() => setInfoModal('location')}
              className="w-full hover:bg-[#FAF6FE] dark:hover:bg-[#241D32] p-4 sm:p-5 flex items-center gap-3.5 text-left transition-colors cursor-pointer"
            >
              <div className="w-11 h-11 rounded-2xl bg-[#EFE8FA] dark:bg-[#2C2242] text-[#6E42BA] dark:text-[#C8B0EE] flex items-center justify-center shrink-0">
                <FolderClosed className="w-5 h-5" />
              </div>
              <div className="min-w-0 flex-1">
                <p className="text-[15px] font-bold text-[#221833] dark:text-[#F4EFFB]">
                  {t.saveLocationLabel}
                </p>
                <p className="text-xs font-mono text-[#6D5F82] dark:text-[#A89BBD] mt-0.5 truncate">
                  {currentLocation.path}
                </p>
              </div>
              <ChevronRight className="w-5 h-5 text-[#8E7FA6] shrink-0" />
            </button>

            <button
              type="button"
              onClick={onOpenPermissions}
              className="w-full hover:bg-[#FAF6FE] dark:hover:bg-[#241D32] p-4 sm:p-5 flex items-center gap-3.5 text-left transition-colors cursor-pointer"
            >
              <div className="w-11 h-11 rounded-2xl bg-[#FCE7F1] dark:bg-[#3A2234] text-[#C43B7B] dark:text-[#F4A9CC] flex items-center justify-center shrink-0">
                <ShieldCheck className="w-5 h-5" />
              </div>
              <div className="min-w-0 flex-1">
                <p className="text-[15px] font-bold text-[#221833] dark:text-[#F4EFFB]">
                  {t.permissionRowLabel}
                </p>
                <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] mt-0.5">
                  {permissionStatus === 'granted'
                    ? t.permissionStatusGranted
                    : permissionStatus === 'denied' || permissionStatus === 'permanently_denied'
                    ? t.permissionStatusDenied
                    : t.permissionStatusUnknown}
                </p>
              </div>
              <ChevronRight className="w-5 h-5 text-[#8E7FA6] shrink-0" />
            </button>
          </div>
          <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] px-1 leading-relaxed">
            {t.safeFolderNotice}
          </p>
        </section>

        {/* Information */}
        <section className="space-y-3">
          <h2 className="text-xs font-bold text-[#6D5F82] dark:text-[#A89BBD] px-1">
            {t.settingsInfoSection}
          </h2>

          <div className="rounded-3xl bg-white dark:bg-[#1C1627] overflow-hidden shadow-[0_6px_20px_rgba(91,51,155,0.06)] dark:shadow-none divide-y divide-[#F0EAF8] dark:divide-[#2A223A]">
            <button
              type="button"
              onClick={() => setInfoModal('about')}
              className="w-full p-4 sm:p-5 flex items-center gap-3.5 text-left hover:bg-[#FAF6FE] dark:hover:bg-[#241D32] transition-colors cursor-pointer"
            >
              <div className="w-11 h-11 rounded-2xl bg-[#EFE8FA] dark:bg-[#2C2242] text-[#6E42BA] dark:text-[#C8B0EE] flex items-center justify-center shrink-0">
                <Info className="w-5 h-5" />
              </div>
              <div className="min-w-0 flex-1">
                <p className="text-[15px] font-bold text-[#221833] dark:text-[#F4EFFB]">
                  {t.aboutAppLabel}
                </p>
                <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] mt-0.5 truncate">
                  {t.aboutAppDesc}
                </p>
              </div>
              <ChevronRight className="w-5 h-5 text-[#8E7FA6] shrink-0" />
            </button>

            <button
              type="button"
              onClick={() => setInfoModal('privacy')}
              className="w-full p-4 sm:p-5 flex items-center gap-3.5 text-left hover:bg-[#FAF6FE] dark:hover:bg-[#241D32] transition-colors cursor-pointer"
            >
              <div className="w-11 h-11 rounded-2xl bg-[#FCE7F1] dark:bg-[#3A2234] text-[#C43B7B] dark:text-[#F4A9CC] flex items-center justify-center shrink-0">
                <ShieldCheck className="w-5 h-5" />
              </div>
              <div className="min-w-0 flex-1">
                <p className="text-[15px] font-bold text-[#221833] dark:text-[#F4EFFB]">
                  {t.privacyLabel}
                </p>
                <p className="text-xs text-[#6D5F82] dark:text-[#A89BBD] mt-0.5 truncate">
                  {t.privacyDesc}
                </p>
              </div>
              <ChevronRight className="w-5 h-5 text-[#8E7FA6] shrink-0" />
            </button>
          </div>
        </section>
      </div>

      {/* Save Location Picker Dialog */}
      <ConfirmDialog
        open={infoModal === 'location'}
        title={t.saveLocationLabel}
        description={t.saveLocationDesc}
        onClose={() => setInfoModal(null)}
        secondaryLabel={t.closeBtn}
      >
        <div className="space-y-2">
          {SAVE_LOCATIONS.map((loc) => {
            const active = loc.id === saveLocationId;
            return (
              <button
                key={loc.id}
                type="button"
                onClick={() => {
                  onChangeSaveLocation(loc.id);
                  setInfoModal(null);
                }}
                className={`w-full rounded-2xl p-3.5 flex items-center justify-between gap-3 text-left transition-colors cursor-pointer ${
                  active
                    ? 'bg-[#EFE8FA] dark:bg-[#2F2445]'
                    : 'bg-[#F8F5FC] hover:bg-[#EFE8FA] dark:bg-[#16121E] dark:hover:bg-[#251E34]'
                }`}
              >
                <div className="min-w-0">
                  <p className="text-sm font-bold text-[#221833] dark:text-[#F4EFFB]">
                    {t[loc.labelKey]}
                  </p>
                  <p className="text-xs font-mono text-[#6D5F82] dark:text-[#A89BBD] mt-0.5">
                    {loc.path}
                  </p>
                </div>
                {active && (
                  <Check className="w-4 h-4 text-[#7244BE] dark:text-[#C8B0EE] shrink-0" />
                )}
              </button>
            );
          })}
        </div>
      </ConfirmDialog>

      {/* About App Dialog */}
      <ConfirmDialog
        open={infoModal === 'about'}
        title={t.aboutAppLabel}
        description={t.aboutAppBody}
        onClose={() => setInfoModal(null)}
        primaryLabel={t.okBtn}
        onPrimary={() => setInfoModal(null)}
      />

      {/* Privacy Dialog */}
      <ConfirmDialog
        open={infoModal === 'privacy'}
        title={t.privacyLabel}
        description={t.privacyBody}
        onClose={() => setInfoModal(null)}
        primaryLabel={t.okBtn}
        primaryTone="pink"
        onPrimary={() => setInfoModal(null)}
      />
    </div>
  );
};
