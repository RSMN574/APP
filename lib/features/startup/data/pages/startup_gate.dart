import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/lifecycle/app_lifecycle_diagnostics.dart';
import '../../../../core/localization/l10n.dart';
import '../repositories/onboarding_repository.dart';
import '../state/startup_provider.dart';
import 'onboarding_page.dart';
import 'splash_page.dart';

class StartupGate extends StatelessWidget {
  const StartupGate({
    super.key,
    required this.home,
  });

  final Widget home;

  @override
  Widget build(BuildContext context) {
    AppLifecycleDiagnostics.instance.setProviderState('startup_gate_created');
    final reducedMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return ChangeNotifierProvider(
      create: (_) => StartupProvider(
        minimumSplashDuration: reducedMotion
            ? SplashPage.minimumVisibleReducedMotion
            : SplashPage.minimumVisible,
      )..load(),
      child: _StartupContent(home: home),
    );
  }
}

class _StartupContent extends StatelessWidget {
  const _StartupContent({required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    final startup = context.watch<StartupProvider>();

    if (startup.loadError != null) {
      AppLifecycleDiagnostics.instance.log('startup showing retry screen',
          fields: 'error=${startup.loadError.runtimeType}');
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 48),
                const SizedBox(height: 16),
                Text(context.l10n.startupLoadFailedTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(context.l10n.startupLoadFailedBody,
                    textAlign: TextAlign.center),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: startup.isLoading ? null : startup.retryLoad,
                  child: Text(context.l10n.commonRetry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (startup.isLoading) {
      AppLifecycleDiagnostics.instance.setSplashVisible(true);
      return const SplashPage();
    }
    AppLifecycleDiagnostics.instance.setSplashVisible(false);
    if (startup.shouldShowOnboarding) {
      return OnboardingPage(
        onCompleted: startup.completeOnboarding,
      );
    }
    return home;
  }
}

class OnboardingLauncher {
  const OnboardingLauncher._();

  static Future<void> open(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OnboardingPage(
          onCompleted: () async {
            await const OnboardingRepository().markOnboardingCompleted();
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}
