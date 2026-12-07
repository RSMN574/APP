import 'package:com.rsmn574.app/core/lifecycle/lifecycle_coordinator.dart';
import 'package:com.rsmn574.app/core/widgets/app_custom_bar.dart';
import 'package:flutter/material.dart';
import 'package:com.rsmn574.app/features/notification/data/state/notification_provider.dart';
import 'package:provider/provider.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/const/app_colors.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';
import 'package:com.rsmn574.app/core/widgets/app_error_view.dart';

class NotificationPage extends StatefulWidget {
  @override
  _NotificationPageState createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage>
    implements LifecycleAware {
  List<Map<String, String>> get notifications => context
      .watch<NotificationProvider>()
      .items
      .map((item) => item.toMap())
      .toList();

  LifecycleCoordinator? _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = context.read<LifecycleCoordinator>()..register(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NotificationProvider>().load();
    });
  }

  @override
  void dispose() {
    _lifecycle?.unregister(this);
    super.dispose();
  }

  @override
  void onAppBackground() {}

  // App 在背景時收到的推播由 FCM 背景 isolate 寫入資料庫，主 isolate 收不到寫入事件；
  // 回前景（例如點系統通知回到 App）時重新讀取，才看得到剛收到的訊息。
  @override
  void onAppForeground(Duration backgroundFor) {
    if (mounted) context.read<NotificationProvider>().load();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppCustomBar(
        title: AppLocalizations.of(context)!.text_435,
        centerTitle: true,
        // 「⋮ 更多選項」已移除（2026-11-24 稽核）：_showMoreOptions 是空函式，點了沒有反應，
        // NotificationProvider 也沒有可提供的操作（僅 load）。
      ),
      body: _buildBody(context),
    );
  }

  // 「讀取失敗」與「沒有通知」必須能區分：先前錯誤也顯示「暫無新通知」，
  // 資料庫讀取失敗時使用者會以為沒有收到推播。
  Widget _buildBody(BuildContext context) {
    final state = context.watch<NotificationProvider>().state;
    final items = notifications;
    if (state.isLoading && items.isEmpty) return const AppPageLoading();
    final error = state.hasError ? state.error : null;
    void retry() => context.read<NotificationProvider>().load();
    if (error != null && items.isEmpty) {
      return AppErrorView(error: error, onRetry: retry);
    }
    if (items.isEmpty) return _buildEmptyState(context);
    if (error == null) return _buildNotificationList();
    return Column(
      children: [
        AppErrorView(error: error, onRetry: retry, compact: true),
        Expanded(child: _buildNotificationList()),
      ],
    );
  }

  Widget _buildEmptyState(context) {
    final colorScheme = Theme.of(context).colorScheme;

    // 橫向或大字級時高度不足：改為可捲動。
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary,
                    colorScheme.primaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 60,
                color: colorScheme.onPrimary,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              AppLocalizations.of(context)!.text_436,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)!.text_437,
              style: TextStyle(
                fontSize: 16,
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                AppLocalizations.of(context)!.text_438,
                style: TextStyle(
                  color: colorScheme.onPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationList() {
    return Column(
      children: [
        // 標題欄
        _buildHeader(),
        const SizedBox(height: 8),
        // 通知列表
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: notifications.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return _buildNotificationCard(notification, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.filter_list_rounded,
              size: 20,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            AppLocalizations.of(context as BuildContext)!.text_439,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          Text(
            context.l10n.notificationCount(notifications.length),
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification, int index) {
    final colorScheme = Theme.of(context).colorScheme;
    final isUnread = notification['read'] == false;
    final notificationType = notification['type'] ?? 'info';

    return Transform.translate(
      offset: Offset(0, index * 0.5), // 微妙的層次感
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleNotificationTap(notification),
          borderRadius: BorderRadius.circular(20),
          splashColor: colorScheme.primary.withValues(alpha: 0.1),
          highlightColor: colorScheme.primaryContainer.withValues(alpha: 0.5),
          child: Container(
            padding: const EdgeInsets.all(0),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow
                      .withValues(alpha: isUnread ? 0.1 : 0.05),
                  blurRadius: isUnread ? 20 : 12,
                  offset: Offset(0, isUnread ? 6 : 3),
                ),
              ],
              border: isUnread
                  ? Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.2),
                      width: 1.5,
                    )
                  : null,
            ),
            child: Stack(
              children: [
                // 左側裝飾線
                if (isUnread)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 4,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary,
                            colorScheme.primary.withValues(alpha: 0.7),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                        ),
                      ),
                    ),
                  ),

                Padding(
                  padding: EdgeInsets.only(
                    left: isUnread ? 20 : 24,
                    right: 24,
                    top: 20,
                    bottom: 20,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 圖標區域
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: _getNotificationGradient(notificationType),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: _getNotificationColor(notificationType)
                                  .withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          _getNotificationIcon(notificationType),
                          size: 24,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(width: 16),

                      // 內容區域
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 標題和時間
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    notification['title']!,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: isUnread
                                          ? colorScheme.onSurface
                                          : colorScheme.onSurfaceVariant,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    notification['time']!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // 描述
                            Text(
                              notification['description']!,
                              style: TextStyle(
                                fontSize: 15,
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),

                            // 標籤和操作
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                // 類型標籤
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color:
                                        _getNotificationColor(notificationType)
                                            .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: _getNotificationColor(
                                              notificationType)
                                          .withOpacity(0.3),
                                    ),
                                  ),
                                  child: Text(
                                    _getNotificationTypeText(notificationType),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _getNotificationColor(
                                          notificationType),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                // 未讀標記
                                if (isUnread)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  LinearGradient _getNotificationGradient(String type) {
    final color = _getNotificationColor(type);
    return LinearGradient(
      colors: [
        color,
        color.withOpacity(0.8),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'warning':
        return context.appColors.warning;
      case 'error':
        return Theme.of(context).colorScheme.error;
      case 'success':
        return context.appColors.success;
      case 'promotion':
        return Theme.of(context).colorScheme.tertiary;
      case 'info':
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'warning':
        return Icons.warning_amber_rounded;
      case 'error':
        return Icons.error_outline_rounded;
      case 'success':
        return Icons.check_circle_outline_rounded;
      case 'promotion':
        return Icons.local_offer_rounded;
      case 'info':
      default:
        return Icons.info_outline_rounded;
    }
  }

  String _getNotificationTypeText(String type) {
    switch (type) {
      case 'warning':
        return AppLocalizations.of(context as BuildContext)!.text_440;
      case 'error':
        return AppLocalizations.of(context as BuildContext)!.text_441;
      case 'success':
        return AppLocalizations.of(context as BuildContext)!.text_442;
      case 'promotion':
        return AppLocalizations.of(context as BuildContext)!.text_443;
      case 'info':
      default:
        return AppLocalizations.of(context as BuildContext)!.text_444;
    }
  }

  void _handleNotificationTap(Map<String, dynamic> notification) {
    // 處理通知點擊
  }
}
