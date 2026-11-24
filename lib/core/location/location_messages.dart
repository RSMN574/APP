import 'package:flutter/widgets.dart';

import '../localization/l10n.dart';
import 'location_models.dart';

/// 定位狀態 → 使用者可讀訊息（成功時回傳 null）。
String? locationStatusMessage(BuildContext context, LocationStatus? status) {
  final l10n = context.l10n;
  return switch (status) {
    null || LocationStatus.success => null,
    LocationStatus.serviceDisabled => l10n.text_916,
    LocationStatus.permissionDenied => l10n.text_917,
    LocationStatus.permissionDeniedForever => l10n.text_918,
    LocationStatus.timeout => l10n.locationTimeout,
    LocationStatus.lowAccuracy => l10n.locationUnavailable,
    LocationStatus.unavailable => l10n.locationUnavailable,
  };
}
