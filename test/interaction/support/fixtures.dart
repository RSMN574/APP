// HTTP fixtures：以台中市為測試城市的最小可用資料集。
//
// 規則由上而下比對，第一個符合者回應。資料直接內嵌在 Dart 中，
// 讓主機端 widget test 與實機 integration_test 都能使用同一份資料。
// 新增端點時：先看報告中的「未提供 fixture 的端點」，再在這裡補規則。
import 'dart:convert';

import 'package:http/http.dart' as http;

class FixtureRule {
  const FixtureRule(this.name, this.pattern, this.body,
      {this.method, this.status = 200});

  final String name;
  final Pattern pattern;
  final String? method;
  final int status;
  final Object? Function(http.BaseRequest request) body;

  bool matches(http.BaseRequest r) {
    if (method != null && r.method != method) return false;
    final url = Uri.decodeFull(r.url.toString());
    final p = pattern;
    return p is RegExp ? p.hasMatch(url) : url.contains(p);
  }
}

Map<String, String> _name(String zh, String en) => {'Zh_tw': zh, 'En': en};

/// 台中 300 路（往：靜宜大學 → 臺中車站）。
final List<Map<String, Object?>> kBusStops300 = [
  for (final (i, zh, en, lat, lng) in [
    (1, '靜宜大學', 'Providence University', 24.2269, 120.5786),
    (2, '榮總／東海大學', 'Taichung Veterans General Hospital', 24.1830, 120.6020),
    (3, '秋紅谷', 'Maple Garden', 24.1660, 120.6390),
    (4, '市政府', 'Taichung City Hall', 24.1618, 120.6469),
    (5, '科博館', 'Natl. Museum of Natural Science', 24.1570, 120.6660),
    (6, '臺中車站', 'Taichung Station', 24.1372, 120.6868),
  ])
    {
      'StopUID': 'TXG${1000 + i}',
      'StopID': '${1000 + i}',
      'StopName': _name(zh, en),
      'StopSequence': i,
      'StopPosition': {'PositionLat': lat, 'PositionLon': lng},
      'StationID': '${2000 + i}',
    }
];

final Map<String, Object?> kBusRoute300 = {
  'RouteUID': 'TXG300',
  'RouteID': '300',
  'RouteName': _name('300', '300'),
  'SubRoutes': [
    {
      'SubRouteUID': 'TXG3000',
      'SubRouteID': '3000',
      'SubRouteName': _name('300', '300'),
      'Direction': 0,
    }
  ],
  'DepartureStopNameZh': '靜宜大學',
  'DepartureStopNameEn': 'Providence University',
  'DestinationStopNameZh': '臺中車站',
  'DestinationStopNameEn': 'Taichung Station',
  'City': 'Taichung',
  'CityCode': 'TXG',
  'BusRouteType': 11,
};

/// 本地資料庫種子：台中 300、301、紅 1（含中英名稱）。
List<Map<String, Object?>> get kBusRoutesSeed => [
      {
        ...kBusRoute300,
        'HasSubRoutes': false,
        'UpdateTime': '2026-11-20T00:00:00+08:00'
      },
      {
        ...kBusRoute300,
        'RouteUID': 'TXG301',
        'RouteID': '301',
        'RouteName': _name('301', '301'),
        'DepartureStopNameZh': '東海大學',
        'DestinationStopNameZh': '臺中車站',
        'HasSubRoutes': false,
      },
      {
        ...kBusRoute300,
        'RouteUID': 'TXGR1',
        'RouteID': 'R1',
        'RouteName': _name('紅1', 'R1'),
        'DepartureStopNameZh': '捷運文心崇德站',
        'DestinationStopNameZh': '豐原',
        'HasSubRoutes': true,
      },
    ];

List<Map<String, Object?>> _eta() => [
      for (final s in kBusStops300)
        {
          'StopUID': s['StopUID'],
          'StopID': s['StopID'],
          'StopName': s['StopName'],
          'RouteUID': 'TXG300',
          'RouteID': '300',
          'RouteName': _name('300', '300'),
          'Direction': 0,
          'EstimateTime': (s['StopSequence']! as int) * 120,
          'StopStatus': 0,
          'PlateNumb': 'KKA-0300',
          'StopSequence': s['StopSequence'],
          'UpdateTime': '2026-11-20T08:00:00+08:00',
        }
    ];

final List<Map<String, Object?>> kTraStations = [
  for (final (id, zh, en, lat, lng) in [
    ('1000', '臺北', 'Taipei', 25.0478, 121.5170),
    ('3300', '臺中', 'Taichung', 24.1372, 120.6868),
    ('4220', '臺南', 'Tainan', 22.9971, 120.2126),
  ])
    {
      'StationUID': 'TRA-$id',
      'StationID': id,
      'StationName': _name(zh, en),
      'StationPosition': {'PositionLat': lat, 'PositionLon': lng},
      'StationAddress': '',
      'StationPhone': '',
      'StationClass': '0',
    }
];

final List<Map<String, Object?>> kThsrStations = [
  for (final (id, zh, en) in [
    ('1000', '台北', 'Taipei'),
    ('1040', '台中', 'Taichung'),
    ('1070', '左營', 'Zuoying')
  ])
    {
      'StationUID': 'THSR-$id',
      'StationID': id,
      'StationCode': id,
      'StationName': _name(zh, en),
      'StationPosition': {'PositionLat': 24.11, 'PositionLon': 120.61},
    }
];

final List<Map<String, Object?>> kBikeStations = [
  for (final i in [1, 2, 3])
    {
      'StationUID': 'TXG50$i',
      'StationID': '50$i',
      'StationName': _name('YouBike2.0_市政府站$i', 'YouBike2.0_City Hall $i'),
      'StationPosition': {
        'PositionLat': 24.1618 + i * 0.001,
        'PositionLon': 120.6469
      },
      'StationAddress': _name('臺中市西屯區臺灣大道三段', 'Taiwan Blvd.'),
      'BikesCapacity': 20,
      'ServiceType': 2,
    }
];

