import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../city/city_auto_detector.dart';
import '../localization/l10n.dart';
import '../location/location_messages.dart';
import '../location/location_models.dart';
import '../location/location_service.dart';
import 'app_loading.dart';

/// 地圖控制區的「定位到目前位置」按鈕。
///
/// 流程：檢查權限 →（尚未授權時先說明用途再請求）→ 取得座標 →
/// 呼叫 [onLocated]（由地圖移動相機、更新使用者 Marker 與附近資料）→
/// 重新判斷目前城市 → 顯示成功或失敗提示。
/// 只在使用者按下時定位，不會因 Widget 重建而重複取得 GPS。
class MapLocateButton extends StatefulWidget {
  const MapLocateButton({
    super.key,
    required this.onLocated,
    this.redetectCity = true,
    this.heroTag,
  });

  final Future<void> Function(LocationFix fix) onLocated;

  /// 定位成功後是否交給 [CityAutoDetector] 重新判斷城市。
  final bool redetectCity;
  final Object? heroTag;

  @override
  State<MapLocateButton> createState() => _MapLocateButtonState();
}

class _MapLocateButtonState extends State<MapLocateButton> {
  bool _locating = false;

  Future<void> _locate() async {
    if (_locating) return;
    final location = context.read<LocationService>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;
    CityAutoDetector? detector;
    try {
      detector = widget.redetectCity ? context.read<CityAutoDetector>() : null;
    } on ProviderNotFoundException {
      detector = null;
    }

    setState(() => _locating = true);
    try {
      // 尚未授權：依平台規範先說明用途，使用者同意後才跳系統權限對話框。
      final permission = await location.permissionStatus();
      if (!mounted) return;
      if (permission == LocationPermissionStatus.denied || permission == LocationPermissionStatus.unknown) {
        final ok = await _showRationale();
        if (ok != true || !mounted) return;
      }

      final result = await location.current(requestPermission: true);
      if (!mounted) return;
      final fix = result.fix;
      if (fix == null) {
        _showProblem(messenger, result.status, location);
        return;
      }
      await widget.onLocated(fix);
      if (!mounted) return;
      messenger?.showSnackBar(SnackBar(
        content: Text(result.status == LocationStatus.lowAccuracy
            ? l10n.locationLowAccuracy(fix.accuracyMeters.round().toString())
            : l10n.locationUpdated),
        duration: const Duration(seconds: 2),
      ));
      if (detector != null) {
        final outcome = await detector.detect(knownFix: fix);
        if (outcome.switched && mounted) {
          final name = outcome.detectedCity!.displayName(Localizations.localeOf(context).languageCode);
          messenger?.showSnackBar(SnackBar(content: Text(l10n.cityAutoSwitched(name))));
        }
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<bool?> _showRationale() {
    final l10n = context.l10n;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.my_location_rounded),
        title: Text(l10n.mapLocateMe),
        content: Text(l10n.locationPermissionRationale),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(MaterialLocalizations.of(ctx).continueButtonLabel),
          ),
        ],
      ),
    );
  }

  void _showProblem(ScaffoldMessengerState? messenger, LocationStatus status, LocationService location) {
    final l10n = context.l10n;
    final message = locationStatusMessage(context, status) ?? l10n.locationUnavailable;
    final settings = status == LocationStatus.permissionDeniedForever || status == LocationStatus.serviceDisabled;
    messenger?.showSnackBar(SnackBar(
      content: Text(message),
      action: settings
          ? SnackBarAction(
              label: l10n.locationOpenSettings,
              onPressed: () => location.openSettings(app: status == LocationStatus.permissionDeniedForever),
            )
          : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return FloatingActionButton.small(
      heroTag: widget.heroTag,
      tooltip: context.l10n.mapLocateMe,
      backgroundColor: cs.surfaceContainerHigh,
      foregroundColor: cs.primary,
      onPressed: _locating ? null : _locate,
      child: _locating
          ? Semantics(label: context.l10n.locationLocating, child: const AppInlineLoading(size: 20))
          : const Icon(Icons.my_location_rounded),
    );
  }
}
