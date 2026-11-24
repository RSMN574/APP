import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:com.rsmn574.app/features/startup/data/repositories/onboarding_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:com.rsmn574.app/features/startup/data/state/startup_provider.dart';
import 'package:com.rsmn574.app/core/lifecycle/app_lifecycle_diagnostics.dart';
import 'package:flutter/widgets.dart';

class _HangingOnboardingRepository extends OnboardingRepository {
  @override
  Future<bool> hasCompletedOnboarding() => Completer<bool>().future;
}

class _FailingOnboardingRepository extends OnboardingRepository {
  @override
  Future<bool> hasCompletedOnboarding() =>
      Future<bool>.error(StateError('preferences unavailable'));

  @override
  Future<void> markOnboardingCompleted() => Future<void>.value();
}

void main() {
  group('OnboardingRepository', () {
    late OnboardingRepository repository;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repository = OnboardingRepository();
    });

    test('defaults to showing onboarding for a new installation', () async {
      expect(await repository.hasCompletedOnboarding(), isFalse);
    });

    test('persists and clears onboarding completion', () async {
      await repository.markOnboardingCompleted();
      expect(await repository.hasCompletedOnboarding(), isTrue);

      await repository.resetOnboarding();
      expect(await repository.hasCompletedOnboarding(), isFalse);
    });
  });

  test('lifecycle diagnostics deduplicates repeated identical states', () {
    final diagnostics = AppLifecycleDiagnostics.instance;
    final before = diagnostics.eventSequence;
    diagnostics.didChangeAppLifecycleState(AppLifecycleState.hidden);
    diagnostics.didChangeAppLifecycleState(AppLifecycleState.hidden);
    expect(diagnostics.eventSequence, before + 1);
  });

  group('StartupProvider lifecycle fallback', () {
    test('storage failure still exits loading state', () async {
      final provider = StartupProvider(
        repository: _FailingOnboardingRepository(),
        minimumSplashDuration: Duration.zero,
      );

      await provider.load();

      expect(provider.isLoading, isFalse);
      expect(provider.shouldShowOnboarding, isFalse);
      expect(provider.loadError, isNotNull);
      provider.dispose();
    });

    test('hanging preferences future exits loading state after timeout',
        () async {
      final provider = StartupProvider(
        repository: _HangingOnboardingRepository(),
        minimumSplashDuration: Duration.zero,
        loadTimeout: const Duration(milliseconds: 20),
      );

      await provider.load();

      expect(provider.isLoading, isFalse);
      expect(provider.shouldShowOnboarding, isFalse);
      expect(provider.loadError, isNotNull);
      provider.dispose();
    });

    test('normal onboarding state is preserved', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = StartupProvider(
        repository: const OnboardingRepository(),
        minimumSplashDuration: Duration.zero,
      );

      await provider.load();

      expect(provider.isLoading, isFalse);
      expect(provider.shouldShowOnboarding, isTrue);
      expect(provider.loadError, isNull);
      provider.dispose();
    });
  });
}
