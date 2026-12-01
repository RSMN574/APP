import 'dart:async';

import 'package:com.rsmn574.app/core/utils/external_link.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../../../core/update/code_push_controller.dart';
import '../../../../core/update/code_push_restart_prompt.dart';

import '../../../../core/localization/l10n.dart';
import '../services/update_service.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';

/// 檢查更新的狀態；文字在 build 時依目前語言產生，切換語言立即更新。
enum _UpdateStatus { idle, checking, available, latest, failed }

/// 設定頁的「版本更新」區塊（GitHub Releases）。
class AppUpdateSection extends StatefulWidget {
  const AppUpdateSection({
    super.key,
    this.service,
  });

  final UpdateService? service;

  @override
  State<AppUpdateSection> createState() => _AppUpdateSectionState();
}

class _AppUpdateSectionState extends State<AppUpdateSection> {
  late final UpdateService _service = widget.service ?? UpdateService();

  bool _checking = false;
  String? _currentVersion;
  _UpdateStatus _status = _UpdateStatus.idle;
  String? _latestVersion;
  String? _releaseNotes;
  Uri? _releaseUrl;
  bool _updateAvailable = false;
  bool _ownsService = false;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _loadCurrentVersion();
  }

  Future<void> _loadCurrentVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _currentVersion = info.version);
    } catch (_) {
      if (!mounted) return;
      setState(() => _currentVersion = null);
    }
  }

  Future<void> _checkForUpdates() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _status = _UpdateStatus.checking;
      _releaseNotes = null;
      _releaseUrl = null;
      _updateAvailable = false;
    });

    // 熱更新與 GitHub Releases 各自獨立；熱更新失敗不影響版本檢查。
    final codePush = context.read<CodePushController?>();
    if (codePush != null && codePush.isSupported) unawaited(codePush.check(force: true));

    try {
      final info = await PackageInfo.fromPlatform();
      final release = await _service.fetchLatestRelease();
      final hasUpdate =
          UpdateService.isNewerVersion(info.version, release.version);

      if (!mounted) return;
      setState(() {
        _currentVersion = info.version;
        _updateAvailable = hasUpdate;
        _releaseUrl = release.releaseUrl;
        _releaseNotes = release.notes;
        _latestVersion = release.version;
        _status = hasUpdate ? _UpdateStatus.available : _UpdateStatus.latest;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = _UpdateStatus.failed;
      });
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _openRelease() async {
    final uri = _releaseUrl;
    if (uri == null) return;
    // 共用函式同時處理回傳 false 與 PlatformException。
    await openExternalLink(context, uri, failedMessage: context.l10n.updateOpenFailed);
  }

  @override
  void dispose() {
    if (_ownsService) _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = context.l10n;
    final title = l10n.settingsAppUpdates;
    final codePush = context.watch<CodePushController?>();
    final patch = codePush?.currentPatch;
    final codePushStatus = codePush?.status;
    final message = switch (_status) {
      _UpdateStatus.idle => null,
      _UpdateStatus.checking => l10n.updateChecking,
      _UpdateStatus.available => l10n.updateAvailable(_latestVersion ?? ''),
      _UpdateStatus.latest => l10n.updateLatest,
      _UpdateStatus.failed => l10n.updateFailed,
    };

    return Card(
      margin: EdgeInsets.zero,
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.system_update_outlined, color: cs.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        _currentVersion == null
                            ? l10n.updateCurrentVersionUnknown
                            : l10n.updateCurrentVersion(_currentVersion!),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.updateCheck,
                  onPressed: _checking ? null : _checkForUpdates,
                  icon: _checking
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: AppInlineLoading(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                ),
              ],
            ),
            if (patch != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n.codePushPatchNumber(patch),
                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
            if (codePushStatus == CodePushStatus.downloading) ...[
              const SizedBox(height: 12),
              Text(l10n.codePushDownloading, style: theme.textTheme.bodyMedium),
            ],
            if (codePushStatus == CodePushStatus.restartRequired) ...[
              const SizedBox(height: 12),
              Text(l10n.codePushReadyMessage, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: () => restartForCodePush(
                    ScaffoldMessenger.of(context),
                    l10n.codePushRestartFailed,
                  ),
                  icon: const Icon(Icons.restart_alt, size: 18),
                  label: Text(l10n.codePushRestartNow),
                ),
              ),
            ],
            if (message != null) ...[
              const SizedBox(height: 12),
              Text(message, style: theme.textTheme.bodyMedium),
            ],
            if (_releaseNotes != null && _releaseNotes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                l10n.updateReleaseNotes,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                _releaseNotes!,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (_updateAvailable && _releaseUrl != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: _openRelease,
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(l10n.updateViewRelease),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
