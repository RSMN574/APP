import 'package:com.rsmn574.app/core/utils/external_link.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:com.rsmn574.app/features/diagnostics/data/pages/diagnostics_page.dart';
import 'package:com.rsmn574.app/core/analytics/analytics_service.dart';
import 'package:provider/provider.dart';

import 'package:com.rsmn574.app/const/regular_class.dart';
import 'package:com.rsmn574.app/features/settings/data/state/settings_provider.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/features/auth/data/widgets/auth_account_section.dart';
import 'package:com.rsmn574.app/features/startup/data/pages/startup_gate.dart';
import 'legal_page.dart';

import '../widgets/app_update_section.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _appVersion = '1.0.0';
  String _appName = '';
  String _packageName = '';
  String _buildNumber = '';

  bool _isLoadingSettings = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadSettings();
      }
    });
  }

  /// 載入設定與應用程式版本資訊。
  Future<void> _loadSettings() async {
    if (_isLoadingSettings) return;
    _isLoadingSettings = true;

    try {
      final settings = context.read<SettingsProvider>();
      await settings.load();

      if (!mounted) return;

      final info = settings.versionInfo;

      setState(() {
        if (info != null) {
          _appVersion = info.version;
          _appName = info.appName;
          _packageName = info.packageName;
          _buildNumber = info.buildNumber;
        } else {
          _appName = AppLocalizations.of(context)!.text_445;
        }
      });
    } catch (error) {
      debugPrint('SettingsPage 載入設定失敗：$error');
    } finally {
      _isLoadingSettings = false;
    }
  }

  String _languageDisplayName(AppLocalizations l10n, AppLanguage language) {
    return switch (language) {
      AppLanguage.system => l10n.settingsLanguageSystem,
      AppLanguage.zhTW => l10n.settingsLanguageZhTw,
      AppLanguage.en => l10n.settingsLanguageEn,
    };
  }

  String _themeModeDisplayName(AppLocalizations l10n, ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => l10n.settingsThemeLight,
      ThemeMode.dark => l10n.settingsThemeDark,
      ThemeMode.system => l10n.settingsThemeSystem,
    };
  }

  Future<void> _showThemeModeDialog(AppProvider appProvider) async {
    final selected = await _showChoiceDialog<ThemeMode>(
      title: context.l10n.settingsThemeMode,
      value: appProvider.themeMode,
      options: [
        for (final option in ThemeMode.values)
          AppRadioOption(
            value: option,
            label: _themeModeDisplayName(context.l10n, option),
          ),
      ],
    );
    if (selected != null && mounted) {
      await appProvider.setThemeMode(selected);
      unawaited(AnalyticsService.instance.logThemeChanged(mode: selected.name));
    }
  }

  /// 單選對話框（主題、語言）：`AppRadioGroup`，點選即關閉並回傳。
  Future<T?> _showChoiceDialog<T>({
    required String title,
    required T value,
    required List<AppRadioOption<T>> options,
  }) {
    return showAppChoiceDialog<T>(
      context,
      title: title,
      value: value,
      options: options,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return Scaffold(
      appBar: AppCustomBar(
        title: l10n.text_446,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl20),
        children: [
          // 帳號
          AppSectionHeader(title: l10n.authAccountSection),
          const AuthAccountSection(),

          AppGroupedList(
            scrollable: false,
            padding: EdgeInsets.zero,
            sections: [
              // 一般設定
              AppListSection(header: l10n.text_447, children: [
                Consumer<SettingsProvider>(
                  builder: (context, settings, child) => AppSwitchTile(
                    icon: Icons.notifications_active_outlined,
                    title: l10n.text_448,
                    subtitle: l10n.text_449,
                    value: settings.notificationsEnabled,
                    onChanged: settings.setNotificationsEnabled,
                  ),
                ),
                Consumer<AppProvider>(
                  builder: (context, appProvider, child) => AppListTile(
                    leadingIcon: appProvider.themeMode == ThemeMode.dark
                        ? Icons.dark_mode_outlined
                        : Icons.brightness_6_outlined,
                    iconTone: AppIconTone.tertiary,
                    title: l10n.text_450,
                    subtitle:
                        _themeModeDisplayName(l10n, appProvider.themeMode),
                    onTap: () => _showThemeModeDialog(appProvider),
                  ),
                ),
                Selector<AppProvider, AppLanguage>(
                  selector: (_, p) => p.languagePreference,
                  builder: (context, language, _) => AppListTile(
                    leadingIcon: Icons.language,
                    iconTone: AppIconTone.muted,
                    title: l10n.text_451,
                    subtitle: _languageDisplayName(l10n, language),
                    onTap: _showLanguageDialog,
                  ),
                ),
                // 城市自動判斷（CityProvider.isAutoDetectEnabled，持久化）。
                Selector<CityProvider, bool>(
                  selector: (_, p) => p.isAutoDetectEnabled,
                  builder: (context, enabled, _) => AppSwitchTile(
                    icon: Icons.my_location_rounded,
                    title: l10n.settingsCityAutoDetect,
                    subtitle: l10n.settingsCityAutoDetectHint,
                    value: enabled,
                    onChanged: (v) =>
                        context.read<CityProvider>().setAutoDetectEnabled(v),
                  ),
                ),
                // 使用統計（Firebase Analytics）：關閉後不送任何自訂事件，
                // 並停止 Firebase 自動收集（AnalyticsService）。
                ValueListenableBuilder<bool>(
                  valueListenable: AnalyticsService.instance.userEnabled,
                  builder: (context, enabled, _) => AppSwitchTile(
                    icon: Icons.insights_outlined,
                    title: l10n.settingsAnalyticsTitle,
                    subtitle: l10n.settingsAnalyticsSubtitle,
                    value: enabled,
                    onChanged: (v) => unawaited(AnalyticsService.instance
                        .setAnalyticsCollectionEnabled(v)),
                  ),
                ),
              ]),

              // App 資訊與行程管理
              AppListSection(header: l10n.text_452, children: [
                AppListTile(
                  leadingIcon: Icons.explore_outlined,
                  title: l10n.settingsReplayOnboarding,
                  subtitle: l10n.settingsReplayOnboardingSubtitle,
                  onTap: () => OnboardingLauncher.open(context),
                ),
                AppListTile(
                  leadingIcon: Icons.info_outline,
                  title: l10n.text_453,
                  onTap: () => _showInfoDialog(context),
                ),
                AppListTile(
                  leadingIcon: Icons.privacy_tip_outlined,
                  title: l10n.settingsPrivacyPolicy,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          const LegalPage(section: LegalSection.privacy),
                    ),
                  ),
                ),
                AppListTile(
                  leadingIcon: Icons.description_outlined,
                  title: l10n.settingsTermsOfService,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          const LegalPage(section: LegalSection.terms),
                    ),
                  ),
                ),
                AppListTile(
                  leadingIcon: Icons.delete_sweep_outlined,
                  iconTone: AppIconTone.danger,
                  title: l10n.text_454,
                  subtitle: l10n.text_455,
                  showChevron: false,
                  onTap: _showClearDialog,
                ),
              ]),
            ],
          ),

          // GitHub Releases 版本更新
          AppSectionHeader(title: l10n.settingsAppUpdates),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
            child: AppUpdateSection(),
          ),

          AppGroupedList(
            scrollable: false,
            padding: EdgeInsets.zero,
            sections: [
              // 支援
              // 2026-11-24 稽核：原本 4 個項目都是空回呼（TODO）。
              // 「評分我們」：App 透過 GitHub Releases 發布，沒有商店頁面可評分 → 移除。
              // 「開發者設定」：沒有對應頁面（Debug 另有 QA 診斷入口）→ 移除。
              AppListSection(header: l10n.text_456, children: [
                AppListTile(
                  leadingIcon: Icons.alternate_email,
                  iconTone: AppIconTone.muted,
                  title: l10n.text_458,
                  trailing: Icon(Icons.open_in_new_rounded,
                      size: AppSizes.iconSm, color: colors.textHint),
                  // 與 README 一致：問題回報使用 GitHub Issues。
                  onTap: () => openExternalLink(context,
                      Uri.parse('https://github.com/RSMN574/APP/issues')),
                ),
                AppListTile(
                  leadingIcon: Icons.help_outline,
                  title: l10n.text_459,
                  onTap: () {
                    final info = context.read<SettingsProvider>().versionInfo;
                    showAboutDialog(
                      context: context,
                      applicationName: l10n.appTitle,
                      applicationVersion: info == null
                          ? null
                          : '${info.version} (${info.buildNumber})',
                    );
                  },
                ),
              ]),

              // QA 診斷入口：只在 Debug 或 QA_DIAGNOSTICS 內部測試版出現。
              if (AppDiagnostics.enabled)
                AppListSection(header: 'QA', children: [
                  AppListTile(
                    leadingIcon: Icons.bug_report_outlined,
                    iconTone: AppIconTone.danger,
                    title: l10n.settingsQaDiagnostics,
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => const DiagnosticsPage())),
                  ),
                ]),
            ],
          ),

          const SizedBox(height: AppSpacing.xxl),

          Center(
            child: Text(
              l10n.settingsVersionLabel(_appVersion, _buildNumber),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  /// 語言選擇：跟隨系統 / 繁體中文 / English。直接寫入 AppProvider，
  /// 所有頁面立即更新，不在頁面保存副本。
  Future<void> _showLanguageDialog() async {
    final l10n = context.l10n;
    final appProvider = context.read<AppProvider>();
    final current = appProvider.languagePreference;

    final selected = await _showChoiceDialog<AppLanguage>(
      title: l10n.text_461,
      value: current,
      options: [
        for (final option in AppLanguage.values)
          AppRadioOption(
            value: option,
            label: _languageDisplayName(l10n, option),
          ),
      ],
    );
    if (selected != null && selected != current && mounted) {
      await appProvider.setLanguagePreference(selected);
    }
  }

  /// 清除行程確認對話框（破壞性動作：紅色確認鈕）。
  Future<void> _showClearDialog() async {
    final l10n = context.l10n;
    final settings = context.read<SettingsProvider>();
    final confirmed = await showAppDialog(
      context,
      title: l10n.text_462,
      message: l10n.text_463,
      confirmLabel: l10n.text_465,
      cancelLabel: l10n.text_36,
      destructive: true,
    );
    if (confirmed != true || !mounted) return;
    try {
      await settings.clearSchedules();
      if (!mounted) return;
      showAppSnackBar(context, message: l10n.text_464, tone: AppTone.success);
    } on Exception catch (error) {
      debugPrint('清除行程失敗：$error');
      if (!mounted) return;
      showAppSnackBar(context,
          message: l10n.settingsClearSchedulesFailed, tone: AppTone.danger);
    }
  }

  /// App 資訊。
  void _showInfoDialog(BuildContext pageContext) {
    final l10n = AppLocalizations.of(pageContext)!;
    final text = Theme.of(pageContext).textTheme;
    const item = TextStyle(fontWeight: FontWeight.w500);

    // 純說明對話框：設計系統 showAppDialog（只有「確定」）。
    showAppDialog(
      pageContext,
      title: l10n.text_466,
      confirmLabel: l10n.text_471,
      showCancel: false,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.text_467),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.text_468, style: item),
            Text(l10n.text_469, style: item),
            // 地圖已改用台灣通地圖 SDK（第二十九批），不再使用 Google Maps API。
            Text(l10n.settingsDataSourceMap, style: item),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.text_470,
              style: text.bodySmall
                  ?.copyWith(color: pageContext.appColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
