import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:taiwantong_maps/taiwantong_maps.dart';

/// 聚合點圖示：實心圓 + 白色外框 + 數字，畫成 PNG 給地圖頁（[BitmapDescriptor.bytes]）。
///
/// 產生是非同步的；還沒畫好時用 [placeholder]（同色圓點），畫好後由呼叫端重建。
class ClusterIconCache {
  ClusterIconCache({required this.color, required this.textColor});

  final Color color;
  final Color textColor;
  final Map<String, BitmapDescriptor> _icons = {};
  final Set<String> _pending = {};

  static const double _logicalSize = 40;

  BitmapDescriptor? operator [](String label) => _icons[label];

  BitmapDescriptor get placeholder =>
      BitmapDescriptor.circle(radius: 14, color: color);

  /// 補畫缺少的圖示；全部完成後呼叫 [onReady]（若有新圖示）。
  void ensure(Iterable<String> labels, VoidCallback onReady) {
    final missing =
        labels.where((l) => !_icons.containsKey(l) && _pending.add(l)).toList();
    if (missing.isEmpty) return;
    unawaited(Future.wait(missing.map(_render)).then((_) => onReady(),
        onError: (Object _) {
      // 畫圖失敗（例如測試環境沒有真正的繪圖引擎）：保留圓點占位。
    }));
  }

  Future<void> _render(String label) async {
    const ratio = 3.0;
    const size = _logicalSize * ratio;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const c = Offset(size / 2, size / 2);
    canvas.drawCircle(c, size / 2, Paint()..color = Colors.white);
    canvas.drawCircle(c, size / 2 - 3 * ratio, Paint()..color = color);
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: textColor,
          fontSize: (label.length > 3 ? 11 : 14) * ratio,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    final image =
        await recorder.endRecording().toImage(size.toInt(), size.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    _pending.remove(label);
    if (bytes == null) return;
    _icons[label] = BitmapDescriptor.bytes(bytes.buffer.asUint8List(),
        width: _logicalSize,
        height: _logicalSize,
        anchor: const Offset(_logicalSize / 2, _logicalSize / 2));
  }
}