final List<Map<String, Object?>> kBikeAvailability = [
  for (final i in [1, 2, 3])
    {
      'StationUID': 'TXG50$i',
      'StationID': '50$i',
      'ServiceStatus': 1,
      'ServiceType': 2,
      'AvailableRentBikes': 5 + i,
      'AvailableReturnBikes': 10 - i,
      'AvailableRentBikesDetail': {'GeneralBikes': 4, 'ElectricBikes': i},
      'UpdateTime': '2026-11-20T08:00:00+08:00',
    }
];

/// 台中捷運綠線（4 站）＋ 臺北捷運板南線（2 站，含轉乘群組）。
Map<String, Object?> metroCatalog() {
  Map<String, String> n(String zh, String en) => {'zh': zh, 'en': en};
  final tmrt = [
    ('TMRT-103a', '103a', '北屯總站', 'Beitun Main', 24.1820, 120.7130),
    ('TMRT-110', '110', '文心崇德', 'Wenxin Chongde', 24.1720, 120.6850),
    ('TMRT-112', '112', '文心森林公園', 'Wenxin Forest Park', 24.1450, 120.6480),
    ('TMRT-119', '119', '高鐵臺中站', 'HSR Taichung', 24.1120, 120.6150),
  ];
  final trtc = [
    ('TRTC-BL12', 'BL12', '台北車站', 'Taipei Main', 25.0460, 121.5170),
    ('TRTC-BL13', 'BL13', '善導寺', 'Shandao Temple', 25.0447, 121.5230),
  ];
  Map<String, Object?> st((String, String, String, String, double, double) s,
          String op, String line) =>
      {
        'uid': s.$1,
        'operator': op,
        'code': s.$2,
        'name': n(s.$3, s.$4),
        'lat': s.$5,
        'lon': s.$6,
        'address': '${s.$3}站',
        'lineUids': [line],
        'groupId': 'G-${s.$1}',
      };
  final stations = [
    for (final s in tmrt) st(s, 'TMRT', 'TMRT-G'),
    for (final s in trtc) st(s, 'TRTC', 'TRTC-BL')
  ];
  return {
    'version': 'test-1',
    'systems': [
      {
        'code': 'TMRT',
        'name': n('台中捷運', 'Taichung Metro'),
        'cityCodes': ['TXG'],
        'lineUids': ['TMRT-G'],
        'stationCount': tmrt.length,
        'coverage': {
          'shape': true,
          'facilityStations': 4,
          'transferStations': 1
        },
      },
      {
        'code': 'TRTC',
        'name': n('臺北捷運', 'Taipei Metro'),
        'cityCodes': ['TPE'],
        'lineUids': ['TRTC-BL'],
        'stationCount': trtc.length,
        'coverage': {
          'shape': true,
          'facilityStations': 2,
          'transferStations': 1
        },
      },
    ],
    'lines': [
      {
        'uid': 'TMRT-G',
        'operator': 'TMRT',
        'id': 'G',
        'name': n('綠線', 'Green Line'),
        'color': '8CC540',
        'stationUids': [for (final s in tmrt) s.$1],
        'edges': [
          for (var i = 0; i < tmrt.length - 1; i++) [tmrt[i].$1, tmrt[i + 1].$1]
        ],
        'hasShape': true,
      },
      {
        'uid': 'TRTC-BL',
        'operator': 'TRTC',
        'id': 'BL',
        'name': n('板南線', 'Bannan Line'),
        'color': '0070BD',
        'stationUids': [for (final s in trtc) s.$1],
        'edges': [
          [trtc[0].$1, trtc[1].$1]
        ],
        'hasShape': true,
      },
    ],
    'stations': stations,
    'links': [
      for (var i = 0; i < tmrt.length - 1; i++)
        {'a': tmrt[i].$1, 'b': tmrt[i + 1].$1, 'kind': 'same_system'},
    ],
    'groups': [
      for (final s in stations)
        {
          'id': s['groupId'],
          'operator': s['operator'],
          'name': s['name'],
          'lat': s['lat'],
          'lon': s['lon'],
          'stationUids': [s['uid']],
          'codes': [s['code']],
          'lineUids': s['lineUids'],
        }
    ],
    'routes': [
      {
        'id': 'TMRT-G-0',
        'lineUid': 'TMRT-G',
        'direction': 0,
        'name': n('往高鐵臺中站', 'To HSR Taichung'),
        'stationUids': [for (final s in tmrt) s.$1]
      },
      {
        'id': 'TMRT-G-1',
        'lineUid': 'TMRT-G',
        'direction': 1,
        'name': n('往北屯總站', 'To Beitun Main'),
        'stationUids': [for (final s in tmrt.reversed) s.$1]
      },
    ],
    'candidateLinks': <Object?>[],
  };
}

Map<String, Object?> metroShapes() => {
      'shapes': [
        {
          'lineUid': 'TMRT-G',
          'segments': [
            [
              [120.7130, 24.1820],
              [120.6850, 24.1720],
              [120.6480, 24.1450],
              [120.6150, 24.1120],
            ]
          ],
        }
      ]
    };

Map<String, Object?> metroStationDetail() => {
      'uid': 'TMRT-112',
      'facilities': {
        'elevators': [
          {'description': '1 號出口電梯', 'floor': 'B1'}
        ],
        'infoSpots': <Object?>[],
        'drinkingFountains': <Object?>[],
        'toilets': [
          {'description': '大廳層', 'floor': 'B1'}
        ],
      },
      'access': {
        'bus': [
          {
            'operatorName': {'zh': '台中客運', 'en': 'Taichung Bus'},
            'stationName': {'zh': '文心崇德', 'en': 'Wenxin Chongde'}
          }
        ]
      },
    };

Map<String, Object?> airports() => {
      'airports': {
        for (final (code, zh, color) in [
          ('TPE', '桃園國際機場', '#7E57C2'),
          ('TSA', '臺北松山機場', '#1E88E5'),
          ('RMQ', '臺中國際機場', '#43A047')
        ])
          code: {
            'name': zh,
            'iataCode': code,
            'area': 12.0,
            'terminals': 2,
            'annualPassengers': 1000000,
            'phone': '03-2735081',
            'primaryColor': color,
            'transport': [
              {'type': 'bus', 'name': '機場巴士', 'description': '往市區'},
            ],
            // 與正式後端一致：transportRoute 是陣列（先前寫成物件，導致主機測試中航空頁永遠載入失敗）。
            'transportRoute': [
              {
                'type': 'bus',
                'routeId': '1819',
                'name': '國光 1819',
                'operator': '國光客運'
              },
            ],
          }
      }
    };

