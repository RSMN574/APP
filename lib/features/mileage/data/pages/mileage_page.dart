import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:com.rsmn574.app/core/state/load_state.dart';
import 'package:com.rsmn574.app/design_system/design_system.dart';
import 'package:com.rsmn574.app/features/mileage/data/model/mileage_history_filter.dart';
import 'package:com.rsmn574.app/features/mileage/data/model/mileage_trip.dart';
import 'package:com.rsmn574.app/features/mileage/data/pages/mileage_history_page.dart';
import 'package:com.rsmn574.app/features/mileage/data/repositories/mileage_history_repository.dart';
import 'package:com.rsmn574.app/features/mileage/data/state/mileage_history_provider.dart';
import 'package:com.rsmn574.app/features/mileage/data/widgets/mileage_trip_tile.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import 'package:com.rsmn574.app/core/network/backend_client.dart';
import 'package:com.rsmn574.app/core/error/app_error_handler.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';

class MileagePage extends StatefulWidget {
  const MileagePage({super.key});

  @override
  State<MileagePage> createState() => _MileagePageState();
}

enum MileageTab { rail, flight }

class _MileagePageState extends State<MileagePage> {
  /// 主頁「最近紀錄」顯示筆數；其餘到歷史查詢頁瀏覽。
  static const int _recentLimit = 5;

  // 業者識別色（固定）；背景與文字色改由主題提供，深色模式才不會出現白底。
  static const Color _traColor = Color(0xFF2A5CAA);
  static const Color _hsrColor = TransitBrandColors.thsr;
  static const Color _flightColor = Color(0xFF1D9BF0);
  Color get _surfaceColor => Theme.of(context).colorScheme.surface;
  Color get _textPrimary => context.appColors.textPrimary;
  Color get _textSecondary => context.appColors.textSecondary;

  final DateFormat _dateFormat = DateFormat('yyyy/MM/dd HH:mm');
  final DateFormat _dateOnlyFormat = DateFormat('yyyy/MM/dd');
  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _trainNoController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _rawController = TextEditingController();
  final TextEditingController _flightAirlineController =
      TextEditingController();
  final TextEditingController _flightNoController = TextEditingController();
  final TextEditingController _flightDepartureController =
      TextEditingController();
  final TextEditingController _flightArrivalController =
      TextEditingController();
  final TextEditingController _flightDistanceController =
      TextEditingController();
  final TextEditingController _flightNoteController = TextEditingController();
  final TextEditingController _flightDateController = TextEditingController();

