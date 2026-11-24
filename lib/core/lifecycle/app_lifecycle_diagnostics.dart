import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';

/// Processes lifecycle diagnostics without changing app behavior.
class AppLifecycleDiagnostics with WidgetsBindingObserver {
  AppLifecycleDiagnostics._();

  static final AppLifecycleDiagnostics instance = AppLifecycleDiagnostics._();

  AppLifecycleState _state = AppLifecycleState.resumed;
  bool _initialized = false;
  bool _splashVisible = false;
  String _route = '/';
  String _providerState = 'unknown';
  String _apiState = 'idle';
  String _gpsState = 'unknown';
  int _eventSequence = 0;
  AppLifecycleState? _lastLifecycleState;
  int _resumeSequence = 0;

  AppLifecycleState get state => _state;
  int get eventSequence => _eventSequence;
  bool get splashVisible => _splashVisible;
  String get route => _route;

  void initialize() {
    if (_initialized) return;
    _initialized = true;
    final binding = WidgetsBinding.instance;
    _state = binding.lifecycleState ?? _state;
    binding.addObserver(this);
    log('service initialized', fields: 'state=$_state');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_lastLifecycleState == state) return;
    _lastLifecycleState = state;
    _state = state;
    _eventSequence++;
    log('lifecycle state changed',
        fields: 'event=$_eventSequence state=$state');
    if (state == AppLifecycleState.resumed) {
      _resumeSequence++;
      resumeReceived(_resumeSequence);
    }
  }

  int get currentResumeId => _resumeSequence;

  void resumeReceived(int resumeId) {
    log('resumed received', fields: 'resumeId=$resumeId event=$_eventSequence');
  }

  void logResumeStage(
    int resumeId,
    String stage, {
    int? elapsedMs,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final fields = <String>[
      'resumeId=$resumeId',
      'event=$_eventSequence',
      if (elapsedMs != null) 'elapsedMs=$elapsedMs',
      'stage=$stage',
      if (error != null) 'error=${error.runtimeType}:$error',
      if (stackTrace != null) 'stackTrace=$stackTrace',
    ].join(' ');
    log('resume stage', fields: fields);
  }

  void setSplashVisible(bool visible) {
    _splashVisible = visible;
    log(visible ? 'splash waiting' : 'splash hidden');
  }

  void setRoute(String route) {
    _route = route;
    log('route changed', fields: 'route=$route');
  }

  void setProviderState(String state) {
    _providerState = state;
  }

  void setApiState(String state) {
    _apiState = state;
  }

  void setGpsState(String state) {
    _gpsState = state;
  }

  void log(String event, {String fields = ''}) {
    final timestamp = DateTime.now().toIso8601String();
    final diagnostics = <String>[
      'timestamp=$timestamp',
      'event=$_eventSequence',
      'lifecycle=${_state.name}',
      'splash=$_splashVisible',
      'route=$_route',
      'provider=$_providerState',
      'api=$_apiState',
      'gps=$_gpsState',
      if (fields.isNotEmpty) fields,
    ].join(' ');
    debugPrint('[LIFECYCLE] $event $diagnostics');
    developer.log(diagnostics, name: 'Lifecycle', error: event);
  }
}

class AppLifecycleRouteObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    AppLifecycleDiagnostics.instance
        .setRoute(route.settings.name ?? route.runtimeType.toString());
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute != null) {
      AppLifecycleDiagnostics.instance
          .setRoute(newRoute.settings.name ?? newRoute.runtimeType.toString());
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) {
      AppLifecycleDiagnostics.instance.setRoute(
          previousRoute.settings.name ?? previousRoute.runtimeType.toString());
    }
  }
}
