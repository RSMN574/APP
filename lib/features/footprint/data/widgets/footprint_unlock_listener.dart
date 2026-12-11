import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/city/taiwan_city.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../design_system/design_system.dart';
import '../repositories/footprint_repository.dart';
import '../pages/footprint_page.dart';
import 'achievement_text.dart';

/// 放在 `MaterialApp.builder` 裡：打卡到新行政區或解鎖成就時顯示提示，
/// 不論使用者在哪一頁。按「查看」開啟「我的足跡」。
class FootprintUnlockListener extends StatefulWidget {
  const FootprintUnlockListener({super.key, required this.child});

  final Widget child;

  @override
  State<FootprintUnlockListener> createState() =>
      _FootprintUnlockListenerState();
}

class _FootprintUnlockListenerState extends State<FootprintUnlockListener> {
  StreamSubscription<FootprintChange>? _subscription;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_subscription != null) return;
    final repository = context.read<FootprintRepository?>();
    _subscription = repository?.changes.listen(_onChange);
  }

  void _onChange(FootprintChange change) {
    final result = change.checkIn;
    if (!mounted || result == null) return;
    if (!result.isNewDistrict && result.newlyUnlocked.isEmpty) return;
    if (ScaffoldMessenger.maybeOf(context) == null) return;
    final l10n = context.l10n;
    final String message;
    final FootprintTab tab;
    if (result.newlyUnlocked.isNotEmpty) {
      message = l10n.footprintAchievementUnlocked(
          result.newlyUnlocked.map((p) => p.id.title(l10n)).join('、'));
      tab = FootprintTab.achievements;
    } else {
      final city = TaiwanCity.tryParse(result.checkIn.city);
      final cityName =
          city?.displayName(Localizations.localeOf(context).languageCode) ??
              result.checkIn.city;
      message = l10n.footprintNewDistrict(cityName, result.checkIn.town);
      tab = FootprintTab.checkIns;
    }
    showAppSnackBar(
      context,
      message: message,
      tone: AppTone.success,
      // 背景事件：排在目前提示之後，不蓋掉使用者剛操作的回饋。
      replaceCurrent: false,
      actionLabel: l10n.footprintView,
      onAction: () => appNavigatorKey.currentState?.push(
        MaterialPageRoute<void>(builder: (_) => FootprintPage(initialTab: tab)),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
