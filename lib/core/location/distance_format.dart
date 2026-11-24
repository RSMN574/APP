import 'package:flutter/widgets.dart';

import '../localization/l10n.dart';

/// 距離顯示：1 公里內以公尺（取整到 10 公尺），以上以公里（一位小數）。
String formatDistance(BuildContext context, double meters) {
  final l10n = context.l10n;
  if (meters < 1000) {
    final m = (meters / 10).round() * 10;
    return l10n.distanceMeters('${m < 10 ? 10 : m}');
  }
  return l10n.distanceKilometers((meters / 1000).toStringAsFixed(1));
}