/// 從 TDX 請求的 `$filter=StationID eq 'BL12'` 取出站碼（fixture 依此回傳同一站的資料）。
String _stationOf(http.BaseRequest r, {String fallback = 'BL12'}) {
  final f = r.url.queryParameters[r'$filter'] ?? '';
  return RegExp(r"StationID eq '([^']+)'").firstMatch(f)?.group(1) ?? fallback;
}

Map<String, String> _tdxName(String zh, String en) => {'Zh_tw': zh, 'En': en};

const _allDays = {
  'Monday': true,
  'Tuesday': true,
  'Wednesday': true,
  'Thursday': true,
  'Friday': true,
  'Saturday': true,
  'Sunday': true,
  'NationalHolidays': true,
};

/// /v2/Rail/Metro/LiveBoard：兩個方向，一筆有預估分鐘、一筆 EstimateTime 為 null（OAS nullable）。
List<Map<String, Object?>> metroLiveBoard(http.BaseRequest r) {
  final st = _stationOf(r);
  return [
    {
      'LineNO': 'BL',
      'LineID': 'BL',
      'LineName': _tdxName('板南線', 'Bannan Line'),
      'StationID': st,
      'StationName': _tdxName('台北車站', 'Taipei Main Station'),
      'TripHeadSign': '往南港展覽館',
      'DestinationStaionID': 'BL23',
      'DestinationStationID': 'BL23',
      'DestinationStationName':
          _tdxName('南港展覽館', 'Taipei Nangang Exhibition Center'),
      'ServiceStatus': 0,
      'EstimateTime': 3,
      'SrcUpdateTime': '2026-11-23T08:00:00+08:00',
      'UpdateTime': '2026-11-23T08:00:05+08:00',
    },
    {
      'LineNO': 'BL',
      'LineID': 'BL',
      'LineName': _tdxName('板南線', 'Bannan Line'),
      'StationID': st,
      'StationName': _tdxName('台北車站', 'Taipei Main Station'),
      'TripHeadSign': '往頂埔',
      'DestinationStaionID': 'BL01',
      'DestinationStationID': 'BL01',
      'DestinationStationName': _tdxName('頂埔', 'Dingpu'),
      'ServiceStatus': 0,
      'EstimateTime': null,
      'SrcUpdateTime': '2026-11-23T08:00:00+08:00',
      'UpdateTime': '2026-11-23T08:00:05+08:00',
    },
  ];
}

String _hhmm(int m) =>
    '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

/// /v2/Rail/Metro/StationTimeTable：06:00–23:54 每 6 分鐘一班，全週適用。
List<Map<String, Object?>> metroStationTimetable(http.BaseRequest r) {
  final st = _stationOf(r);
  return [
    for (final (dest, destEn, dir) in [
      ('南港展覽館', 'Taipei Nangang Exhibition Center', 0),
      ('頂埔', 'Dingpu', 1)
    ])
      {
        'LineID': 'BL',
        'RouteID': 'BL-1',
        'StationID': st,
        'StationName': _tdxName('台北車站', 'Taipei Main Station'),
        'Direction': dir,
        'DestinationStaionID': dir == 0 ? 'BL23' : 'BL01',
        'DestinationStationName': _tdxName(dest, destEn),
        'ServiceDay': {'ServiceTag': '平日', ..._allDays},
        'Timetables': [
          for (var m = 360; m < 1440; m += 6)
            {
              'Sequence': (m - 360) ~/ 6 + 1,
              'TrainNo': '',
              'ArrivalTime': _hhmm(m),
              'DepartureTime': _hhmm(m),
              'TrainType': 0
            },
        ],
        'SrcUpdateTime': '2026-11-01T00:00:00+08:00',
        'UpdateTime': '2026-11-01T00:00:00+08:00',
        'VersionID': 1,
      }
  ];
}

List<Map<String, Object?>> metroFirstLast(http.BaseRequest r) => [
      {
        'LineID': 'G',
        'StationID': _stationOf(r, fallback: '110'),
        'StationName': _tdxName('文心崇德', 'Wenxin Chongde'),
        'TripHeadSign': '往高鐵臺中站',
        'DestinationStaionID': '119',
        'DestinationStationName': _tdxName('高鐵臺中站', 'HSR Taichung Station'),
        'TrainType': 0,
        'FirstTrainTime': '06:00',
        'LastTrainTime': '23:59',
        'ServiceDay': {'ServiceTag': '每日', ..._allDays},
        'SrcUpdateTime': '2026-11-01T00:00:00+08:00',
        'UpdateTime': '2026-11-01T00:00:00+08:00',
        'VersionID': 1,
      }
    ];

List<Map<String, Object?>> metroExits(http.BaseRequest r) => [
      for (final (id, zh, elevator) in [
        ('1', '1號出口', true),
        ('2', '2號出口', false)
      ])
        {
          'StationID': _stationOf(r, fallback: '110'),
          'StationName': _tdxName('文心崇德', 'Wenxin Chongde'),
          'ExitID': id,
          'ExitName': _tdxName(zh, 'Exit $id'),
          'ExitPosition': {'PositionLon': 120.685, 'PositionLat': 24.172},
          'LocationDescription': '文心路與崇德路口',
          'Stair': true,
          'Escalator': 1,
          'Elevator': elevator,
          'SrcUpdateTime': '2026-11-01T00:00:00+08:00',
          'UpdateTime': '2026-11-01T00:00:00+08:00',
          'VersionID': 1,
        }
    ];

List<Map<String, Object?>> metroFrequency(http.BaseRequest r) => [
      for (final line in ['G', 'BL'])
        {
          'LineID': line,
          'RouteID': '$line-1',
          'TrainType': 0,
          'ServiceDay': {'ServiceTag': '每日', ..._allDays},
          'OperationTime': {'StartTime': '06:00', 'EndTime': '24:00'},
          'Headways': [
            {
              'PeakFlag': '0',
              'StartTime': '00:00',
              'EndTime': '23:59',
              'MinHeadwayMins': 4,
              'MaxHeadwayMins': 8
            },
          ],
          'SrcUpdateTime': '2026-11-01T00:00:00+08:00',
          'UpdateTime': '2026-11-01T00:00:00+08:00',
          'VersionID': 1,
        }
    ];

