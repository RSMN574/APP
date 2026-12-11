import 'package:flutter/material.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/const/app_design_tokens.dart';
import 'package:com.rsmn574.app/design_system/components/app_components.dart'
    show showAppDialog;

class bubble extends StatelessWidget {
  final String plateNum;

  const bubble({
    super.key,
    required this.plateNum,
  });

  @override
  Widget build(BuildContext context) {
    if (plateNum.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        showAppDialog(
          context,
          title: context.l10n.busPlateDetailsTitle,
          content: SelectableText(plateNum),
          confirmLabel: context.l10n.commonClose,
          showCancel: false,
        );
      },
      child: Container(
        constraints: const BoxConstraints(maxWidth: 120),
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          // 車牌標籤：使用次要容器色，淺/深色主題都有足夠對比。
          color: Theme.of(context).colorScheme.secondaryContainer,
        ),
        child: Text(
          plateNum,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSecondaryContainer,
            fontSize: AppTypography.bodyMedium,
          ),
        ),
      ),
    );
  }
}
