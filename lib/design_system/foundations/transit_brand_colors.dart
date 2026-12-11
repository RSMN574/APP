import 'package:flutter/material.dart';

/// 不隨主題切換的「識別色」：品牌、交通業者官方色、插圖強調色。
///
/// 規則：
/// - 這些顏色代表「是誰」（台灣通品牌、高鐵、台鐵…），因此淺色/深色都相同。
/// - 放在識別色上的文字/圖示一律用 [onBrand]（白），並確保色塊夠深。
/// - 識別色當「文字色」放在背景上時，請用 [TransitBrandColors.readableOn]
///   取得對比足夠的版本，不要直接使用。
/// - 隨主題變化的語意色（成功、警告、卡片底色）請用 `AppColors` / `ColorScheme`。
class TransitBrandColors {
  const TransitBrandColors._();

  // ── 台灣通品牌 ──────────────────────────────────────────────
  /// Logo 漸層起點（品牌藍）
  static const Color brandBlue = Color(0xFF1677FF);

  /// Logo 漸層終點（品牌青）
  static const Color brandTeal = Color(0xFF00B8A9);
  static const List<Color> brandGradient = [brandBlue, brandTeal];

  /// 啟動畫面裝飾點（品牌黃）
  static const Color brandSpark = Color(0xFFFFC857);

  /// 品牌色塊上的前景色
  static const Color onBrand = Colors.white;

  // ── 交通業者官方識別色 ──────────────────────────────────────
  /// 公車預設色（沒有官方路線色時使用；與品牌主色 #1A73E8 一致）
  static const Color bus = Color(0xFF1A73E8);

  /// 捷運預設色（沒有官方路線色時使用）
  static const Color metro = Color(0xFF0070BD);

  /// 台灣高鐵標準橘
  static const Color thsr = Color(0xFFDC5321);

  /// 台鐵藍（台鐵 Logo 主色）
  static const Color tra = Color(0xFF003D74);

  /// YouBike 識別黃
  static const Color youBike = Color(0xFFFFB300);

  // ── 導覽插圖強調色（每頁一色，僅作裝飾） ─────────────────────
  static const Color accentBlue = brandBlue;
  static const Color accentTeal = Color(0xFF00A88F);
  static const Color accentOrange = Color(0xFFF28C28);
  static const Color accentViolet = Color(0xFF7C5CFC);

  // ── 地圖 / 圖表用的分類色（色盲友善、與底圖區隔） ─────────────
  static const List<Color> categorical = [
    Color(0xFF3B82F6),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEF4444),
    Color(0xFF14B8A6),
    Color(0xFFEC4899),
    Color(0xFF84CC16),
  ];

  /// 把識別色調整成可當文字色使用的版本：
  /// 淺色主題往黑色混合、深色主題往白色混合，直到對比 ≥ 4.5:1。
  static Color readableOn(Color brand, Color background) {
    final darkBg = background.computeLuminance() < 0.5;
    final target = darkBg ? Colors.white : Colors.black;
    var color = brand;
    for (var i = 0; i < 10 && _contrast(color, background) < 4.5; i++) {
      color = Color.lerp(color, target, 0.15)!;
    }
    return color;
  }

  /// 識別色當「放文字的色塊」（票頭、橫幅）時使用：原色上黑或白字已達
  /// 4.5:1 就用原色；否則把色塊加深到白字 ≥ 4.5:1。
  /// 例：高鐵橘 #DC5321 上白字 3.9:1、近黑字 4.3:1，都未達 AA。
  /// 前景色請搭配 `AppColors.onColor(legibleSurface(brand))`。
  static Color legibleSurface(Color brand) {
    final best = _contrast(brand, onBrand) > _contrast(brand, _nearBlack)
        ? _contrast(brand, onBrand)
        : _contrast(brand, _nearBlack);
    if (best >= 4.5) return brand;
    return readableOn(brand, onBrand);
  }

  /// 與 `AppColors.onColor` 的深色前景一致。
  static const Color _nearBlack = Color(0xFF1C1C1E);

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final hi = la > lb ? la : lb;
    final lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }
}
