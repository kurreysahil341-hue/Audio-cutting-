import React from 'react';
import {
  ShieldCheck,
  FolderKey,
  AlertTriangle,
  Settings,
  ArrowRight,
  RefreshCw,
} from 'lucide-react';
import type { PermissionStatus } from '../../types/audio';
import type { Language } from '../../theme/appTheme';
import { getTranslations } from '../../i18n/translations';
import { AppHeader } from '../../widgets/AppHeader';

interface PermissionScreenProps {
  lang: Language;
  status: PermissionStatus;
  onAllowPermission: () => void;
  onSimulateDenied: () => void;
  onOpenSettings: () => void;
  onContinueToAudio: () => void;
  onBack: () => void;
}

export const PermissionScreen: React.FC<PermissionScreenProps> = ({
  lang,
  status,
  onAllowPermission,
  onSimulateDenied,
  onOpenSettings,
  onContinueToAudio,
  onBack,
}) => {
  const t = getTranslations(lang);
  const isGranted = status === 'granted';
  const isDenied = status === 'denied' || status === 'permanently_denied';

  return (
    <div className="min-h-full animate-screen-in">
      <AppHeader title={t.permissionScreenTitle} onBack={onBack} />

      <div className="w-full max-w-2xl mx-auto px-4 sm:px-6 lg:px-8 pt-6 pb-28 md:pb-12 space-y-5">
        {/* Main status card */}
        <div className="rounded-3xl bg-white dark:bg-[#1C1627] p-6 sm:p-7 shadow-[0_8px_28px_rgba(91,51,155,0.08)] dark:shadow-none text-center">
          <div
            className={`w-16 h-16 rounded-3xl mx-auto mb-4 flex items-center justify-center ${
              isGranted
                ? 'bg-[#EFE8FA] text-[#7244BE] dark:bg-[#2E2244] dark:text-[#CEB9F0]'
                : isDenied
                ? 'bg-[#FCE7F1] text-[#BE3373] dark:bg-[#3A2234] dark:text-[#F4A9CC]'
                : 'bg-gradient-to-br from-[#EFE8FA] to-[#FCE7F1] text-[#7244BE] dark:from-[#2C2242] dark:to-[#3A2234] dark:text-[#E2D4FA]'
            }`}
          >
            {isGranted ? (
              <ShieldCheck className="w-8 h-8" />
            ) : isDenied ? (
              <AlertTriangle className="w-8 h-8" />
            ) : (
              <FolderKey className="w-8 h-8" />
            )}
          </div>

          <h2 className="text-xl font-extrabold text-[#221833] dark:text-[#F4EFFB]">
            {isGranted
              ? t.permissionGrantedTitle
              : isDenied
              ? t.permissionDeniedTitle
              : t.permissionHeading}
          </h2>
          <p className="mt-2 text-sm text-[#66587A] dark:text-[#B8ABC9] leading-relaxed max-w-md mx-auto">
            {isGranted
              ? t.permissionGrantedDesc
              : isDenied
              ? t.permissionDeniedDesc
              : t.permissionDesc}
          </p>
        </div>

        {/* Android version permission breakdown */}
        <div className="rounded-3xl bg-white dark:bg-[#1C1627] overflow-hidden shadow-[0_6px_20px_rgba(91,51,155,0.06)] dark:shadow-none divide-y divide-[#F0EAF8] dark:divide-[#2A223A]">
          <div className="p-4 sm:p-5 flex items-start gap-3.5">
            <div className="w-10 h-10 rounded-2xl bg-[#EFE8FA] dark:bg-[#2C2242] text-[#6E42BA] dark:text-[#C8B0EE] flex items-center justify-center shrink-0 font-mono text-xs font-bold">
              13+
            </div>
            <div className="min-w-0">
              <p className="text-sm font-bold text-[#221833] dark:text-[#F4EFFB]">
                {t.permissionAndroid13Title}
              </p>
              <p className="text-xs font-mono text-[#6D5F82] dark:text-[#A89BBD] mt-0.5 break-all">
                {t.permissionAndroid13Desc}
              </p>
            </div>
          </div>

          <div className="p-4 sm:p-5 flex items-start gap-3.5">
            <div className="w-10 h-10 rounded-2xl bg-[#FCE7F1] dark:bg-[#3A2234] text-[#C43B7B] dark:text-[#F4A9CC] flex items-center justify-center shrink-0 font-mono text-xs font-bold">
              ≤12
            </div>
            <div className="min-w-0">
              <p className="text-sm font-bold text-[#221833] dark:text-[#F4EFFB]">
                {t.permissionOlderTitle}
              </p>
              <p className="text-xs font-mono text-[#6D5F82] dark:text-[#A89BBD] mt-0.5 break-all">
                {t.permissionOlderDesc}
              </p>
            </div>
          </div>
        </div>

        {/* Dedicated offline save path reassurance */}
        <div className="rounded-2xl bg-[#F3ECFB] dark:bg-[#251E34] px-4 py-3.5 text-xs text-[#4F3E6A] dark:text-[#D5C9E8] leading-relaxed">
          {t.safeFolderNotice}
        </div>

        {/* Action Buttons */}
        <div className="space-y-3 pt-1">
          {isGranted ? (
            <button
              type="button"
              onClick={onContinueToAudio}
              className="w-full min-h-[54px] rounded-2xl bg-gradient-to-r from-[#8B5FD6] to-[#E05697] text-white font-bold text-sm flex items-center justify-center gap-2 shadow-[0_8px_24px_rgba(139,95,214,0.28)] active:scale-[0.985] transition-all cursor-pointer"
            >
              <span>{t.continueToAudioBtn}</span>
              <ArrowRight className="w-4 h-4" />
            </button>
          ) : isDenied ? (
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <button
                type="button"
                onClick={onAllowPermission}
                className="min-h-[52px] px-5 rounded-2xl bg-[#8B5FD6] hover:bg-[#7A4EC6] dark:bg-[#B798EE] text-white dark:text-[#181026] font-bold text-sm flex items-center justify-center gap-2 cursor-pointer"
              >
                <RefreshCw className="w-4 h-4" />
                <span>{t.permissionRetryBtn}</span>
              </button>
              <button
                type="button"
                onClick={onOpenSettings}
                className="min-h-[52px] px-5 rounded-2xl bg-[#FCE7F1] hover:bg-[#F9D5E6] dark:bg-[#3A2234] text-[#BE3373] dark:text-[#F4A9CC] font-bold text-sm flex items-center justify-center gap-2 cursor-pointer"
              >
                <Settings className="w-4 h-4" />
                <span>{t.openSettingsBtn}</span>
              </button>
            </div>
          ) : (
            <>
              <button
                type="button"
                onClick={onAllowPermission}
                className="w-full min-h-[54px] rounded-2xl bg-gradient-to-r from-[#8B5FD6] to-[#E05697] hover:from-[#7A4EC6] hover:to-[#CF4888] text-white font-bold text-sm flex items-center justify-center gap-2 shadow-[0_8px_24px_rgba(139,95,214,0.28)] active:scale-[0.985] transition-all cursor-pointer"
              >
                <ShieldCheck className="w-5 h-5" />
                <span>{t.allowPermissionBtn}</span>
              </button>
              <button
                type="button"
                onClick={onSimulateDenied}
                className="w-full min-h-[44px] rounded-2xl text-[#6D5F82] dark:text-[#A89BBD] hover:bg-[#EFE8FA] dark:hover:bg-[#241D32] text-xs font-semibold transition-colors cursor-pointer"
              >
                {t.simulateDeniedHint}
              </button>
            </>
          )}
        </div>
      </div>
    </div>
  );
};