  MileageKind _selectedOperator = MileageKind.tra;
  MileageTab _selectedTab = MileageTab.rail;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _timeController.text = _dateFormat.format(DateTime.now());
    _flightDateController.text = _dateOnlyFormat.format(DateTime.now());
    // 紀錄由 MileageHistoryProvider 管理（本機 sqflite＋登入後合併雲端）；
    // 延到第一幀之後載入，避免在 build 期間 notifyListeners。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<MileageHistoryProvider>();
      if (vm.records.status == ViewState.initial) unawaited(vm.load());
    });
  }

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    _trainNoController.dispose();
    _timeController.dispose();
    _rawController.dispose();
    _flightAirlineController.dispose();
    _flightNoController.dispose();
    _flightDepartureController.dispose();
    _flightArrivalController.dispose();
    _flightDistanceController.dispose();
    _flightNoteController.dispose();
    _flightDateController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final vm = context.read<MileageHistoryProvider>();
    await vm.pullFromCloud();
    await vm.load();
  }

  /// 寫入紀錄；雲端失敗時本機已保存，以 [cloudFailedMessage] 提示。
  /// 本機寫入成功回傳 true。
  Future<bool> _save(MileageTrip trip, String cloudFailedMessage) async {
    final l10n = context.l10n;
    try {
      await context.read<MileageHistoryProvider>().add(trip);
      return true;
    } on MileageCloudSyncException {
      if (mounted) _showMessage(cloudFailedMessage, tone: AppTone.warning);
      return true;
    } on Exception {
      if (mounted) _showMessage(l10n.mileageSaveFailed, tone: AppTone.danger);
      return false;
    }
  }

  Future<void> _openScanner() async {
    final rawValue = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const RailQrScannerPage()),
    );
    if (rawValue == null || rawValue.trim().isEmpty) return;
    _rawController.text = rawValue.trim();
    final parsed = RailQrParser.parse(rawValue);
    _originController.text = parsed.origin ?? '';
    _destinationController.text = parsed.destination ?? '';
    _trainNoController.text = parsed.trainNo ?? '';
    setState(() {
      _selectedOperator = parsed.operator ?? _selectedOperator;
    });
    if (parsed.origin != null && parsed.destination != null) {
      await _addRecord();
    } else {
      if (!mounted) return;
      _showMessage(context.l10n.mileageQrRead);
    }
  }

  Future<void> _addRecord() async {
    final origin = _originController.text.trim();
    final destination = _destinationController.text.trim();
    final trainNo = _trainNoController.text.trim();
    final timeStr = _timeController.text.trim();

    if (origin.isEmpty || destination.isEmpty) {
      _showMessage(context.l10n.mileageEnterStations);
      return;
    }
    if (origin == destination) {
      _showMessage(context.l10n.mileageSameStations);
      return;
    }
    if (trainNo.isEmpty) {
      _showMessage(context.l10n.mileageEnterTrainNo);
      return;
    }
    if (timeStr.isEmpty) {
      _showMessage(context.l10n.mileageEnterTime);
      return;
    }

    DateTime? travelTime;
    try {
      travelTime = _dateFormat.parse(timeStr);
    } catch (e) {
      _showMessage(context.l10n.mileageTimeFormatError);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final double distance;
      try {
        distance =
            await _calculateMileage(origin, destination, _selectedOperator);
      } on Object catch (_) {
        // 站名查無、後端失敗或座標格式錯誤都無法算出里程，不寫入紀錄。
        if (mounted) _showMessage(context.l10n.mileageCalcFailed);
        return;
      }
      if (!mounted) return;
      final trip = MileageTrip(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        kind: _selectedOperator,
        origin: origin,
        destination: destination,
        number: trainNo,
        distanceKm: distance,
        rawQr: _rawController.text.trim(),
        travelledAt: travelTime,
        createdAt: DateTime.now(),
      );
      final l10n = context.l10n;
      final saved = await _save(trip, l10n.mileageCloudSyncFailed);
      if (!saved || !mounted) return;
      setState(() {
        _originController.clear();
        _destinationController.clear();
        _trainNoController.clear();
        _timeController.text = _dateFormat.format(DateTime.now());
        _rawController.clear();
      });
      _showMessage(
          l10n.mileageAdded(TransitFormat.distance(context, distance * 1000)),
          tone: AppTone.success);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _addFlightRecord() async {
    final airline = _flightAirlineController.text.trim();
    final flightNo = _flightNoController.text.trim();
    final departure = _flightDepartureController.text.trim();
    final arrival = _flightArrivalController.text.trim();
    final distanceText = _flightDistanceController.text.trim();
    final dateText = _flightDateController.text.trim();

    if (airline.isEmpty || flightNo.isEmpty) {
      _showMessage(context.l10n.mileageEnterFlight);
      return;
    }
    if (departure.isEmpty || arrival.isEmpty) {
      _showMessage(context.l10n.mileageEnterAirports);
      return;
    }
    if (distanceText.isEmpty || double.tryParse(distanceText) == null) {
      _showMessage(context.l10n.mileageEnterDistance);
      return;
    }

    final trip = MileageTrip(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      kind: MileageKind.flight,
      origin: departure,
      destination: arrival,
      carrier: airline,
      number: flightNo,
      distanceKm: double.parse(distanceText),
      note: _flightNoteController.text.trim(),
      travelledAt: _dateOnlyFormat.tryParse(dateText) ?? DateTime.now(),
      createdAt: DateTime.now(),
    );

    // 未登入也先存在裝置上；登入後才同步雲端。
    final l10n = context.l10n;
    final saved = await _save(trip, l10n.mileageFlightSyncFailed);
    if (!saved || !mounted) return;
    setState(() {
      _flightAirlineController.clear();
      _flightNoController.clear();
      _flightDepartureController.clear();
      _flightArrivalController.clear();
      _flightDistanceController.clear();
      _flightNoteController.clear();
      _flightDateController.text = _dateOnlyFormat.format(DateTime.now());
    });
    _showMessage(l10n.mileageFlightAdded, tone: AppTone.success);
  }

  Future<double> _calculateMileage(
    String origin,
    String destination,
    MileageKind operator,
  ) async {
    final operatorCode = operator == MileageKind.hsr ? 'hsr' : 'tra';
    final originStation = await _findStation(operatorCode, origin);
    final destinationStation = await _findStation(operatorCode, destination);

    if (originStation == null || destinationStation == null) {
      throw StateError('Station not found');
    }

    if (operator == MileageKind.hsr) {
      final hsrMileage = {
        '南港': 0.0,
        '台北': 9.2,
        '板橋': 16.3,
        '桃園': 42.3,
        '新竹': 72.2,
        '苗栗': 102.8,
        '台中': 165.7,
        '彰化': 193.9,
        '雲林': 218.5,
        '嘉義': 251.6,
        '台南': 311.1,
        '左營': 339.3,
      };

      String? oName, dName;
      hsrMileage.forEach((name, _) {
        if (originStation['StationName'].toString().contains(name)) {
          oName = name;
        }
        if (destinationStation['StationName'].toString().contains(name)) {
          dName = name;
        }
      });

      if (oName != null && dName != null) {
        return (hsrMileage[dName]! - hsrMileage[oName]!).abs();
      }
    } else {
      final oId = originStation['StationID'];
      final dId = destinationStation['StationID'];
      final traMil = await _getTraBusinessMileage(oId, dId);
      if (traMil != null) return traMil;
    }

    final originPosition = _readPosition(originStation['StationPosition']);
    final destinationPosition =
        _readPosition(destinationStation['StationPosition']);
    return _distanceInKm(
      originPosition.latitude,
      originPosition.longitude,
      destinationPosition.latitude,
      destinationPosition.longitude,
    );
  }

  /// 臺鐵營業里程（`GET /api/rail/tra/mileage`）。
  ///
  /// 後端目前沒有里程資料，一律回 404 → null，呼叫端改用直線距離。
  /// 其他錯誤同樣退回直線距離（里程只是輔助資訊，不阻擋新增紀錄）。
  Future<double?> _getTraBusinessMileage(
      String originId, String destinationId) async {
    try {
      final body = await BackendClient.instance.getJsonOrNull(
        'api/rail/tra/mileage',
        query: {'from': originId, 'to': destinationId},
      );
      final km = body is Map ? body['distanceKm'] : null;
      return km is num ? km.toDouble() : null;
    } on Exception catch (e) {
      debugPrint('TRA mileage unavailable: ${AppErrorHandler.sanitize('$e')}');
      return null;
    }
  }

  /// 以站碼或站名（中／英）找一站（`GET /api/rail/stations/find`）；查無資料回傳 null。
  Future<Map<String, dynamic>?> _findStation(
      String operatorCode, String keyword) async {
    final q = keyword.trim();
    if (q.isEmpty) return null;
    return BackendClient.instance.getRowOrNull(
      'api/rail/stations/find',
      query: {
        'operator': operatorCode,
        'q': q.length > 50 ? q.substring(0, 50) : q
      },
    );
  }

  _StationPosition _readPosition(dynamic value) {
    final data = value is String ? json.decode(value) : value;
    return _StationPosition(
      (data['PositionLat'] as num).toDouble(),
      (data['PositionLon'] as num).toDouble(),
    );
  }

  double _distanceInKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusKm = 6371.0;
    final dLat = _degreeToRadian(lat2 - lat1);
    final dLon = _degreeToRadian(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreeToRadian(lat1)) *
            cos(_degreeToRadian(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    return earthRadiusKm * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _degreeToRadian(double degree) => degree * pi / 180;

  void _showMessage(String message, {AppTone tone = AppTone.neutral}) {
    showAppSnackBar(context, message: message, tone: tone);
  }

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MileageHistoryPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MileageHistoryProvider>();
    final state = vm.records;
    final trips = state.data;
    return Scaffold(
      backgroundColor: _surfaceColor,
      appBar: AppCustomBar(
        title: context.l10n.mileageTitle,
        actions: [
          AppIconButton(
            icon: Icons.history_rounded,
            tooltip: context.l10n.mileageHistoryOpen,
            onPressed: _openHistory,
          ),
        ],
      ),
      body: trips == null
          ? (state.hasError
              ? AppErrorView(error: state.error!, onRetry: vm.load)
              : const AppPageLoading())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (state.hasError) ...[
                    AppErrorView(
                        error: state.error!, onRetry: vm.load, compact: true),
                    const SizedBox(height: 16),
                  ],
                  _buildSummary(MileageSummary.of(trips)),
                  const SizedBox(height: 16),
                  _buildTabSwitcher(),
                  const SizedBox(height: 16),
                  _selectedTab == MileageTab.rail
                      ? _buildInputPanel()
                      : _buildFlightInputPanel(),
                  const SizedBox(height: 16),
                  _buildRecentList(vm, trips),
                ],
              ),
            ),
    );
  }

  Widget _buildSummary(MileageSummary summary) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: context.appColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.mileageTotal,
            style: TextStyle(
              color: _textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${summary.totalKm.toStringAsFixed(1)} km',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatChip(
                  context.l10n.transportTra,
                  summary.byKind[MileageKind.tra]!,
                  _traColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatChip(
                  context.l10n.transportThsr,
                  summary.byKind[MileageKind.hsr]!,
                  _hsrColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatChip(
                  context.l10n.transportAviation,
                  summary.byKind[MileageKind.flight]!,
                  _flightColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return SegmentedButton<MileageTab>(
      segments: [
        ButtonSegment<MileageTab>(
          value: MileageTab.rail,
          label: Text(context.l10n.transportRail),
          icon: Icon(Icons.train_rounded),
        ),
        ButtonSegment<MileageTab>(
          value: MileageTab.flight,
          label: Text(context.l10n.transportAviation),
          icon: Icon(Icons.flight_takeoff_rounded),
        ),
      ],
      selected: {_selectedTab},
      onSelectionChanged: (value) {
        setState(() => _selectedTab = value.first);
      },
    );
  }

  Widget _buildStatChip(String label, double value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${value.toStringAsFixed(1)} km',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildInputPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          SegmentedButton<MileageKind>(
            segments: [
              ButtonSegment(
                value: MileageKind.tra,
                label: Text(context.l10n.transportTra),
                icon: Icon(Icons.train_rounded),
              ),
              ButtonSegment(
                value: MileageKind.hsr,
                label: Text(context.l10n.transportThsr),
                icon: Icon(Icons.train_outlined),
              ),
            ],
            selected: {_selectedOperator},
            onSelectionChanged: (value) {
              setState(() => _selectedOperator = value.first);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _buildTextField(
                      _originController, context.l10n.mileageOrigin)),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildTextField(
                      _destinationController, context.l10n.mileageDestination)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _buildTextField(
                      _trainNoController, context.l10n.mileageTrainNo)),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (date == null) return;
                    if (!mounted) return;
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (time == null) return;
                    setState(() {
                      _timeController.text = _dateFormat.format(DateTime(
                        date.year,
                        date.month,
                        date.day,
                        time.hour,
                        time.minute,
                      ));
                    });
                  },
                  child: AbsorbPointer(
                    child: _buildTextField(
                        _timeController, context.l10n.mileageTime),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _openScanner,
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  label: Text(context.l10n.mileageScanQr),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isSaving ? null : _addRecord,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: AppInlineLoading(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_rounded),
                  label: Text(context.l10n.mileageAddRecord),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFlightInputPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                  child: _buildTextField(
                      _flightAirlineController, context.l10n.mileageAirline)),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildTextField(
                      _flightNoController, context.l10n.mileageFlightNo)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _buildTextField(_flightDepartureController,
                      context.l10n.mileageDepartureAirport)),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildTextField(_flightArrivalController,
                      context.l10n.mileageArrivalAirport)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2040),
                    );
                    if (date == null) return;
                    setState(() {
                      _flightDateController.text = _dateOnlyFormat.format(date);
                    });
                  },
                  child: AbsorbPointer(
                    child: _buildTextField(
                        _flightDateController, context.l10n.mileageTravelDate),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildTextField(_flightDistanceController,
                      context.l10n.mileageFlightDistance)),
            ],
          ),
          const SizedBox(height: 12),
          _buildTextField(
              _flightNoteController, context.l10n.mileageNoteOptional),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _addFlightRecord,
              icon: const Icon(Icons.add_rounded),
              label: Text(context.l10n.mileageAddFlight),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: context.appColors.mutedBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  /// 目前分頁（鐵道／航空）最近幾筆紀錄；全部紀錄到歷史查詢頁瀏覽。
  Widget _buildRecentList(MileageHistoryProvider vm, List<MileageTrip> all) {
    final l10n = context.l10n;
    final rail = _selectedTab == MileageTab.rail;
    final trips = [
      for (final t in all)
        if (t.kind.isRail == rail) t,
    ];
    if (trips.isEmpty) {
      return AppEmptyState(
        icon: rail ? Icons.train_rounded : Icons.flight_takeoff_rounded,
        message: rail ? l10n.mileageNoRailRecords : l10n.mileageNoFlightRecords,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: rail ? l10n.mileageRailRecords : l10n.mileageFlightRecords,
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final t in trips.take(_recentLimit))
                MileageTripTile(
                  key: ValueKey('mileage-recent-${t.id}'),
                  trip: t,
                  onTap: vm.busy ? null : () => openMileageTrip(context, vm, t),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AppButton(
            label: l10n.mileageHistoryViewAll(all.length),
            icon: Icons.history_rounded,
            variant: AppButtonVariant.text,
            onPressed: _openHistory,
          ),
        ),
      ],
    );
  }
}

