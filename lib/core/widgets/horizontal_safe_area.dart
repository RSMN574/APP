import 'package:flutter/material.dart';

/// 全 App 左右安全區（掛在 `MaterialApp.builder`）。
///
/// targetSdk 35+ 在 Android 15 起強制 edge-to-edge：橫向時內容會延伸到左右的
/// 瀏海／挖孔與導覽列下方。各頁只處理上下（AppCustomBar、NavigationBar、底部面板），
/// 左右由這裡統一保留，避免地圖按鈕、浮動按鈕、頂部列動作被遮住。
///
/// 直向時左右安全區為 0，本元件不影響版面；上下 edge-to-edge 外觀維持不變。
/// 保留區以 `surface` 填色，避免露出黑邊。
class HorizontalSafeArea extends StatelessWidget {
  const HorizontalSafeArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    if (padding.left == 0 && padding.right == 0) return child;
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(top: false, bottom: false, child: child),
    );
  }
}
