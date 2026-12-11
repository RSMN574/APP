import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../design_system/design_system.dart';
import '../localization/l10n.dart';
import 'app_restarter.dart';
import 'code_push_controller.dart';

/// 熱更新修補下載完成時，以 SnackBar 提示「重新啟動以套用」。
///
/// 放在 `MaterialApp.builder` 內（位於 ScaffoldMessenger 之下）；
/// 使用者關閉提示後本次啟動不再出現，設定頁仍可手動重新啟動。
class CodePushRestartPrompt extends StatefulWidget {
  const CodePushRestartPrompt(
      {super.key, required this.child, this.restarter = const AppRestarter()});

  final Widget child;
  final AppRestarter restarter;

  @override
  State<CodePushRestartPrompt> createState() => _CodePushRestartPromptState();
}

class _CodePushRestartPromptState extends State<CodePushRestartPrompt> {
  CodePushController? _controller;
  bool _showing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = context.read<CodePushController?>();
    if (identical(controller, _controller)) return;
    _controller?.removeListener(_onChanged);
    _controller = controller?..addListener(_onChanged);
    _onChanged();
  }

  void _onChanged() {
    final controller = _controller;
    if (controller == null || _showing || !controller.shouldPromptRestart) {
      return;
    }
    // 狀態可能在建構期間改變：延到這一幀結束再顯示。
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(controller));
  }

  void _show(CodePushController controller) {
    if (!mounted || _showing || !controller.shouldPromptRestart) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final l10n = context.l10n;
    _showing = true;
    showAppSnackBar(
      context,
      message: l10n.codePushReadyMessage,
      tone: AppTone.info,
      duration: AppMotion.snackBarLong,
      showCloseIcon: true,
      // 背景事件：排在使用者剛觸發的提示之後，不蓋掉它（與原本 showSnackBar 相同）。
      replaceCurrent: false,
      actionLabel: l10n.codePushRestartNow,
      onAction: () => restartForCodePush(
          messenger, l10n.codePushRestartFailed, widget.restarter),
    ).closed.then((reason) {
      _showing = false;
      if (reason != SnackBarClosedReason.action) {
        controller.dismissRestartPrompt();
      }
    });
  }

  @override
  void dispose() {
    _controller?.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// 重新啟動 App；失敗時以 SnackBar 請使用者手動重開。
Future<void> restartForCodePush(
  ScaffoldMessengerState messenger,
  String failedMessage, [
  AppRestarter restarter = const AppRestarter(),
]) async {
  try {
    await restarter.restart();
  } on PlatformException {
    messenger.showSnackBar(SnackBar(content: Text(failedMessage)));
  } on MissingPluginException {
    messenger.showSnackBar(SnackBar(content: Text(failedMessage)));
  }
}