class RailQrScannerPage extends StatefulWidget {
  const RailQrScannerPage({super.key});

  @override
  State<RailQrScannerPage> createState() => _RailQrScannerPageState();
}

class _RailQrScannerPageState extends State<RailQrScannerPage> {
  bool _handled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppCustomBar(
        title: context.l10n.mileageScanTicketQr,
      ),
      body: MobileScanner(
        onDetect: (capture) {
          if (_handled) return;
          String? value;
          for (final barcode in capture.barcodes) {
            if (barcode.rawValue != null && barcode.rawValue!.isNotEmpty) {
              value = barcode.rawValue;
              break;
            }
          }
          if (value == null || value.isEmpty) return;
          _handled = true;
          Navigator.pop(context, value);
        },
      ),
    );
  }
}

class RailQrParser {
  static ParsedRailQr parse(String rawValue) {
    final value = rawValue.trim();
    final operator = _detectOperator(value);
    final uri = Uri.tryParse(value);
    final params = <String, String>{};
    if (uri != null) {
      params.addAll(uri.queryParameters);
    }

    Map<String, dynamic>? jsonMap;
    try {
      final decoded = json.decode(value);
      if (decoded is Map<String, dynamic>) jsonMap = decoded;
    } catch (_) {}

    String? read(List<String> keys) {
      for (final key in keys) {
        final param = params[key];
        if (param != null && param.trim().isNotEmpty) return param.trim();
        final jsonValue = jsonMap?[key];
        if (jsonValue != null && jsonValue.toString().trim().isNotEmpty) {
          return jsonValue.toString().trim();
        }
      }
      return null;
    }

    final origin = read([
      'origin',
      'from',
      'start',
      'departure',
      'originStation',
      '起站',
      '出發站',
    ]);
    final destination = read([
      'destination',
      'to',
      'end',
      'arrival',
      'destinationStation',
      '迄站',
      '到達站',
    ]);
    final trainNo = read(['trainNo', 'train', '車次', 'ticketNo', '票號']);

    return ParsedRailQr(
      operator: operator,
      origin: origin,
      destination: destination,
      trainNo: trainNo,
    );
  }

  static MileageKind? _detectOperator(String value) {
    final lowerValue = value.toLowerCase();
    if (lowerValue.contains('thsr') || value.contains('高鐵')) {
      return MileageKind.hsr;
    }
    if (lowerValue.contains('tra') ||
        value.contains('台鐵') ||
        value.contains('臺鐵')) {
      return MileageKind.tra;
    }
    return null;
  }
}

class ParsedRailQr {
  final MileageKind? operator;
  final String? origin;
  final String? destination;
  final String? trainNo;

  ParsedRailQr({
    required this.operator,
    required this.origin,
    required this.destination,
    required this.trainNo,
  });
}

class _StationPosition {
  final double latitude;
  final double longitude;

  _StationPosition(this.latitude, this.longitude);
}
