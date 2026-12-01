/// 可前進的測試時鐘：注入 LifecycleCoordinator 等以 `DateTime Function()` 取得時間的元件，
/// 讓測試能模擬「在背景 15 分鐘」而不需真的等待。
class TestClock {
  TestClock._();
  static final TestClock instance = TestClock._();

  Duration _offset = Duration.zero;

  DateTime now() => DateTime.now().add(_offset);

  void advance(Duration d) => _offset += d;

  void reset() => _offset = Duration.zero;
}
