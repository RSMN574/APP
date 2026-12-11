/// 城市層級可提供的交通資料類型（僅列出 App 內「依縣市切換」的功能）。
///
/// 來源（不臆測）：
/// - [bus]：TDX `Bus/Route/City/{City}` 有資料的縣市（2026-12-08 實測 22 縣市皆有；
///   後端 `/api/bus/*` 同步全部縣市）；
/// - [metro]：TDX OAS `/v2/Rail/Metro` 的 RailSystem 所在縣市
///   （TRTC／TRTCMG 臺北、NTMC／NTDLRT／NTALRT 新北、TYMC 桃園、TMRT 臺中、KRTC／KLRT 高雄）；
/// - [parking]：TDX `Parking/OffStreet/CarPark/City/{City}` 有資料的縣市（2026-12-03 實測：新北為 0 筆）；
/// - [evCharging]：TDX `EV/Station/City/{City}` 有資料的縣市（2026-12-03 實測：連江回 400）。
/// 台鐵、高鐵、航空、YouBike 等不依縣市切換或 App 未限制縣市，不在此列。
enum CityTransportType { bus, metro, parking, evCharging }

/// 台灣 22 縣市的唯一資料來源。
///
/// - [all] 依固定順序排列（北 → 中 → 南 → 東 → 離島），所有城市選單都必須使用這個順序；
/// - 城市識別有多種寫法（中文、TDX City、CityCode／AuthorityCode、英文），
///   一律透過 [tryParse] 轉換，不要在頁面另建對照表。
class TaiwanCity {
  const TaiwanCity({
    required this.cityCode,
    required this.cityNameZh,
    required this.cityNameEn,
    required this.sortOrder,
    required this.tdxCityName,
    required this.authorityCode,
    this.supportedTransportTypes = const {},
    this.isEnabled = true,
    this.aliases = const [],
  });

  /// 三碼城市代碼（TDX `CityCode`，例如 `TXG`）。保存與比對用。
  final String cityCode;

  /// 中文名稱（以「臺」為正式寫法）。
  final String cityNameZh;

  /// 英文顯示名稱。
  final String cityNameEn;

  /// 固定排序（1 = 基隆市 … 22 = 連江縣）。
  final int sortOrder;

  /// TDX API 路徑使用的 City 參數（例如 `Taichung`、`HsinchuCounty`）。
  final String tdxCityName;

  /// TDX AuthorityCode（縣市政府；與 [cityCode] 相同的三碼）。
  final String authorityCode;

  /// 此縣市在 App 中可依縣市查詢的交通資料類型。
  final Set<CityTransportType> supportedTransportTypes;

  /// 是否在城市選單中顯示。
  final bool isEnabled;

  /// 其他常見寫法（例如 `Hsinchu County` 以外的 `HsinchuCity`）。
  final List<String> aliases;

  bool supports(CityTransportType type) =>
      supportedTransportTypes.contains(type);

  /// 依介面語言取得顯示名稱（`en` → 英文，其他 → 中文）。
  /// 只用於顯示；API 與保存請用 [tdxCityName] / [cityNameZh] / [cityCode]。
  String displayName(String languageCode) =>
      languageCode == 'en' ? cityNameEn : cityNameZh;

  /// 第一次使用、或保存資料無效時使用的預設城市。
  static const TaiwanCity defaultCity = taipei;

  static const keelung = TaiwanCity(
    cityCode: 'KEE',
    cityNameZh: '基隆市',
    cityNameEn: 'Keelung',
    sortOrder: 1,
    tdxCityName: 'Keelung',
    authorityCode: 'KEE',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
  );

  static const taipei = TaiwanCity(
    cityCode: 'TPE',
    cityNameZh: '臺北市',
    cityNameEn: 'Taipei',
    sortOrder: 2,
    tdxCityName: 'Taipei',
    authorityCode: 'TPE',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.metro,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
  );

