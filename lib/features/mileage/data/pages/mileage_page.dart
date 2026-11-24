import 'package:com.rsmn574.app/core/widgets/app_custom_bar.dart';
import 'dart:convert';
import 'dart:math';

import 'package:com.rsmn574.app/features/auth/data/state/auth_provider.dart';
import 'package:com.rsmn574.app/features/mileage/data/model/flight_mileage_record.dart';
import 'package:com.rsmn574.app/features/mileage/data/model/rail_mileage_record.dart';
import 'package:com.rsmn574.app/features/mileage/data/repositories/flight_mileage_repository.dart';
import 'package:com.rsmn574.app/features/mileage/data/repositories/rail_mileage_repository.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:com.rsmn574.app/database/get_data.dart';
import 'package:com.rsmn574.app/core/localization/l10n.dart';
import 'package:com.rsmn574.app/core/localization/transit_formatters.dart';
import 'package:com.rsmn574.app/const/app_colors.dart';
import 'package:com.rsmn574.app/const/transit_brand_colors.dart';
import 'package:com.rsmn574.app/core/widgets/app_loading.dart';

class MileagePage extends StatefulWidget {
  const MileagePage({super.key});

  @override
  State<MileagePage> createState() => _MileagePageState();
}

enum MileageTab { rail, flight }

class _MileagePageState extends State<MileagePage> {
  static const String _storageKey = 'rail_mileage_records';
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

  final RailMileageRepository _railRepository = RailMileageRepository();
  final FlightMileageRepository _flightRepository = FlightMileageRepository();

  List<MileageRecord> _records = [];
  List<FlightMileageRecord> _flightRecords = [];
  RailOperator _selectedOperator = RailOperator.tra;
  MileageTab _selectedTab = MileageTab.rail;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _lastUserUid;

  @override
  void initState() {
    super.initState();
    _timeController.text = _dateFormat.format(DateTime.now());
    _flightDateController.text = _dateOnlyFormat.format(DateTime.now());
    _loadRecords();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == _lastUserUid) return;
    _lastUserUid = uid;
    if (uid == null || uid.isEmpty) {
      setState(() => _flightRecords = []);
      return;
    }
    Future.microtask(() => _refreshUserMileageData(uid));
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

