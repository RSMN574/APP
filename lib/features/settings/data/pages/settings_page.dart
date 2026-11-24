import 'package:com.rsmn574.app/core/widgets/app_custom_bar.dart';
import 'package:com.rsmn574.app/core/utils/external_link.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:com.rsmn574.app/features/diagnostics/data/pages/diagnostics_page.dart';
import 'package:com.rsmn574.app/firebase/analytics_service.dart';
import 'package:provider/provider.dart';

import 'package:com.rsmn574.app/const/regular_class.dart';
import 'package:com.rsmn574.app/features/settings/data/state/settings_provider.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/features/auth/data/widgets/auth_account_section.dart';
import 'package:com.rsmn574.app/features/startup/data/pages/startup_gate.dart';
import 'legal_page.dart';

import '../widgets/app_update_section.dart';
import 'package:com.rsmn574.app/core/widgets/app_components.dart';
import 'package:com.rsmn574.app/const/app_design_tokens.dart';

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
    final selected = await showDialog<ThemeMode>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.l10n.settingsThemeMode),
        children: [
          for (final option in ThemeMode.values)
            Semantics(
              selected: appProvider.themeMode == option,
              button: true,
              child: ListTile(
                leading: Icon(
                  appProvider.themeMode == option
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                title: Text(_themeModeDisplayName(context.l10n, option)),
                onTap: () => Navigator.of(context).pop(option),
              ),
            ),
        ],
      ),
    );
    if (selected != null && mounted) {
      await appProvider.setThemeMode(selected);
      unawaited(AppAnalytics.logThemeChanged(mode: selected.name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppCustomBar(
        title: l10n.text_446,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          // 帳號
          _buildSectionTitle(l10n.authAccountSection),
          const AuthAccountSection(),

          // 一般設定
          _buildSectionTitle(l10n.text_447),
          _buildSettingCard([
            Consumer<SettingsProvider>(
              builder: (context, settings, child) {
                return SwitchListTile(
                  secondary: Icon(
                    Icons.notifications_active_outlined,
                    color: colorScheme.primary,
                  ),
                  title: Text(l10n.text_448),
                  subtitle: Text(l10n.text_449),
                  value: settings.notificationsEnabled,
                  onChanged: (value) {
                    settings.setNotificationsEnabled(value);
                  },
                );
              },
            ),
            Consumer<AppProvider>(
              builder: (context, appProvider, child) {
                return ListTile(
                  leading: Icon(
                    appProvider.themeMode == ThemeMode.dark
                        ? Icons.dark_mode_outlined
                        : Icons.brightness_6_outlined,
                    color: colorScheme.tertiary,
                  ),
                  title: Text(l10n.text_450),
                  subtitle:
                      Text(_themeModeDisplayName(l10n, appProvider.themeMode)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showThemeModeDialog(appProvider),
                );
              },
            ),
            Selector<AppProvider, AppLanguage>(
              selector: (_, p) => p.languagePreference,
              builder: (context, language, _) => ListTile(
                leading: Icon(
                  Icons.language,
                  color: colorScheme.secondary,
                ),
                title: Text(l10n.text_451),
                subtitle: Text(_languageDisplayName(l10n, language)),
                trailing: const Icon(Icons.chevron_right),
                onTap: _showLanguageDialog,
              ),
            ),
            // 城市自動判斷（CityProvider.isAutoDetectEnabled，持久化）。
            Selector<CityProvider, bool>(
              selector: (_, p) => p.isAutoDetectEnabled,
              builder: (context, enabled, _) => SwitchListTile(
                secondary: Icon(Icons.my_location_rounded, color: colorScheme.primary),
                title: Text(l10n.settingsCityAutoDetect),
                subtitle: Text(l10n.settingsCityAutoDetectHint),
                value: enabled,
                onChanged: (v) => context.read<CityProvider>().setAutoDetectEnabled(v),
              ),
            ),
          ]),

          // App 資訊與行程管理
          _buildSectionTitle(l10n.text_452),
          _buildSettingCard([
            ListTile(
              leading: Icon(
                Icons.explore_outlined,
                color: colorScheme.primary,
              ),
              title: Text(l10n.settingsReplayOnboarding),
              subtitle: Text(l10n.settingsReplayOnboardingSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => OnboardingLauncher.open(context),
            ),
            ListTile(
              leading: Icon(
                Icons.info_outline,
                color: colorScheme.primary,
              ),
              title: Text(l10n.text_453),
              onTap: () => _showInfoDialog(context),
            ),
            ListTile(
              leading:
                  Icon(Icons.privacy_tip_outlined, color: colorScheme.primary),
              title: Text(l10n.settingsPrivacyPolicy),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      const LegalPage(section: LegalSection.privacy),
                ),
              ),
            ),
            ListTile(
              leading:
                  Icon(Icons.description_outlined, color: colorScheme.primary),
              title: Text(l10n.settingsTermsOfService),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const LegalPage(section: LegalSection.terms),
                ),
              ),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_sweep_outlined,
                color: colorScheme.error,
              ),
              title: Text(l10n.text_454),
              subtitle: Text(l10n.text_455),
              onTap: _showClearDialog,
            ),
          ]),

          // GitHub Releases 版本更新
          _buildSectionTitle(l10n.settingsAppUpdates),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: AppUpdateSection(),
          ),

          // 支援
          _buildSectionTitle(l10n.text_456),
          _buildSettingCard([
            // 2026-11-24 稽核：原本 4 個項目都是空回呼（TODO）。
            // 「評分我們」：App 透過 GitHub Releases 發布，沒有商店頁面可評分 → 移除。
            // 「開發者設定」：沒有對應頁面（Debug 另有 QA 診斷入口）→ 移除。
            ListTile(
              leading: Icon(
                Icons.alternate_email,
                color: colorScheme.secondary,
              ),
              title: Text(l10n.text_458),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              // 與 README 一致：問題回報使用 GitHub Issues。
              onTap: () => openExternalLink(context, Uri.parse('https://github.com/RSMN574/APP/issues')),
            ),
            ListTile(
              leading: Icon(
                Icons.help_outline,
                color: colorScheme.primary,
              ),
              title: Text(l10n.text_459),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                final info = context.read<SettingsProvider>().versionInfo;
                showAboutDialog(
                  context: context,
                  applicationName: l10n.appTitle,
                  applicationVersion: info == null ? null : '${info.version} (${info.buildNumber})',
                );
              },
            ),
          ]),

          // QA 診斷入口：只在 Debug 或 QA_DIAGNOSTICS 內部測試版出現。
          if (AppDiagnostics.enabled) ...[
            _buildSectionTitle('QA'),
            _buildSettingCard([
              ListTile(
                leading:
                    Icon(Icons.bug_report_outlined, color: colorScheme.error),
                title: Text(l10n.settingsQaDiagnostics),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const DiagnosticsPage())),
              ),
            ]),
          ],

          const SizedBox(height: 30),

          Center(
            child: Text(
              l10n.settingsVersionLabel(_appVersion, _buildNumber),
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  /// 區塊標題。
  /// 區塊標題改用共用 AppSectionHeader（含 header 語意，供讀屏辨識）。
  Widget _buildSectionTitle(String title) {
    return AppSectionHeader(
      title: title,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl20,
        AppSpacing.xl,
        AppSpacing.xl20,
        AppSpacing.sm,
      ),
    );
  }

  /// 共用設定卡片。
  Widget _buildSettingCard(List<Widget> children) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  /// 語言選擇：跟隨系統 / 繁體中文 / English。直接寫入 AppProvider，
  /// 所有頁面立即更新，不在頁面保存副本。
  Future<void> _showLanguageDialog() async {
    final l10n = context.l10n;
    final appProvider = context.read<AppProvider>();
    final current = appProvider.languagePreference;

    final selected = await showDialog<AppLanguage>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.text_461),
        children: [
          for (final option in AppLanguage.values)
            Semantics(
              selected: current == option,
              button: true,
              child: ListTile(
                leading: Icon(
                  current == option
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                title: Text(_languageDisplayName(l10n, option)),
                onTap: () => Navigator.of(dialogContext).pop(option),
              ),
            ),
        ],
      ),
    );
    if (selected != null && selected != current && mounted) {
      await appProvider.setLanguagePreference(selected);
    }
  }

  /// 清除行程確認對話框。
  void _showClearDialog() {
    final pageContext = context;
    final l10n = AppLocalizations.of(pageContext)!;
    final colorScheme = Theme.of(pageContext).colorScheme;

    showDialog<void>(
      context: pageContext,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: colorScheme.error,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.text_462,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: Text(l10n.text_463),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.text_36),
            ),
            TextButton(
              onPressed: () async {
                final settings = pageContext.read<SettingsProvider>();

                Navigator.pop(dialogContext);

                try {
                  await settings.clearSchedules();

                  if (!mounted) return;

                  ScaffoldMessenger.of(pageContext).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(pageContext)!.text_464,
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } catch (error) {
                  if (!mounted) return;

                  debugPrint('清除行程失敗：$error');

                  ScaffoldMessenger.of(pageContext).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(pageContext)!
                            .settingsClearSchedulesFailed,
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: Text(
                l10n.text_465,
                style: TextStyle(
                  color: colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// App 資訊。
  void _showInfoDialog(BuildContext pageContext) {
    final l10n = AppLocalizations.of(pageContext)!;
    final colorScheme = Theme.of(pageContext).colorScheme;

    showDialog<void>(
      context: pageContext,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(l10n.text_466),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.text_467),
                const SizedBox(height: 12),
                Text(
                  l10n.text_468,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  l10n.text_469,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const Text(
                  '• Google Maps API',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.text_470,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.text_471),
            ),
          ],
        );
      },
    );
  }
}
