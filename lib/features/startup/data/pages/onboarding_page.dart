import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/transit/arrival_status.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/features/settings/data/pages/legal_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.onCompleted,
  });

  final Future<void> Function() onCompleted;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pageController = PageController();
  int _currentPage = 0;
  bool _isSubmitting = false;

  static const int _pageCount = 4;

  /// 文字依目前語言產生；切換語言時頁面會重建。
  static List<_OnboardingContent> _buildPages(AppLocalizations l10n) => [
        _OnboardingContent(
          eyebrow: l10n.onboardingEyebrow1,
          title: l10n.onboardingTitle1,
          description: l10n.onboardingBody1,
          accent: TransitBrandColors.accentBlue,
          preview: const _HomeGridPreview(),
        ),
        _OnboardingContent(
          eyebrow: l10n.onboardingEyebrow2,
          title: l10n.onboardingTitle2,
          description: l10n.onboardingBody2,
          accent: TransitBrandColors.accentTeal,
          preview: const _LiveArrivalPreview(),
        ),
        _OnboardingContent(
          eyebrow: l10n.onboardingEyebrow3,
          title: l10n.onboardingTitle3,
          description: l10n.onboardingBody3,
          accent: TransitBrandColors.accentOrange,
          preview: const _TripPlanPreview(),
        ),
        _OnboardingContent(
          eyebrow: l10n.onboardingEyebrow4,
          title: l10n.onboardingTitle4,
          description: l10n.onboardingBody4,
          accent: TransitBrandColors.accentViolet,
          preview: const _FavoritesPreview(),
        ),
      ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      await widget.onCompleted();
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _next() {
    if (_currentPage == _pageCount - 1) {
      _complete();
      return;
    }
    _animateToPage(_currentPage + 1);
  }

  void _previous() {
    if (_currentPage == 0) return;
    _animateToPage(_currentPage - 1);
  }

  void _animateToPage(int page) {
    final reducedMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    // 減少動態時直接跳頁：animateToPage 的長度為 0 會觸發
    // DrivenScrollActivity 的 assert（Debug 例外）。
    if (reducedMotion) {
      _pageController.jumpToPage(page);
      return;
    }
    _pageController.animateToPage(
      page,
      duration: AppMotion.normal,
      curve: AppMotion.standard,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final pages = _buildPages(l10n);
    final content = pages[_currentPage];
    final isLastPage = _currentPage == _pageCount - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Row(
                children: [
                  // 英文字標較長，小螢幕/大字級時讓字標縮短，而不是擠出「略過」。
                  const Expanded(child: _Wordmark()),
                  // 最後一頁隱藏「略過」但保留空間，頂部列高度不變，
                  // 插圖卡片才不會在最後一頁往上跳。
                  Visibility(
                    visible: !isLastPage,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: TextButton(
                      onPressed: isLastPage ? null : _complete,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(64, 44),
                      ),
                      child: Text(
                        l10n.commonSkip,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) => _OnboardingSlide(
                  content: pages[index],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                children: [
                  // 頁碼：設計系統 AppPageIndicator（目前頁用該頁強調色）。
                  AppPageIndicator(
                    count: pages.length,
                    index: _currentPage,
                    activeColor: content.accent,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      if (_currentPage > 0)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _previous,
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: Text(l10n.commonBack),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                            ),
                          ),
                        ),
                      if (_currentPage > 0) const SizedBox(width: 12),
                      Expanded(
                        flex: _currentPage == 0 ? 1 : 2,
                        child: FilledButton.icon(
                          onPressed: _isSubmitting ? null : _next,
                          icon: _isSubmitting
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: AppInlineLoading(
                                    strokeWidth: 2,
                                    color: colors.onPrimary,
                                  ),
                                )
                              : Icon(
                                  isLastPage
                                      ? Icons.check_rounded
                                      : Icons.arrow_forward_rounded,
                                ),
                          label: Text(isLastPage
                              ? l10n.commonGetStarted
                              : l10n.commonNext),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const _LegalNotice(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 「繼續使用即表示同意隱私權政策與服務條款」，兩者皆可點開全文。
/// 「略過」與「開始使用」都會完成導覽，所以每一頁都顯示。
class _LegalNotice extends StatelessWidget {
  const _LegalNotice();

  void _open(BuildContext context, LegalSection section) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LegalPage(section: section)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final textStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final linkStyle = TextButton.styleFrom(
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: theme.textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w700,
        decoration: TextDecoration.underline,
      ),
    );

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.onboardingLegalPrefix, style: textStyle),
        TextButton(
          style: linkStyle,
          onPressed: () => _open(context, LegalSection.privacy),
          child: Text(l10n.settingsPrivacyPolicy),
        ),
        Text(l10n.onboardingLegalAnd, style: textStyle),
        TextButton(
          style: linkStyle,
          onPressed: () => _open(context, LegalSection.terms),
          child: Text(l10n.settingsTermsOfService),
        ),
      ],
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: TransitBrandColors.brandGradient,
            ),
          ),
          child: const Icon(
            Icons.alt_route_rounded,
            color: TransitBrandColors.onBrand,
            size: AppSizes.iconMd,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            context.l10n.appTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
          ),
        ),
      ],
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.content});

  final _OnboardingContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: context.l10n.onboardingSlideSemantics(
              content.eyebrow,
              content.title.replaceAll('\n', ''),
            ),
            container: true,
            excludeSemantics: true,
            child: _ScreenPreview(child: content.preview),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            content.title,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: c.textPrimary,
              fontWeight: FontWeight.w800,
              height: AppTypography.headingHeight,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            content.description,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: c.textSecondary,
              height: AppTypography.bodyHeight,
            ),
          ),
        ],
      ),
    );
  }
}