  Future<void> _loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = prefs.getStringList(_storageKey) ?? [];
    setState(() {
      _records = payload
          .map((item) => MileageRecord.fromJson(json.decode(item)))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _isLoading = false;
    });
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid != null && uid.isNotEmpty) {
      await _refreshUserMileageData(uid);
    }
  }

  Future<void> _refreshUserMileageData(String uid) async {
    try {
      final railRecords = await _railRepository.load(uid);
      final flightRecords = await _flightRepository.load(uid);
      if (!mounted) return;
      setState(() {
        _records = _mergeRailRecords(_records, railRecords);
        _flightRecords = flightRecords;
      });
    } catch (_) {
      if (mounted) {
        debugPrint('Failed to load cloud mileage data');
      }
    }
  }

  List<MileageRecord> _mergeRailRecords(
      List<MileageRecord> localRecords, List<RailMileageRecord> cloudRecords) {
    final merged = <String, MileageRecord>{};
    for (final item in localRecords) {
      merged[item.id] = item;
    }
    for (final item in cloudRecords) {
      final legacy = _railMileageRecordToLegacy(item);
      merged.putIfAbsent(legacy.id, () => legacy);
    }
    final list = merged.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  MileageRecord _railMileageRecordToLegacy(RailMileageRecord record) {
    return MileageRecord(
      id: record.id,
      operator: record.operator == RailTrafficType.hsr
          ? RailOperator.hsr
          : RailOperator.tra,
      origin: record.origin,
      destination: record.destination,
      trainNo: record.trainNo,
      distanceKm: record.distanceKm,
      rawQr: record.rawQr,
      createdAt: record.createdAt,
    );
  }

  RailMileageRecord _legacyToRailMileageRecord(MileageRecord record) {
    return RailMileageRecord(
      id: record.id,
      operator: record.operator == RailOperator.hsr
          ? RailTrafficType.hsr
          : RailTrafficType.tra,
      origin: record.origin,
      destination: record.destination,
      trainNo: record.trainNo,
      distanceKm: record.distanceKm,
      rawQr: record.rawQr,
      createdAt: record.createdAt,
    );
  }

  Future<void> _saveRecords() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _records.map((record) => json.encode(record.toJson())).toList(),
    );
  }

  Future<void> _saveRailToCloud(MileageRecord record) async {
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == null || uid.isEmpty) return;
    try {
      await _railRepository.upsert(uid, _legacyToRailMileageRecord(record));
    } catch (_) {
      if (mounted) {
        _showMessage(context.l10n.mileageCloudSyncFailed);
      }
    }
  }

  Future<void> _deleteRailFromCloud(String id) async {
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == null || uid.isEmpty) return;
    try {
      await _railRepository.delete(uid, id);
    } catch (_) {
      debugPrint('Delete rail mileage from cloud failed');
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
      final distance = await _calculateMileage(
        origin,
        destination,
        _selectedOperator,
      );
      final record = MileageRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        operator: _selectedOperator,
        origin: origin,
        destination: destination,
        trainNo: trainNo,
        distanceKm: distance,
        rawQr: _rawController.text.trim(),
        createdAt: travelTime,
      );
      setState(() {
        _records = [record, ..._records];
        _originController.clear();
        _destinationController.clear();
        _trainNoController.clear();
        _timeController.text = _dateFormat.format(DateTime.now());
        _rawController.clear();
      });
      await _saveRecords();
      await _saveRailToCloud(record);
      if (!mounted) return;
      _showMessage(context.l10n
          .mileageAdded(TransitFormat.distance(context, distance * 1000)));
    } catch (error) {
      if (!mounted) return;
      _showMessage(context.l10n.mileageCalcFailed);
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

    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      _showMessage(context.l10n.mileageSignInRequired);
      return;
    }

    final record = FlightMileageRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      airline: airline,
      flightNo: flightNo,
      departureAirport: departure,
      arrivalAirport: arrival,
      travelDate: DateTime.tryParse(dateText) ?? DateTime.now(),
      distanceKm: double.parse(distanceText),
      note: _flightNoteController.text.trim(),
      createdAt: DateTime.now(),
    );

    setState(() {
      _flightRecords = [record, ..._flightRecords];
      _flightAirlineController.clear();
      _flightNoController.clear();
      _flightDepartureController.clear();
      _flightArrivalController.clear();
      _flightDistanceController.clear();
      _flightNoteController.clear();
      _flightDateController.text = _dateOnlyFormat.format(DateTime.now());
    });

    try {
      await _flightRepository.upsert(uid, record);
      if (!mounted) return;
      _showMessage(context.l10n.mileageFlightAdded);
    } catch (_) {
      if (!mounted) return;
      _showMessage(context.l10n.mileageFlightSyncFailed);
    }
  }

  Future<double> _calculateMileage(
    String origin,
    String destination,
    RailOperator operator,
  ) async {
    final stationTable = operator == RailOperator.hsr
        ? 'HSR.HSR_Station'
        : 'Train.Train_Station';
    final originStation = await _findStation(stationTable, origin);
    final destinationStation = await _findStation(stationTable, destination);

    if (originStation == null || destinationStation == null) {
      throw StateError('Station not found');
    }

    if (operator == RailOperator.hsr) {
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

  Future<double?> _getTraBusinessMileage(
      String originId, String destinationId) async {
    try {
      final rows = await mysqlSelect(
          "SELECT fkSta, staMil FROM Train.Train_Mileage WHERE fkSta IN ('$originId', '$destinationId')");
      if (rows != null && rows.length >= 2) {
        double? oMil, dMil;
        for (var row in rows) {
          if (row['fkSta'] == originId) {
            oMil = double.tryParse(row['staMil'].toString());
          }
          if (row['fkSta'] == destinationId) {
            dMil = double.tryParse(row['staMil'].toString());
          }
        }
        if (oMil != null && dMil != null) return (dMil - oMil).abs();
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> _findStation(
      String table, String keyword) async {
    final escaped = keyword.replaceAll("'", "''");
    final rows = await mysqlSelect(
      "SELECT StationID, StationName, StationPosition FROM $table "
      "WHERE StationID = '$escaped' "
      "OR JSON_UNQUOTE(JSON_EXTRACT(StationName, '\$.Zh_tw')) LIKE '%$escaped%' "
      "OR JSON_UNQUOTE(JSON_EXTRACT(StationName, '\$.En')) LIKE '%$escaped%' "
      "LIMIT 1;",
    );
    if (rows == null || rows.isEmpty) return null;
    return Map<String, dynamic>.from(rows.first);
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

  Future<void> _deleteRecord(MileageRecord record) async {
    setState(() {
      _records = _records.where((item) => item.id != record.id).toList();
    });
    await _saveRecords();
    await _deleteRailFromCloud(record.id);
  }

  Future<void> _deleteFlightRecord(FlightMileageRecord record) async {
    setState(() {
      _flightRecords =
          _flightRecords.where((item) => item.id != record.id).toList();
    });
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid != null && uid.isNotEmpty) {
      await _flightRepository.delete(uid, record.id);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  double get _totalMileage =>
      _records.fold<double>(0, (sum, record) => sum + record.distanceKm);

  double get _totalFlightMileage =>
      _flightRecords.fold<double>(0, (sum, record) => sum + record.distanceKm);

  double _operatorMileage(RailOperator operator) => _records
      .where((record) => record.operator == operator)
      .fold(0, (sum, record) => sum + record.distanceKm);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surfaceColor,
      appBar: AppCustomBar(
        title: context.l10n.mileageTitle,
      ),
      body: _isLoading
          ? const AppPageLoading()
          : RefreshIndicator(
              onRefresh: _loadRecords,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSummary(),
                  const SizedBox(height: 16),
                  _buildTabSwitcher(),
                  const SizedBox(height: 16),
                  _selectedTab == MileageTab.rail
                      ? _buildInputPanel()
                      : _buildFlightInputPanel(),
                  const SizedBox(height: 16),
                  _selectedTab == MileageTab.rail
                      ? _buildRecordList()
                      : _buildFlightRecordList(),
                ],
              ),
            ),
    );
  }

  Widget _buildSummary() {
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
            '${_totalMileage.toStringAsFixed(1)} km',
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
                  _operatorMileage(RailOperator.tra),
                  _traColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatChip(
                  context.l10n.transportThsr,
                  _operatorMileage(RailOperator.hsr),
                  _hsrColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatChip(
                  context.l10n.transportAviation,
                  _totalFlightMileage,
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
          SegmentedButton<RailOperator>(
            segments: [
              ButtonSegment(
                value: RailOperator.tra,
                label: Text(context.l10n.transportTra),
                icon: Icon(Icons.train_rounded),
              ),
              ButtonSegment(
                value: RailOperator.hsr,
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

  Widget _buildRecordList() {
    if (_records.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(context.l10n.mileageNoRailRecords),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.mileageRailRecords,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ..._records.map((record) => _buildRecordTile(record)),
      ],
    );
  }

  Widget _buildFlightRecordList() {
    if (_flightRecords.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(context.l10n.mileageNoFlightRecords),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.mileageFlightRecords,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ..._flightRecords.map((record) => _buildFlightRecordTile(record)),
      ],
    );
  }

  Widget _buildRecordTile(MileageRecord record) {
    final color = record.operator == RailOperator.hsr ? _hsrColor : _traColor;
    return Dismissible(
      key: ValueKey(record.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Theme.of(context).colorScheme.error,
        child: Icon(Icons.delete_rounded,
            color: Theme.of(context).colorScheme.onError),
      ),
      onDismissed: (_) => _deleteRecord(record),
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.12),
            foregroundColor: color,
            child: Icon(record.operator == RailOperator.hsr
                ? Icons.train_outlined
                : Icons.train_rounded),
          ),
          title: Text('${record.origin} → ${record.destination}'),
          subtitle: Text(
            '${record.operator == RailOperator.tra ? context.l10n.transportTra : context.l10n.transportThsr}${record.trainNo.isEmpty ? '' : ' · ${record.trainNo}'} · ${_dateFormat.format(record.createdAt)}',
          ),
          trailing: Text(
            '${record.distanceKm.toStringAsFixed(1)} km',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  Widget _buildFlightRecordTile(FlightMileageRecord record) {
    return Dismissible(
      key: ValueKey(record.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Theme.of(context).colorScheme.error,
        child: Icon(Icons.delete_rounded,
            color: Theme.of(context).colorScheme.onError),
      ),
      onDismissed: (_) => _deleteFlightRecord(record),
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: _flightColor.withOpacity(0.12),
            foregroundColor: _flightColor,
            child: const Icon(Icons.flight_takeoff_rounded),
          ),
          title: Text('${record.airline} ${record.flightNo}'),
          subtitle: Text(
            '${record.departureAirport} → ${record.arrivalAirport} · ${_dateOnlyFormat.format(record.travelDate)}${record.note.isEmpty ? '' : ' · ${record.note}'}',
          ),
          trailing: Text(
            '${record.distanceKm.toStringAsFixed(1)} km',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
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

  static RailOperator? _detectOperator(String value) {
    final lowerValue = value.toLowerCase();
    if (lowerValue.contains('thsr') || value.contains('高鐵')) {
      return RailOperator.hsr;
    }
    if (lowerValue.contains('tra') ||
        value.contains('台鐵') ||
        value.contains('臺鐵')) {
      return RailOperator.tra;
    }
    return null;
  }
}

class ParsedRailQr {
  final RailOperator? operator;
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

class MileageRecord {
  final String id;
  final RailOperator operator;
  final String origin;
  final String destination;
  final String trainNo;
  final double distanceKm;
  final String rawQr;
  final DateTime createdAt;

  MileageRecord({
    required this.id,
    required this.operator,
    required this.origin,
    required this.destination,
    required this.trainNo,
    required this.distanceKm,
    required this.rawQr,
    required this.createdAt,
  });

  factory MileageRecord.fromJson(Map<String, dynamic> json) {
    return MileageRecord(
      id: json['id'],
      operator: RailOperator.values.firstWhere(
        (item) => item.name == json['operator'],
        orElse: () => RailOperator.tra,
      ),
      origin: json['origin'],
      destination: json['destination'],
      trainNo: json['trainNo'] ?? '',
      distanceKm: (json['distanceKm'] as num).toDouble(),
      rawQr: json['rawQr'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'operator': operator.name,
      'origin': origin,
      'destination': destination,
      'trainNo': trainNo,
      'distanceKm': distanceKm,
      'rawQr': rawQr,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class _StationPosition {
  final double latitude;
  final double longitude;

  _StationPosition(this.latitude, this.longitude);
}

enum RailOperator {
  tra('台鐵'),
  hsr('高鐵');

  final String label;
  const RailOperator(this.label);
}
