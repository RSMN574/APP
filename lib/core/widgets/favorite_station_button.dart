import 'dart:async';

import 'package:flutter/material.dart';

import '../../database/sql/favorite_feature.dart';
import '../../design_system/design_system.dart';
import '../error/app_error_handler.dart';
import '../localization/l10n.dart';

/// 捷運／臺鐵／高鐵車站的收藏按鈕（愛心）。收藏後桌面小工具「收藏站牌」也會顯示該站下一班。
///
/// [mode] 見 `FavoriteStationMode`：`metro`（[stationId] 是捷運實體站群組 ID）、
/// `tra`（臺鐵 StationID）或 `thsr`（高鐵 StationID）。
class FavoriteStationButton extends StatefulWidget {
  const FavoriteStationButton({
    super.key,
    required this.mode,
    required this.stationId,
    required this.nameZh,
    this.nameEn,
    this.favorites,
  });

  final String mode;
  final String stationId;
  final String nameZh;
  final String? nameEn;

  /// 測試可替換。
  final FavoriteService? favorites;

  @override
  State<FavoriteStationButton> createState() => _FavoriteStationButtonState();
}

class _FavoriteStationButtonState extends State<FavoriteStationButton> {
  FavoriteService get _favorites => widget.favorites ?? FavoriteService();
  bool? _saved;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(FavoriteStationButton old) {
    super.didUpdateWidget(old);
    if (old.mode != widget.mode || old.stationId != widget.stationId) {
      _saved = null;
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    try {
      final saved =
          await _favorites.isStationFavorite(widget.mode, widget.stationId);
      if (mounted) setState(() => _saved = saved);
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'favorites', reason: 'station_load'));
    }
  }

  Future<void> _toggle() async {
    final saved = _saved;
    if (saved == null || _busy) return;
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      if (saved) {
        await _favorites.removeFavoriteStation(widget.mode, widget.stationId);
      } else {
        await _favorites.addFavoriteStation(
          mode: widget.mode,
          stationId: widget.stationId,
          nameZh: widget.nameZh,
          nameEn: widget.nameEn,
        );
      }
      if (!mounted) return;
      setState(() => _saved = !saved);
      showAppSnackBar(
        context,
        message: saved
            ? l10n.favoriteStationRemoved(widget.nameZh)
            : l10n.favoriteStationAdded(widget.nameZh),
        tone: saved ? AppTone.neutral : AppTone.success,
        // 共用元件：維持原本 showSnackBar 的排隊行為（不取代畫面上既有的提示）。
        replaceCurrent: false,
      );
    } on Exception catch (e, st) {
      unawaited(AppErrorHandler.recordNonFatal(e, st,
          feature: 'favorites', reason: 'station_toggle'));
      if (mounted) {
        showAppSnackBar(
          context,
          message: l10n.favoriteStationFailed,
          tone: AppTone.danger,
          replaceCurrent: false,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 外觀與動畫統一由設計系統 AppFavoriteButton 提供（第三十一批）。
    return AppFavoriteButton(
      isFavorite: _saved ?? false,
      onChanged: _saved == null || _busy ? null : (_) => _toggle(),
      addTooltip: context.l10n.favoriteStationAdd,
      removeTooltip: context.l10n.favoriteStationRemove,
    );
  }
}