/// App 真實畫面的縮小預覽：用實際頁面所用的元件與示範資料組成，
/// 深淺色與語系會跟著切換；不可點擊、不朗讀內容（外層有整體描述）。
class _ScreenPreview extends StatelessWidget {
  const _ScreenPreview({required this.child});

  final Widget child;

  static const double _height = 300;
  static const double _fade = 40;

  /// 預覽內容的最小排版寬度（一般手機寬）；窄螢幕時等比例縮小，
  /// 真實元件才不會因為空間不足而溢出。
  static const double _minContentWidth = 360;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final background = Theme.of(context).scaffoldBackgroundColor;
    return Container(
      height: _height,
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.roundedXl,
        border: Border.all(color: c.border, width: AppSizes.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: IgnorePointer(
        child: ExcludeSemantics(
          // 底部淡出：內容超出預覽高度時像畫面還能往下捲，而不是被硬切。
          // dstIn 只看透明度，顏色本身不影響結果。
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [background, background.withValues(alpha: 0)],
              stops: [1 - _fade / rect.height, 1],
            ).createShader(rect),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final contentWidth =
                    width < _minContentWidth ? _minContentWidth : width;
                final scale = width / contentWidth;
                // 預覽是縮小的畫面：不跟系統字級放大（標題與說明仍會放大）。
                return MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.noScaling),
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: contentWidth,
                    maxWidth: contentWidth,
                    minHeight: 0,
                    maxHeight: double.infinity,
                    child: Transform.scale(
                      scale: scale,
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: child,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// 第 1 頁：首頁交通入口（與 `TransportGrid` 相同的圖示與配色）。
class _HomeGridPreview extends StatelessWidget {
  const _HomeGridPreview();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = [
      ('assets/icons/airplane-outline.svg', l10n.text_589),
      ('assets/icons/tram.svg', l10n.text_585),
      ('assets/icons/bus-outline.svg', l10n.text_588),
      ('assets/icons/subway-outline.svg', l10n.text_587),
      ('assets/icons/train-outline.svg', l10n.text_586),
      ('assets/icons/bicycle-outline.svg', l10n.transportYoubike),
      ('assets/icons/bus-outline.svg', l10n.text_590),
      ('assets/icons/parking.svg', l10n.text_497),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          decoration: SurfaceDecoration.cardShadow(context),
          child: Column(
            children: [
              for (var row = 0; row < entries.length; row += 4)
                Padding(
                  padding: EdgeInsets.only(top: row == 0 ? 0 : AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (icon, label) in entries.skip(row).take(4))
                        Expanded(
                          child: _HomeGridCell(icon: icon, label: label),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xs,
          ),
          child: Column(
            children: [
              AppDepartureRow(
                time: '08:15',
                destination: l10n.onboardingDemoKaohsiung,
                trainLabel: '${l10n.onboardingDemoTzeChiang} 123',
                delayMinutes: 0,
              ),
              const AppDivider(),
              AppDepartureRow(
                time: '08:21',
                destination: l10n.onboardingDemoZuoying,
                trainLabel: '815',
                operator: AppTransitOperator.thsr,
                delayMinutes: 0,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeGridCell extends StatelessWidget {
  const _HomeGridCell({required this.icon, required this.label});

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: c.infoContainer,
            shape: BoxShape.circle,
          ),
          child: SvgPicture.asset(
            icon,
            width: 26,
            height: 26,
            colorFilter: ColorFilter.mode(c.info, BlendMode.srcIn),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

/// 第 2 頁：站牌即時到站＋YouBike 站點（附近站點頁的卡片）。
class _LiveArrivalPreview extends StatelessWidget {
  const _LiveArrivalPreview();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        AppStopCard(
          name: l10n.onboardingDemoStopCityHall,
          distanceLabel: l10n.distanceMeters('120'),
          arrivals: [
            AppStopArrival(
              route: '307',
              destination: l10n.onboardingDemoToBanqiao,
              status: ArrivalStatus.arriving,
              label: l10n.text_316,
            ),
            AppStopArrival(
              route: '262',
              destination: l10n.onboardingDemoToSongshanAirport,
              status: ArrivalStatus.minutes,
              label: l10n.nearStopMinutes('6'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppYouBikeStationCard(
          name: l10n.onboardingDemoYoubikeStation,
          availableBikes: 12,
          availableDocks: 8,
          distanceLabel: l10n.distanceMeters('80'),
        ),
      ],
    );
  }
}

/// 第 3 頁：路線規劃結果（行程摘要卡）。
class _TripPlanPreview extends StatelessWidget {
  const _TripPlanPreview();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTripSummary(
          departTime: '08:12',
          arriveTime: '08:49',
          durationMinutes: 37,
          legs: [
            AppTripLeg(operator: AppTransitOperator.bus, label: '307'),
            AppTripLeg(operator: AppTransitOperator.metro, label: 'BL'),
          ],
          fare: 'NT\$45',
        ),
        SizedBox(height: AppSpacing.md),
        AppTripSummary(
          departTime: '08:20',
          arriveTime: '09:31',
          durationMinutes: 71,
          legs: [
            AppTripLeg(operator: AppTransitOperator.metro, label: 'BL'),
            AppTripLeg(operator: AppTransitOperator.thsr, label: '815'),
          ],
          fare: 'NT\$725',
        ),
      ],
    );
  }
}

/// 第 4 頁：收藏的路線（路線卡＋已收藏星號）。
class _FavoritesPreview extends StatelessWidget {
  const _FavoritesPreview();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final star = AppFavoriteButton(isFavorite: true, onChanged: (_) {});
    return Column(
      children: [
        AppRouteCard(
          route: '307',
          origin: l10n.onboardingDemoTaipeiMain,
          destination: l10n.onboardingDemoStopCityHall,
          trailing: star,
        ),
        const SizedBox(height: AppSpacing.md),
        AppRouteCard(
          route: 'BL',
          operator: AppTransitOperator.metro,
          origin: l10n.onboardingDemoStopCityHall,
          destination: l10n.onboardingDemoTaipeiMain,
          trailing: star,
        ),
        const SizedBox(height: AppSpacing.md),
        AppRouteCard(
          route: '151',
          origin: l10n.onboardingDemoThsrTaichung,
          destination: l10n.onboardingDemoFengChia,
          trailing: star,
        ),
      ],
    );
  }
}

class _OnboardingContent {
  const _OnboardingContent({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.accent,
    required this.preview,
  });

  /// 只用於朗讀描述（畫面上不顯示）。
  final String eyebrow;
  final String title;
  final String description;

  /// 頁碼指示的強調色。
  final Color accent;
  final Widget preview;
}
