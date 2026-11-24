import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase App Check 啟用。
///
/// - Release：Android Play Integrity、Apple DeviceCheck；
/// - Debug / Profile：Debug provider。啟動後 logcat 會印出 debug token，
///   需由專案擁有者在 Firebase Console › App Check › 管理偵錯權杖 登錄後才會被視為有效。
///
/// 本服務只負責「送出 App Check 權杖」。是否「強制驗證（enforcement）」由 Console 決定；
/// 在 Console 完成 Play Integrity 註冊（含 SHA-256）並觀察指標前，請勿開啟強制驗證，
/// 否則未通過的用戶端（例如側載的 release APK）將無法存取 Firestore／Storage。
class AppCheckService {
  AppCheckService._();

  static bool _activated = false;
  static bool get activated => _activated;

  /// 依建置模式選擇 Android provider（抽出以便測試）。
  static AndroidProvider androidProviderFor({required bool release}) =>
      release ? AndroidProvider.playIntegrity : AndroidProvider.debug;

  static AppleProvider appleProviderFor({required bool release}) =>
      release ? AppleProvider.deviceCheck : AppleProvider.debug;

  /// 必須在 `Firebase.initializeApp` 之後、其他 Firebase 服務發出請求之前呼叫。
  /// 失敗不影響 App（僅記錄），重複呼叫為 no-op。
  static Future<void> activate({FirebaseAppCheck? appCheck}) async {
    if (_activated || Firebase.apps.isEmpty) return;
    final instance = appCheck ?? FirebaseAppCheck.instance;
    await instance.activate(
      androidProvider: androidProviderFor(release: kReleaseMode),
      appleProvider: appleProviderFor(release: kReleaseMode),
    );
    await instance.setTokenAutoRefreshEnabled(true);
    _activated = true;
  }
}