/// 測試用 GPS 所在城市（測試中可改成其他 TDX 城市代碼來模擬換城市）。
String kFakeDistrictCity = 'Taichung';

List<FixtureRule> kFixtureRules = [
  // 其他 POST 到 token 端點的請求（App 已不再向 Token 服務換 TDX Token，保留以免外掛請求落空）
  FixtureRule('token', RegExp(r'token', caseSensitive: false),
      (_) => {'token': 'test-token'},
      method: 'POST'),

  // 自家後端：取代 MySQL 直連的唯讀端點（第二期）。回應形狀與 mysql2 相同：
  // JSON 欄位是物件、int 是數字；HSR_Station 的名稱／座標是 text 欄位（字串）。
  // 必須排在 TDX 規則之前，且具體路徑排在 /api/bus/:routeId 之前。
  FixtureRule(
      'backend-bus-names',
      'api/bus/names',
      (_) => [
            for (final r in kBusRoutesSeed)
              {'RouteName': r['RouteName'], 'RouteID': r['RouteID']}
          ]),
  FixtureRule(
      'backend-bus-lookup', 'api/bus/lookup', (_) => kBusRoutesSeed.first),
  FixtureRule(
      'backend-bus-by-names', 'api/bus/by-names', (_) => kBusRoutesSeed),
  FixtureRule(
      'backend-bus-with-stops',
      'api/bus/with-stops',
      (_) => {
            'route': kBusRoutesSeed.first,
            'stops': [
              {'Stops': kBusStops300},
              {'Stops': kBusStops300.reversed.toList()},
            ],
          }),
  FixtureRule('backend-taiwantrip-routes', 'api/bus/taiwantrip/routes',
      (_) => <Object?>[]),
  FixtureRule(
      'backend-taiwantrip-stations',
      'api/bus/taiwantrip/stations/search',
      (_) => [
            {'StationName': _name('烏來', 'Wulai')}
          ]),
  FixtureRule(
      'backend-bus-station-search',
      'api/bus/stations/search',
      (_) => [
            for (final s in kBusStops300) {'StationName': s['StopName']}
          ]),
  FixtureRule(
      'backend-bus-station-info',
      'api/bus/stations/info',
      (_) => [
            for (final s in kBusStops300.take(2))
              {
                'StationID': s['StationID'],
                'StationPosition': s['StopPosition']
              }
          ]),
  FixtureRule(
      'backend-bus-route-stops',
      RegExp(r'api/bus/[^/?]+/stops'),
      (_) => [
            {
              'RouteUID': 'TXG300',
              'RouteID': '300',
              'RouteName': _name('300', '300'),
              'SubRouteUID': 'TXG3000',
              'SubRouteName': _name('300', '300'),
              'Direction': 0,
              'City': 'Taichung',
              'Stops': kBusStops300,
            }
          ]),
  FixtureRule('backend-bus-route-by-id', RegExp(r'api/bus/[^/?]+\?'),
      (_) => kBusRoutesSeed.first),
  FixtureRule(
      'backend-bus-routes', RegExp(r'api/bus\?'), (_) => kBusRoutesSeed),
  FixtureRule(
      'backend-tra-facility', RegExp(r'api/rail/tra/stations/[^/?]+/facility'),
      (r) {
    // 與正式後端（2026-12-09 實測）相同的 mysql2 形狀：facility 是 TDX v3 StationFacility 的
    // 巢狀物件（StationName 物件、FacilityMapURLs／Elevators 陣列），不是舊 MySQL 的攤平欄位
    // （StationNameZh_tw、FacilityMapURLs0MapURL）。每站 facility、station 各 1 筆。
    final id = r.url.pathSegments[r.url.pathSegments.length - 2];
    final station = kTraStations.firstWhere((s) => s['StationID'] == id,
        orElse: () => const {});
    if (station.isEmpty) return {'facility': const [], 'station': const []};
    return {
      'facility': [
        {
          'StationID': id,
          'StationName': {...station['StationName']! as Map, 'Kr': null},
          'Toilets': const [],
          'Elevators': const [
            {'Description': '8 車 (往 1F 大廳)'}
          ],
          'FacilityMapURLs': const [
            {
              'MapURL':
                  'https://www.trc.com.tw/tra-tip-web/tip/img/fixture-b3.png',
              'MapName': {'En': '', 'Zh_tw': '地下3樓平面圖'},
              'FloorLevel': '',
            }
          ],
          'InformationSpots': const [],
          'DrinkingFountains': const [],
        }
      ],
      'station': [station],
    };
  }),
  FixtureRule(
      'backend-tra-stations',
      'api/rail/tra/stations',
      (_) => [
            for (final s in kTraStations)
              {...s, 'LocationCity': '臺中市', 'LocationTown': '中區'}
          ]),
  FixtureRule('backend-tra-mileage', 'api/rail/tra/mileage',
      (_) => {'error': 'Mileage data not available'},
      status: 404),
  FixtureRule(
      'backend-hsr-stations',
      'api/rail/hsr/stations',
      (_) => [
            for (final s in kThsrStations)
              {
                'StationID': s['StationID'],
                'StationName': jsonEncode(s['StationName']),
                'StationPosition': jsonEncode(s['StationPosition']),
                'URL': '',
              }
          ]),
  FixtureRule(
      'backend-rail-find', 'api/rail/stations/find', (_) => kTraStations[1]),
  FixtureRule(
      'backend-bike-stations',
      'api/bike/stations',
      (_) => [
            for (final s in kBikeStations) {...s, 'AuthorityID': 'TXG'}
          ]),
  FixtureRule('backend-parking', 'api/parking/offstreet', (_) => <Object?>[]),
  FixtureRule('backend-ev-points',
      RegExp(r'api/ev/stations/[^/?]+/charging-points'), (_) => <Object?>[]),
  FixtureRule('backend-ev-stations', 'api/ev/stations', (_) => <Object?>[]),

  // 公車
  FixtureRule('bus-route-300', RegExp(r'/Bus/Route/City/\w+/300'),
      (_) => [kBusRoute300]),
  FixtureRule('bus-route-city', RegExp(r'/Bus/Route/(City|InterCity)'),
      (_) => [kBusRoute300]),
  FixtureRule(
      'bus-stop-of-route',
      RegExp(r'/Bus/(Display)?StopOfRoute/'),
      (_) => [
            {
              'RouteUID': 'TXG300',
              'RouteID': '300',
              'RouteName': _name('300', '300'),
              'SubRouteUID': 'TXG3000',
              'Direction': 0,
              'Stops': kBusStops300,
            }
          ]),
  FixtureRule(
      'bus-eta', RegExp(r'/Bus/EstimatedTimeOfArrival/'), (_) => _eta()),
  FixtureRule(
      'bus-realtime',
      RegExp(r'/Bus/RealTime(ByFrequency|NearStop)/'),
      (_) => [
            {
              'PlateNumb': 'KKA-0300',
              'RouteUID': 'TXG300',
              'RouteName': _name('300', '300'),
              'Direction': 0,
              'StopUID': 'TXG1004',
              'StopName': _name('市政府', 'Taichung City Hall'),
              'StopSequence': 4,
              'BusPosition': {'PositionLat': 24.1618, 'PositionLon': 120.6469},
              'A2EventType': 1,
              'DutyStatus': 0,
              'BusStatus': 0,
              'GPSTime': '2026-11-20T08:00:00+08:00',
            }
          ]),
  FixtureRule(
      'bus-station-nearby',
      RegExp(r'/Bus/(Station|Stop)/NearBy'),
      (_) => [
            for (final s in kBusStops300.take(3))
              {
                'StationUID': 'TXG${s['StationID']}',
                'StationID': s['StationID'],
                'StationName': s['StopName'],
                'StationPosition': s['StopPosition'],
                'Stops': [
                  {
                    'StopUID': s['StopUID'],
                    'StopName': s['StopName'],
                    'RouteUID': 'TXG300',
                    'RouteName': _name('300', '300'),
                  }
                ],
              }
          ]),
  FixtureRule('bus-alert', RegExp(r'/Bus/Alert/'), (_) => <Object?>[]),
  FixtureRule(
      'bus-shape',
      RegExp(r'/Bus/Shape/'),
      (_) => [
            {
              'RouteUID': 'TXG300',
              'Direction': 0,
              'Geometry': 'LINESTRING(120.5786 24.2269, 120.6868 24.1372)'
            }
          ]),

  // 國道路段／即時車速／CMS（欄位與 2026-12-11 經後端代理取得的正式回應一致）
  // 市區道路消息（正式形狀：{ Newses: [...] }）。
  FixtureRule(
    'road-news-city',
    RegExp(r'/Road/Traffic/Live/News/City/'),
    (_) => {'AuthorityCode': 'TXG', 'Newses': <Object?>[]},
  ),
  FixtureRule(
    'freeway-sections',
    RegExp(r'/Road/Traffic/Section/Freeway'),
    (_) => {
      'Sections': [
        for (final (id, dir, start, end, s, e) in [
          ('0001', 'S', '基隆端', '基隆', '0K+000', '1K+100'),
          ('0003', 'S', '基隆', '八堵', '1K+100', '2K+600'),
          ('0002', 'N', '基隆', '基隆端', '1K+100', '0K+000'),
        ])
          {
            'SectionID': id,
            'SectionName': '國道1號($start到$end)',
            'RoadID': '000010',
            'RoadName': '國道1號',
            'RoadDirection': dir,
            'RoadSection': {'Start': start, 'End': end},
            'SectionLength': 1.1,
            'SectionMile': {'StartKM': s, 'EndKM': e},
            'SpeedLimit': 100,
          },
        {
          'SectionID': '3001',
          'RoadID': '000030',
          'RoadName': '國道3號',
          'RoadDirection': 'S',
          'RoadSection': {'Start': '基金', 'End': '大華系統'},
          'SectionMile': {'StartKM': '0K+000', 'EndKM': '3K+000'},
          'SpeedLimit': 90,
        },
      ],
    },
  ),
  FixtureRule(
    'freeway-live',
    RegExp(r'/Road/Traffic/Live/Freeway'),
    (_) => {
      'LiveTraffics': [
        {
          'SectionID': '0001',
          'TravelTime': 53,
          'TravelSpeed': 71,
          'DataCollectTime': '2026-12-11T02:06:00+08:00',
        },
        {
          'SectionID': '0003',
          'TravelTime': 160,
          'TravelSpeed': 35,
          'DataCollectTime': '2026-12-11T02:06:00+08:00',
        },
        {
          'SectionID': '0002',
          'TravelTime': 58,
          'TravelSpeed': 91,
          'DataCollectTime': '2026-12-11T02:06:00+08:00',
        },
      ],
    },
  ),
  FixtureRule(
    'freeway-cms-live',
    RegExp(r'/Road/Traffic/Live/CMS/Freeway'),
    (_) => {
      'CMSLives': [
        {
          'CMSID': 'CMS-N1-S-0.730-M',
          'Messages': [
            {'Text': '至  汐止  約 7分', 'Type': 1, 'Priority': 20},
          ],
          'DataCollectTime': '2026-12-11T02:04:00+08:00',
        },
        {'CMSID': 'CMS-N1-N-1.000-M', 'Messages': <Object?>[]},
      ],
    },
  ),
  FixtureRule(
    'freeway-cms',
    RegExp(r'/Road/Traffic/CMS/Freeway'),
    (_) => {
      'CMSs': [
        {
          'CMSID': 'CMS-N1-S-0.730-M',
          'PositionLon': 121.7304291,
          'PositionLat': 25.1176049,
          'RoadID': '000010',
          'RoadName': '國道1號',
          'RoadDirection': 'S',
          'LocationMile': '0K+730',
        },
        {
          'CMSID': 'CMS-N1-N-1.000-M',
          'PositionLon': 121.73,
          'PositionLat': 25.12,
          'RoadID': '000010',
          'RoadName': '國道1號',
          'RoadDirection': 'N',
          'LocationMile': '1K+000',
        },
      ],
    },
  ),

  // 路況：TDX 國道即時事件（欄位與 2026-11-24 實機探針取得的正式回應一致）
  FixtureRule(
      'freeway-events',
      RegExp(r'/Traffic/RoadEvent/LiveEvent/Freeway'),
      (_) => {
            'LiveEvents': [
              {
                'EventID': 'TEST-EVENT-1',
                'EventTitle': '天候事件',
                'Description': '國道三號 南向 42K+000 天候事件-天候不佳',
                'EventType': 5,
                'Positions': 'POINT(120.6469 24.1618)',
                'Location': {
                  'FreeExpressHighway': {'RoadName': '國道3號', 'Direction': 'S'}
                },
                'Impact': {'Description': '天候不佳', 'BlockedLanes': 0},
                'Source': '高速公路局',
                'PublishTime': '2026-11-24T04:34:32+08:00',
                'LastUpdateTime': '2026-11-24T04:40:00+08:00',
              },
              {
                'EventID': 'TEST-EVENT-2',
                'EventTitle': '施工',
                'Description': '國道一號 北向 100K+200 道路施工',
                'EventType': 3,
                'Location': {
                  'FreeExpressHighway': {'RoadName': '國道1號', 'Direction': 'N'}
                },
                'Impact': {'Description': '外側車道封閉', 'BlockedLanes': 1},
                'Source': '高速公路局',
                'PublishTime': '2026-11-24T05:00:00+08:00',
                'LastUpdateTime': '2026-11-24T05:10:00+08:00',
              },
            ],
          }),

  // 自行車
  // 路邊停車（2026-12-11 實測臺中形狀）：一段有空位、一段已滿、一段沒有即時資料。
  FixtureRule(
    'onstreet-availability',
    RegExp(r'/Parking/OnStreet/ParkingSegmentAvailability/City/Taichung'),
    (_) => {
      'AuthorityCode': 'TXG',
      'CurbParkingSegmentAvailabilities': [
        {
          'ParkingSegmentID': 'SEG-NEAR',
          'ParkingSegmentName': {'Zh_tw': '惠中路(市政路-文心路)'},
          'TotalSpaces': 23,
          'AvailableSpaces': 5,
          'ServiceStatus': 1,
          'FullStatus': 0,
          'DataCollectTime': '2026-12-11T03:29:48+08:00',
        },
        {
          'ParkingSegmentID': 'SEG-FULL',
          'ParkingSegmentName': {'Zh_tw': '市政路(惠中路-文心路)'},
          'TotalSpaces': 10,
          'AvailableSpaces': 0,
          'ServiceStatus': 1,
          'FullStatus': 1,
          'DataCollectTime': '2026-12-11T03:29:48+08:00',
        },
      ],
    },
  ),
  FixtureRule(
    'onstreet-segments',
    RegExp(r'/Parking/OnStreet/ParkingSegment/City/Taichung'),
    (_) => {
      'AuthorityCode': 'TXG',
      'ParkingSegments': [
        {
          'ParkingSegmentID': 'SEG-FAR',
          'ParkingSegmentName': {'Zh_tw': '河南路'},
          'ParkingSegmentPosition': {
            'PositionLat': 24.17567,
            'PositionLon': 120.650259,
          },
          'Description': '河南路(逢大路~福星路)',
          'FareDescription': '每日收費; 差別費率；15元/三十分鐘；大型車加倍',
        },
        {
          'ParkingSegmentID': 'SEG-NEAR',
          'ParkingSegmentName': {'Zh_tw': '惠中路'},
          'ParkingSegmentPosition': {
            'PositionLat': 24.1618,
            'PositionLon': 120.6469,
          },
          'Description': '惠中路(市政路~文心路)',
          'FareDescription': '每日收費; 20元/時',
        },
        {
          'ParkingSegmentID': 'SEG-FULL',
          'ParkingSegmentName': {'Zh_tw': '市政路'},
          'ParkingSegmentPosition': {
            'PositionLat': 24.1625,
            'PositionLon': 120.6475,
          },
          'FareDescription': '每日收費; 20元/時',
        },
      ],
    },
  ),
  // 其他縣市：正式回應是物件＋空陣列（例如基隆 ParkingSegments: []）。
  FixtureRule(
    'onstreet-availability-empty',
    RegExp(r'/Parking/OnStreet/ParkingSegmentAvailability/City/'),
    (_) => {'CurbParkingSegmentAvailabilities': <Object?>[]},
  ),
  FixtureRule(
    'onstreet-segments-empty',
    RegExp(r'/Parking/OnStreet/ParkingSegment/City/'),
    (_) => {'ParkingSegments': <Object?>[]},
  ),
  // 自行車道（2026-12-11 實測形狀；新竹市回 400、其他未列縣市回空陣列）。
  FixtureRule(
    'cycling-hsinchu',
    RegExp(r'/Cycling/Shape/City/Hsinchu\b'),
    (_) => {'message': 'not supported'},
    status: 400,
  ),
  FixtureRule(
    'cycling-taichung',
    RegExp(r'/Cycling/Shape/City/Taichung'),
    (_) => [
      {
        'RouteName': 'i遊甲水勇腳挑戰行',
        'CityCode': 'TXG',
        'City': '台中市',
        'Town': '清水區',
        'RoadSectionStart': '清水車站',
        'RoadSectionEnd': '大甲車站、高美濕地',
        'CyclingLength': 38000,
        'Geometry':
            'MULTILINESTRING ((120.626874 24.344453,120.626606 24.344566,120.6 24.35),(120.55 24.33,120.56 24.34))',
        'EncodedPolyline': '',
      },
      {
        'RouteName': '旱溪自行車道',
        'City': '台中市',
        'Town': '東區',
        'CyclingLength': 5200,
        'Geometry': 'MULTILINESTRING ((120.70 24.13,120.71 24.14))',
      },
      {'RouteName': '沒有線段', 'Geometry': ''},
    ],
  ),
  FixtureRule('bike-station', RegExp(r'/Bike/Station/'), (_) => kBikeStations),
  FixtureRule('bike-availability', RegExp(r'/Bike/Availability/'),
      (_) => kBikeAvailability),

  // 鐵路
  // TDX 台鐵單一車次（v2 DailyTimetable/TrainNo）：9999 代表當天沒有此車次（正式 API 回空陣列）。
  FixtureRule('tra-train-no', RegExp(r'/v2/Rail/TRA/DailyTimetable/TrainNo/'),
      (r) {
    if (r.url.path.contains('/TrainNo/9999/')) return <Object?>[];
    return [
      {
        'TrainDate': '2026-11-24',
        'DailyTrainInfo': {
          'TrainNo': '152',
          'Direction': 0,
          'StartingStationID': '5050',
          'StartingStationName': {'Zh_tw': '潮州', 'En': 'Chaozhou'},
          'EndingStationID': '1000',
          'EndingStationName': {'Zh_tw': '臺北', 'En': 'Taipei'},
          'TrainTypeName': {'Zh_tw': '自強', 'En': 'Tze-Chiang'},
        },
        'StopTimes': [
          {
            'StopSequence': 1,
            'StationID': '5050',
            'StationName': {'Zh_tw': '潮州', 'En': 'Chaozhou'},
            'ArrivalTime': '06:00',
            'DepartureTime': '06:00'
          },
          {
            'StopSequence': 2,
            'StationID': '1000',
            'StationName': {'Zh_tw': '臺北', 'En': 'Taipei'},
            'ArrivalTime': '10:30',
            'DepartureTime': '10:30'
          },
        ],
      }
    ];
  }),
  FixtureRule('tra-station-v3', RegExp(r'/v3/Rail/TRA/Station'),
      (_) => {'Stations': kTraStations}),
  // 臺鐵營運通阻：平時只有「全線營運正常」（Status 1，不列入通阻）。
  FixtureRule(
    'tra-alert',
    RegExp(r'/v3/Rail/TRA/Alert'),
    (_) => {
      'AuthorityCode': 'TRA',
      'Alerts': [
        {
          'Title': '全線營運正常',
          'Status': 1,
          'UpdateTime': '2026-12-09T15:29:00+08:00',
        },
      ],
    },
  ),
  // 臺鐵站間票價（2026-12-11 實測臺北→臺中形狀，節錄：短程方向 4 個級距＋繞行方向 1 筆）。
  FixtureRule('tra-odfare', RegExp(r'/v3/Rail/TRA/ODFare/'), (_) {
    Map<String, Object?> row(
      int type,
      int dir,
      double km,
      int adult,
      int child,
    ) =>
        {
          'OriginStationID': '1000',
          'DestinationStationID': '3300',
          'Direction': dir,
          'TrainType': type,
          'TravelDistance': km,
          'Fares': [
            {'TicketType': 1, 'FareClass': 1, 'CabinClass': 1, 'Price': adult},
            {'TicketType': 1, 'FareClass': 3, 'CabinClass': 1, 'Price': child},
          ],
        };
    return {
      'ODFares': [
        row(4, 0, 711.3, 1345, 673),
        row(1, 1, 164.6, 500, 250),
        row(3, 1, 164.6, 500, 250),
        row(4, 1, 164.6, 386, 193),
        row(6, 1, 164.6, 322, 161),
        row(7, 1, 164.6, 174, 87),
      ],
    };
  }),
  FixtureRule(
      'tra-v3',
      RegExp(r'/v3/Rail/TRA/'),
      (_) => <String, Object?>{
            'TrainLiveBoards': <Object?>[],
            'StationLiveBoards': <Object?>[],
            'TrainTimetables': <Object?>[],
            'StationTimetables': <Object?>[],
          }),
  FixtureRule('tra-station', RegExp(r'/Rail/TRA/Station'), (_) => kTraStations),
  FixtureRule(
      'thsr-station', RegExp(r'/Rail/THSR/Station'), (_) => kThsrStations),
  // 高鐵站間票價（2026-12-11 實測南港→左營形狀）。
  FixtureRule(
    'thsr-odfare',
    RegExp(r'/Rail/THSR/ODFare/'),
    (_) => [
      {
        'OriginStationID': '0990',
        'DestinationStationID': '1070',
        'Direction': 0,
        'Fares': [
          {'TicketType': 1, 'FareClass': 1, 'CabinClass': 1, 'Price': 1530},
          {'TicketType': 1, 'FareClass': 1, 'CabinClass': 2, 'Price': 2500},
          {'TicketType': 1, 'FareClass': 1, 'CabinClass': 3, 'Price': 1480},
          {'TicketType': 1, 'FareClass': 9, 'CabinClass': 1, 'Price': 765},
          {'TicketType': 1, 'FareClass': 9, 'CabinClass': 2, 'Price': 1250},
          {'TicketType': 1, 'FareClass': 9, 'CabinClass': 3, 'Price': 740},
          {'TicketType': 8, 'FareClass': 1, 'CabinClass': 1, 'Price': 1450},
        ],
      },
    ],
  ),

  // TDX 進階：座標 → 行政區（城市自動判斷）
  FixtureRule(
      'tdx-district',
      'GeoLocating/District',
      (_) => [
            {
              'City': kFakeDistrictCity,
              'CityName': '',
              'Town': '西屯區',
              'District': '西屯區'
            }
          ]),

  // TDX 捷運（OAS：/v2/Rail/Metro/*）
  FixtureRule(
      'metro-liveboard', RegExp(r'/Rail/Metro/LiveBoard/'), metroLiveBoard),
  FixtureRule('metro-station-timetable',
      RegExp(r'/Rail/Metro/StationTimeTable/'), metroStationTimetable),
  FixtureRule('metro-first-last', RegExp(r'/Rail/Metro/FirstLastTimetable/'),
      metroFirstLast),
  FixtureRule('metro-exit', RegExp(r'/Rail/Metro/StationExit/'), metroExits),
  FixtureRule(
      'metro-frequency', RegExp(r'/Rail/Metro/Frequency/'), metroFrequency),

  // 自家後端（AppConfig.serviceUrl／METRO_API_BASE 未設定時為相對路徑）
  FixtureRule('metro-catalog', 'api/metro/v2/catalog', (_) => metroCatalog()),
  FixtureRule('metro-shapes', 'api/metro/v2/shapes', (_) => metroShapes()),
  FixtureRule('metro-station', RegExp(r'api/metro/v2/station'),
      (_) => metroStationDetail()),
  FixtureRule('airports', 'api/airports', (_) => airports()),
  FixtureRule('tra-backend-train', RegExp(r'api/train\?'), (_) => <Object?>[]),

  // 天氣（中央氣象署）
  FixtureRule(
      'weather',
      'opendata.cwa.gov.tw',
      (_) => {
            'success': 'true',
            'records': {'location': <Object?>[], 'Locations': <Object?>[]},
          }),

  // App 更新檢查（GitHub Releases）
  FixtureRule(
      'github-release',
      'api.github.com',
      (_) => {
            'tag_name': 'v1.2.1',
            'name': '1.2.1',
            'html_url': 'https://github.com/RSMN574/release',
            'body': '測試版本說明',
            'assets': <Object?>[],
          }),

  // Google Places 等
  FixtureRule('google-maps-api', 'maps.googleapis.com',
      (_) => {'results': <Object?>[], 'status': 'ZERO_RESULTS'}),

  // 其餘 TDX：v2/v3 預設空陣列／空物件（空資料情境）
  // 船運（2026-12-11 實測形狀節錄）：營運中、暫停營運、資料中的「測試」航線。
  FixtureRule(
      'ship-route',
      RegExp(r'/v3/Ship/Route'),
      (_) => {
            'AuthorityCode': 'MPB',
            'Routes': [
              {
                'RouteID': 'DGLQ',
                'RouteName': {'Zh_tw': '東港—小琉球', 'En': 'Donggang－Liuqiu'},
                'ServiceStatus': 1,
                'Description': '屏東東港漁港—屏東小琉球航程約30分鐘',
                'Operators': [
                  {'OperatorID': 'MPB45125645'},
                ],
                'StartPortID': 'TWDNK',
                'StartPortName': '東港漁港',
                'EndPortID': 'TW001',
                'EndPortName': '小琉球白沙港',
                'TicketPriceDescription': {
                  'Zh_tw': '東港→小琉球約250元',
                  'En': 'Adult NT\$250',
                },
                'RouteType': 2,
                'Vessels': [
                  {
                    'VesselID': '015352',
                    'VesselName': {'Zh_tw': '泰富1號', 'En': 'TAIFU NO.1'},
                  },
                ],
                'RouteMapURL':
                    'https://www.cwa.gov.tw/V8/C/M/bluehighway_type.html?id=AD',
                'RouteDistance': 8.9,
              },
              {
                'RouteID': 'TCPT',
                'RouteName': {'Zh_tw': '臺中-平潭'},
                'ServiceStatus': 0,
                'Description': '臺中港—平潭',
                'Operators': <Object?>[],
                'StartPortID': 'TWTXG',
                'EndPortID': 'CNFOC',
                'TicketPriceDescription': {'Zh_tw': '成人(標準艙)\$4,000'},
                'RouteType': 4,
                'Vessels': <Object?>[],
                'NonServicePeriod': {
                  'StartDate': '2025-10-21',
                  'EndDate': '2026-10-21',
                },
              },
              {
                'RouteID': 'FGGI01',
                'RouteName': {'Zh_tw': '測試'},
                'ServiceStatus': 0,
                'StartPortID': 'TWKEL',
                'EndPortID': 'TWKYD',
                'Operators': <Object?>[],
                'Vessels': <Object?>[],
              },
            ],
          }),
  FixtureRule(
      'ship-port',
      RegExp(r'/v3/Ship/Port'),
      (_) => {
            'Ports': [
              {
                'PortID': 'TWDNK',
                'PortName': {'Zh_tw': '東港漁港', 'En': 'Donggang'},
                'PortPosition': {
                  'PositionLat': 22.4646,
                  'PositionLon': 120.4436
                },
                'City': '屏東縣'
              },
              {
                'PortID': 'TW001',
                'PortName': {'Zh_tw': '小琉球白沙港', 'En': 'Baisha'},
                'PortPosition': {
                  'PositionLat': 22.3524,
                  'PositionLon': 120.3700
                },
                'City': '屏東縣'
              },
              {
                'PortID': 'TWTXG',
                'PortName': {'Zh_tw': '臺中港'},
                'PortPosition': {
                  'PositionLat': 24.2900,
                  'PositionLon': 120.5000
                },
                'City': '臺中市'
              },
              {
                'PortID': 'CNFOC',
                'PortName': {'Zh_tw': '平潭'},
                'PortPosition': {
                  'PositionLat': 25.5000,
                  'PositionLon': 119.8000
                }
              },
              {
                'PortID': 'TWKEL',
                'PortName': {'Zh_tw': '基隆港'},
                'PortPosition': {
                  'PositionLat': 25.1400,
                  'PositionLon': 121.7400
                }
              },
            ],
          }),
  FixtureRule(
      'ship-operator',
      RegExp(r'/v3/Ship/Operator'),
      (_) => {
            'Operators': [
              {
                'OperatorID': 'MPB45125645',
                'OperatorName': {'Zh_tw': '泰富海運股份有限公司'},
                'OperatorPhone': '(08)832-5100',
                'ReservationURL': 'https://example.com/booking',
                'OperatorURL': 'javascript:alert(1)',
              },
            ],
          }),
  FixtureRule(
      'ship-news',
      RegExp(r'/v3/Ship/News'),
      (_) => {
            'Newses': [
              {
                'NewsID': 'n-active',
                'Department': '東部航務中心',
                'Title': '淡季期間(11月至3月)，「綠島到蘭嶼」及「蘭嶼到綠島」均無固定航班航行',
                'Description': '淡季期間(11月至3月)，「綠島到蘭嶼」及「蘭嶼到綠島」均無固定航班航行',
                'NewsURL': 'https://www.motcmpb.gov.tw/Information/Detail/x',
                'StartTime': '2026-12-08T12:30:00+08:00',
                'EndTime': '2099-03-31T17:30:00+08:00',
              },
              {
                'NewsID': 'n-expired',
                'Title': '已結束的停航公告',
                'StartTime': '2020-01-01T00:00:00+08:00',
                'EndTime': '2020-01-02T00:00:00+08:00',
              },
            ],
          }),
  FixtureRule(
      'tdx-v3-default', RegExp(r'api/tdx/\w+/v3/'), (_) => <String, Object?>{}),
  FixtureRule('tdx-default', 'api/tdx/', (_) => <Object?>[]),
];
