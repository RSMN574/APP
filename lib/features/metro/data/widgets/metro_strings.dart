import 'package:flutter/widgets.dart';

import '../../../../l10n/app_localizations.dart';
import '../services/metro_api_v2.dart';

/// 捷運功能字串。
///
/// 所有文字已移入 ARB（`metro*` key），這個類別只保留原本的 API，
/// 讓捷運頁面不必逐一改呼叫端；新程式可直接使用 `context.l10n.metroXxx`。
class MetroStrings {
  MetroStrings(this.locale) : _l = lookupAppLocalizations(locale);
  final Locale locale;
  final AppLocalizations _l;

  static MetroStrings of(BuildContext context) =>
      MetroStrings(Localizations.localeOf(context));

  bool get en => locale.languageCode == 'en';

  /// 清單分隔符號：中文「、」、英文「, 」。
  String get _listSeparator => en ? ', ' : '、';

  String get title => _l.metroTitle;
  String get tabMap => _l.metroTabMap;
  String get tabPlan => _l.metroTabPlan;
  String get tabLines => _l.metroTabLines;
  String get tabPlanEmpty => _l.metroTabPlanEmpty;
  String get pickRest => _l.metroPickRest;
  String get refresh => _l.metroRefresh;
  String get searchHint => _l.metroSearchHint;
  String get clear => _l.metroClear;
  String get allLines => _l.metroAllLines;
  String get retry => _l.metroRetry;
  String get loading => _l.metroLoading;
  String get emptyStations => _l.metroEmptyStations;
  String get emptySystem => _l.metroEmptySystem;
  String get zoomIn => _l.metroZoomIn;
  String get zoomOut => _l.metroZoomOut;
  String get resetView => _l.metroResetView;
  String get staleBanner => _l.metroStaleBanner;
  String get geometryLoading => _l.metroGeometryLoading;
  String get geometryFallback => _l.metroGeometryFallback;
  String get stationsNoPosition => _l.metroStationsNoPosition;
  String get openPlanHint => _l.metroOpenPlanHint;
  String get system => _l.metroSystem;
  String get coverShape => _l.metroCoverShape;
  String get coverNoShape => _l.metroCoverNoShape;
  String get coverNoFacility => _l.metroCoverNoFacility;
  String get coverNoTransfer => _l.metroCoverNoTransfer;
  String get address => _l.metroAddress;
  String get setStart => _l.metroSetStart;
  String get setEnd => _l.metroSetEnd;
  String get transferStation => _l.metroTransferStation;
  String get directions => _l.metroDirections;
  String get startPoint => _l.metroStartPoint;
  String get endPoint => _l.metroEndPoint;
  String get pickStart => _l.metroPickStart;
  String get pickEnd => _l.metroPickEnd;
  String get swap => _l.metroSwap;
  String get planHint => _l.metroPlanHint;
  String get noRoute => _l.metroNoRoute;
  String get quickPickInterchange => _l.metroQuickPickInterchange;
  String get crossSystemNote => _l.metroCrossSystemNote;
  String get derivedNote => _l.metroDerivedNote;
  String get noFareNote => _l.metroNoFareNote;
  String get showOnMap => _l.metroShowOnMap;
  String get transferSection => _l.metroTransferSection;
  String get sameSystemTransfer => _l.metroSameSystemTransfer;
  String get crossSystemTransfer => _l.metroCrossSystemTransfer;
  String get candidateLink => _l.metroCandidateLink;
  String get derivedLink => _l.metroDerivedLink;
  String get sqlLink => _l.metroSqlLink;
  String get onSite => _l.metroOnSite;
  String get noTransferLinks => _l.metroNoTransferLinks;
  String get facilities => _l.metroFacilities;
  String get noFacilityData => _l.metroNoFacilityData;
  String get noneListed => _l.metroNoneListed;
  String get elevators => _l.metroElevators;
  String get infoSpots => _l.metroInfoSpots;
  String get drinkingFountains => _l.metroDrinkingFountains;
  String get toilets => _l.metroToilets;
  String get stationMaps => _l.metroStationMaps;
  String get interiorMaps => _l.metroInteriorMaps;
  String get otherAccess => _l.metroOtherAccess;
  String lineCountLabel(int n) => _l.metroLineCountLabel(n);
  String stationCountLabel(int n) => _l.metroStationCountLabel(n);
  String coverFacility(int n, int total) => _l.metroCoverFacility(n, total);
  String coverTransfer(int n) => _l.metroCoverTransfer(n);
  String coverCandidates(int n) => _l.metroCoverCandidates(n);
  String dataVersion(String v) => _l.metroDataVersion(v);
  String towards(String terminal) => _l.metroTowards(terminal);
  String routeSummary(int stops, int transfers) =>
      _l.metroRouteSummary(stops, transfers);
  String routeSummaryShort(int stops, int transfers) =>
      _l.metroRouteSummaryShort(stops, transfers);
  String legLabel(int stops) => _l.metroLegLabel(stops);
  String intermediateStops(int n) => _l.metroIntermediateStops(n);
  String transferAt(String name) => _l.metroTransferAt(name);
  String distanceM(int m) => _l.metroDistanceM(m);
  String floor(String f) => _l.metroFloor(f);

  String errorMessage(MetroErrorKind? k) => switch (k) {
        MetroErrorKind.timeout => _l.metroErrorTimeout,
        MetroErrorKind.network => _l.metroErrorNetwork,
        MetroErrorKind.server => _l.metroErrorServer,
        MetroErrorKind.format => _l.metroErrorFormat,
        null => _l.metroErrorUnknown,
      };

  String coverageLine({
    required int total,
    required int facility,
    required int transfer,
    required bool shape,
  }) =>
      [
        _l.metroCoverageFacility(facility, total),
        _l.metroCoverageTransfer(transfer),
        shape ? _l.metroCoverageHasMap : _l.metroCoverageNoMap,
      ].join(' · ');

  String mergedNote(List<String> codes) =>
      _l.metroMergedNote(codes.join(_listSeparator));

  String interchangeLines(List<String> lines) =>
      _l.metroInterchangeLines(lines.join(_listSeparator));

  String modeLabel(String mode) => switch (mode) {
        'rail' => _l.metroModeRail,
        'bus' => _l.metroModeBus,
        'bike' => _l.metroModeBike,
        'parking' => _l.metroModeParking,
        'airport' => _l.metroModeAirport,
        _ => mode,
      };
}
