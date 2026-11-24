import 'package:flutter/material.dart';

import '../../../../const/app_design_tokens.dart';
import '../../../../const/transit_brand_colors.dart';
import '../../../../core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';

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
          icon: Icons.hub_rounded,
          accent: TransitBrandColors.accentBlue,
          modes: [
            l10n.transportBus,
            l10n.transportMetro,
            l10n.transportTra,
            l10n.transportThsr,
            l10n.transportAviation,
          ],
        ),
        _OnboardingContent(
          eyebrow: l10n.onboardingEyebrow2,
          title: l10n.onboardingTitle2,
          description: l10n.onboardingBody2,
          icon: Icons.radar_rounded,
          accent: TransitBrandColors.accentTeal,
          modes: [
            l10n.onboardingTagArrivals,
            l10n.transportYoubike,
            l10n.onboardingTagRoadAlerts,
          ],
        ),
        _OnboardingContent(
          eyebrow: l10n.onboardingEyebrow3,
          title: l10n.onboardingTitle3,
          description: l10n.onboardingBody3,
          icon: Icons.route_rounded,
          accent: TransitBrandColors.accentOrange,
          modes: [
            l10n.onboardingTagRoutePlanning,
            l10n.onboardingTagTransfers,
            l10n.onboardingTagGpsNavigation,
          ],
        ),
        _OnboardingContent(
          eyebrow: l10n.onboardingEyebrow4,
          title: l10n.onboardingTitle4,
          description: l10n.onboardingBody4,
          icon: Icons.bookmark_added_rounded,
          accent: TransitBrandColors.accentViolet,
          modes: [
            l10n.onboardingTagFavoriteRoutes,
            l10n.onboardingTagPreferences,
            l10n.onboardingTagNotifications,
          ],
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
    _pageController.animateToPage(
      page,
      duration: reducedMotion ? Duration.zero : AppMotion.normal,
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
                  if (!isLastPage)
                    TextButton(
                      onPressed: _complete,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(64, 44),
                      ),
                      child: Text(
                        l10n.commonSkip,
                        style: TextStyle(color: colors.onSurfaceVariant),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      pages.length,
                      (index) => Semantics(
                        label:
                            l10n.commonPageIndicator(index + 1, pages.length),
                        selected: index == _currentPage,
                        child: AnimatedContainer(
                          duration: AppMotion.of(context, AppMotion.normal),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: index == _currentPage ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: index == _currentPage
                                ? content.accent
                                : colors.outlineVariant,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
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
                ],
              ),
            ),
          ],
        ),
      ),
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
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
      child: Column(
        children: [
          Semantics(
            label: '${content.eyebrow}：${content.title.replaceAll('\n', '')}',
            image: true,
            child: _TransitIllustration(content: content),
          ),
          const SizedBox(height: 28),
          Text(
            content.eyebrow,
            style: theme.textTheme.labelLarge?.copyWith(
              // 識別色當文字色時調整到 4.5:1 以上（淺色主題的橘色原本只有 2.6:1）。
              color:
                  TransitBrandColors.readableOn(content.accent, colors.surface),
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineLarge?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            content.description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransitIllustration extends StatelessWidget {
  const _TransitIllustration({required this.content});

  final _OnboardingContent content;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: content.accent.withValues(alpha: 0.1),
        borderRadius: AppRadius.roundedXl,
        border: Border.all(color: content.accent.withValues(alpha: 0.15)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 28,
            right: 28,
            top: 54,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var index = 0; index < 5; index++)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: content.accent.withValues(
                        alpha: index.isEven ? 0.9 : 0.35,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 40,
            right: 40,
            top: 58,
            child: Divider(
              color: content.accent.withValues(alpha: 0.3),
              thickness: 2,
            ),
          ),
          Container(
            width: 126,
            height: 126,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surface,
              boxShadow: [
                BoxShadow(
                  color: content.accent.withValues(alpha: 0.2),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(content.icon, size: 64, color: content.accent),
          ),
          Positioned(
            bottom: 28,
            left: 24,
            right: 24,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: content.modes
                  .map(
                    (mode) => Chip(
                      label: Text(mode),
                      backgroundColor: colors.surface,
                      side: BorderSide.none,
                      labelStyle: TextStyle(
                        color: colors.onSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingContent {
  const _OnboardingContent({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    required this.modes,
  });

  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;
  final Color accent;
  final List<String> modes;
}
