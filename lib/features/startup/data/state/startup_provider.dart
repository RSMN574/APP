import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/lifecycle/app_lifecycle_diagnostics.dart';
import '../repositories/onboarding_repository.dart';

class StartupProvider extends ChangeNotifier {
  StartupProvider({
    OnboardingRepository? repository,
    this.minimumSplashDuration = const Duration(milliseconds: 450),
    this.loadTimeout = const Duration(seconds: 3),
  }) : _repository = repository ?? const OnboardingRepository();

  final Duration minimumSplashDuration;
  final Duration loadTimeout;

  final OnboardingRepository _repository;

  bool _isLoading = true;
  bool _shouldShowOnboarding = false;
  bool _isCompleting = false;
  bool _disposed = false;
  Object? _loadError;

  bool get isLoading => _isLoading;
  bool get shouldShowOnboarding => _shouldShowOnboarding;
  bool get isCompleting => _isCompleting;
  Object? get loadError => _loadError;

  Future<void> load() async {
    if (_disposed || !_isLoading) return;

    _loadError = null;
    AppLifecycleDiagnostics.instance.setProviderState('startup_loading');
    AppLifecycleDiagnostics.instance.log('startup load started');

    try {
      final minimumDurationFuture = Future<void>.delayed(minimumSplashDuration);
      final onboardingFuture = _repository
          .hasCompletedOnboarding()
          .then<bool?>((completed) => completed)
          .timeout(loadTimeout, onTimeout: () => null)
          .catchError((Object _) => null);

      final results = await Future.wait<dynamic>([
        onboardingFuture,
        minimumDurationFuture,
      ]);

      final onboardingCompleted = results.first as bool?;
      if (onboardingCompleted == null) {
        _loadError = TimeoutException(
          'Onboarding preferences read timed out',
          loadTimeout,
        );
        _shouldShowOnboarding = false;
      } else {
        _shouldShowOnboarding = !onboardingCompleted;
      }
      AppLifecycleDiagnostics.instance.log('startup onboarding resolved',
          fields: 'showOnboarding=$_shouldShowOnboarding');
    } catch (error) {
      _loadError = error;
      _shouldShowOnboarding = false;
      AppLifecycleDiagnostics.instance
          .log('startup load failed; fallback home');
    } finally {
      _isLoading = false;
      AppLifecycleDiagnostics.instance.setProviderState('startup_ready');
      AppLifecycleDiagnostics.instance.log('startup load completed');
      _notifyListeners();
    }
  }

  Future<void> retryLoad() async {
    if (_disposed || _isLoading) return;
    _isLoading = true;
    _loadError = null;
    _notifyListeners();
    await load();
  }

  Future<void> completeOnboarding() async {
    if (_disposed || _isCompleting) return;

    _isCompleting = true;
    _notifyListeners();
    try {
      await _repository.markOnboardingCompleted();
      _shouldShowOnboarding = false;
    } finally {
      _isCompleting = false;
      _notifyListeners();
    }
  }

  void _notifyListeners() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