  static const newTaipei = TaiwanCity(
    cityCode: 'NWT',
    cityNameZh: '新北市',
    cityNameEn: 'New Taipei',
    sortOrder: 3,
    tdxCityName: 'NewTaipei',
    authorityCode: 'NWT',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.metro,
      CityTransportType.evCharging
    },
  );

  static const taoyuan = TaiwanCity(
    cityCode: 'TAO',
    cityNameZh: '桃園市',
    cityNameEn: 'Taoyuan',
    sortOrder: 4,
    tdxCityName: 'Taoyuan',
    authorityCode: 'TAO',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.metro,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
  );

  static const hsinchu = TaiwanCity(
    cityCode: 'HSZ',
    cityNameZh: '新竹市',
    cityNameEn: 'Hsinchu City',
    sortOrder: 5,
    tdxCityName: 'Hsinchu',
    authorityCode: 'HSZ',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['HsinchuCity'],
  );

  static const hsinchuCounty = TaiwanCity(
    cityCode: 'HSQ',
    cityNameZh: '新竹縣',
    cityNameEn: 'Hsinchu County',
    sortOrder: 6,
    tdxCityName: 'HsinchuCounty',
    authorityCode: 'HSQ',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
  );

  static const miaoliCounty = TaiwanCity(
    cityCode: 'MIA',
    cityNameZh: '苗栗縣',
    cityNameEn: 'Miaoli County',
    sortOrder: 7,
    tdxCityName: 'MiaoliCounty',
    authorityCode: 'MIA',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['Miaoli'],
  );

  static const taichung = TaiwanCity(
    cityCode: 'TXG',
    cityNameZh: '臺中市',
    cityNameEn: 'Taichung',
    sortOrder: 8,
    tdxCityName: 'Taichung',
    authorityCode: 'TXG',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.metro,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
  );

  static const changhuaCounty = TaiwanCity(
    cityCode: 'CHA',
    cityNameZh: '彰化縣',
    cityNameEn: 'Changhua County',
    sortOrder: 9,
    tdxCityName: 'ChanghuaCounty',
    authorityCode: 'CHA',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['Changhua'],
  );

  static const nantouCounty = TaiwanCity(
    cityCode: 'NAN',
    cityNameZh: '南投縣',
    cityNameEn: 'Nantou County',
    sortOrder: 10,
    tdxCityName: 'NantouCounty',
    authorityCode: 'NAN',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['Nantou'],
  );

  static const yunlinCounty = TaiwanCity(
    cityCode: 'YUN',
    cityNameZh: '雲林縣',
    cityNameEn: 'Yunlin County',
    sortOrder: 11,
    tdxCityName: 'YunlinCounty',
    authorityCode: 'YUN',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['Yunlin'],
  );

  static const chiayi = TaiwanCity(
    cityCode: 'CYI',
    cityNameZh: '嘉義市',
    cityNameEn: 'Chiayi City',
    sortOrder: 12,
    tdxCityName: 'Chiayi',
    authorityCode: 'CYI',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['ChiayiCity'],
  );

  static const chiayiCounty = TaiwanCity(
    cityCode: 'CYQ',
    cityNameZh: '嘉義縣',
    cityNameEn: 'Chiayi County',
    sortOrder: 13,
    tdxCityName: 'ChiayiCounty',
    authorityCode: 'CYQ',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
  );

  static const tainan = TaiwanCity(
    cityCode: 'TNN',
    cityNameZh: '臺南市',
    cityNameEn: 'Tainan',
    sortOrder: 14,
    tdxCityName: 'Tainan',
    authorityCode: 'TNN',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
  );

  static const kaohsiung = TaiwanCity(
    cityCode: 'KHH',
    cityNameZh: '高雄市',
    cityNameEn: 'Kaohsiung',
    sortOrder: 15,
    tdxCityName: 'Kaohsiung',
    authorityCode: 'KHH',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.metro,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
  );

  static const pingtungCounty = TaiwanCity(
    cityCode: 'PIF',
    cityNameZh: '屏東縣',
    cityNameEn: 'Pingtung County',
    sortOrder: 16,
    tdxCityName: 'PingtungCounty',
    authorityCode: 'PIF',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['Pingtung'],
  );

  static const yilanCounty = TaiwanCity(
    cityCode: 'ILA',
    cityNameZh: '宜蘭縣',
    cityNameEn: 'Yilan County',
    sortOrder: 17,
    tdxCityName: 'YilanCounty',
    authorityCode: 'ILA',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['Yilan'],
  );

  static const hualienCounty = TaiwanCity(
    cityCode: 'HUA',
    cityNameZh: '花蓮縣',
    cityNameEn: 'Hualien County',
    sortOrder: 18,
    tdxCityName: 'HualienCounty',
    authorityCode: 'HUA',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['Hualien'],
  );

  static const taitungCounty = TaiwanCity(
    cityCode: 'TTT',
    cityNameZh: '臺東縣',
    cityNameEn: 'Taitung County',
    sortOrder: 19,
    tdxCityName: 'TaitungCounty',
    authorityCode: 'TTT',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['Taitung'],
  );

  static const penghuCounty = TaiwanCity(
    cityCode: 'PEN',
    cityNameZh: '澎湖縣',
    cityNameEn: 'Penghu County',
    sortOrder: 20,
    tdxCityName: 'PenghuCounty',
    authorityCode: 'PEN',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['Penghu'],
  );

  static const kinmenCounty = TaiwanCity(
    cityCode: 'KIN',
    cityNameZh: '金門縣',
    cityNameEn: 'Kinmen County',
    sortOrder: 21,
    tdxCityName: 'KinmenCounty',
    authorityCode: 'KIN',
    supportedTransportTypes: {
      CityTransportType.bus,
      CityTransportType.parking,
      CityTransportType.evCharging
    },
    aliases: ['Kinmen'],
  );

  static const lienchiangCounty = TaiwanCity(
    cityCode: 'LIE',
    cityNameZh: '連江縣',
    cityNameEn: 'Lienchiang County',
    sortOrder: 22,
    tdxCityName: 'LienchiangCounty',
    authorityCode: 'LIE',
    supportedTransportTypes: {CityTransportType.bus, CityTransportType.parking},
    aliases: ['Lienchiang'],
  );

  /// 22 縣市，依 [sortOrder] 固定排序。
  static const all = <TaiwanCity>[
    keelung,
    taipei,
    newTaipei,
    taoyuan,
    hsinchu,
    hsinchuCounty,
    miaoliCounty,
    taichung,
    changhuaCounty,
    nantouCounty,
    yunlinCounty,
    chiayi,
    chiayiCounty,
    tainan,
    kaohsiung,
    pingtungCounty,
    yilanCounty,
    hualienCounty,
    taitungCounty,
    penghuCounty,
    kinmenCounty,
    lienchiangCounty,
  ];

  /// 城市選單用：啟用中的縣市（順序同 [all]）。
  static List<TaiwanCity> get enabled => [
        for (final c in all)
          if (c.isEnabled) c
      ];

  /// 支援某交通類型的縣市（順序同 [all]）。
  static List<TaiwanCity> supporting(CityTransportType type) => [
        for (final c in all)
          if (c.isEnabled && c.supports(type)) c
      ];

  /// 依 [all] 的固定順序排序任意縣市清單（無法辨識者排最後、保持原相對順序）。
  static List<T> sortByOrder<T>(Iterable<T> items, String Function(T) keyOf) {
    final indexed = items.toList().asMap().entries.toList();
    int order(MapEntry<int, T> e) =>
        tryParse(keyOf(e.value))?.sortOrder ?? 1 << 20;
    indexed.sort((a, b) {
      final c = order(a).compareTo(order(b));
      return c != 0 ? c : a.key.compareTo(b.key);
    });
    return [for (final e in indexed) e.value];
  }

  static final Map<String, TaiwanCity> _index = _buildIndex();

  static Map<String, TaiwanCity> _buildIndex() {
    final index = <String, TaiwanCity>{};
    for (final city in all) {
      for (final key in [
        city.cityNameZh,
        city.cityNameZh.replaceAll('臺', '台'),
        city.tdxCityName,
        city.cityCode,
        city.authorityCode,
        city.cityNameEn,
        ...city.aliases,
      ]) {
        index[_normalize(key)] = city;
      }
    }
    return index;
  }

  static String _normalize(String value) =>
      value.trim().replaceAll(RegExp(r'[\s_-]'), '').toLowerCase();

  /// 依任何已知寫法（中文、TDX City、CityCode、AuthorityCode、英文名）找出縣市。
  /// 找不到時回傳 `null`，呼叫端必須自行決定回退策略。
  static TaiwanCity? tryParse(String? value) {
    if (value == null) return null;
    final key = _normalize(value);
    if (key.isEmpty) return null;
    return _index[key];
  }

  /// 是否為目錄中的合法縣市。
  static bool isValid(String? value) => tryParse(value) != null;

  @override
  String toString() => 'TaiwanCity($cityNameZh/$tdxCityName)';
}
