import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('zh'),
    Locale('en')
  ];

  /// No description provided for @text_1.
  ///
  /// In zh, this message translates to:
  /// **'收藏路線'**
  String get text_1;

  /// No description provided for @text_2.
  ///
  /// In zh, this message translates to:
  /// **'收藏站牌'**
  String get text_2;

  /// No description provided for @text_3.
  ///
  /// In zh, this message translates to:
  /// **'規劃'**
  String get text_3;

  /// No description provided for @text_4.
  ///
  /// In zh, this message translates to:
  /// **'接駁車'**
  String get text_4;

  /// No description provided for @text_5.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get text_5;

  /// No description provided for @text_6.
  ///
  /// In zh, this message translates to:
  /// **'臺中市'**
  String get text_6;

  /// No description provided for @text_7.
  ///
  /// In zh, this message translates to:
  /// **'臺北市'**
  String get text_7;

  /// No description provided for @text_8.
  ///
  /// In zh, this message translates to:
  /// **'新北市'**
  String get text_8;

  /// No description provided for @text_9.
  ///
  /// In zh, this message translates to:
  /// **'桃園市'**
  String get text_9;

  /// No description provided for @text_10.
  ///
  /// In zh, this message translates to:
  /// **'臺南市'**
  String get text_10;

  /// No description provided for @text_11.
  ///
  /// In zh, this message translates to:
  /// **'高雄市'**
  String get text_11;

  /// No description provided for @text_12.
  ///
  /// In zh, this message translates to:
  /// **'基隆市'**
  String get text_12;

  /// No description provided for @text_13.
  ///
  /// In zh, this message translates to:
  /// **'新竹市'**
  String get text_13;

  /// No description provided for @text_14.
  ///
  /// In zh, this message translates to:
  /// **'公路客運'**
  String get text_14;

  /// No description provided for @text_15.
  ///
  /// In zh, this message translates to:
  /// **'路線'**
  String get text_15;

  /// No description provided for @text_16.
  ///
  /// In zh, this message translates to:
  /// **'公車資訊'**
  String get text_16;

  /// No description provided for @text_17.
  ///
  /// In zh, this message translates to:
  /// **'票價說明'**
  String get text_17;

  /// No description provided for @text_18.
  ///
  /// In zh, this message translates to:
  /// **'查看公車票價資訊'**
  String get text_18;

  /// No description provided for @text_19.
  ///
  /// In zh, this message translates to:
  /// **'通阻消息'**
  String get text_19;

  /// No description provided for @text_20.
  ///
  /// In zh, this message translates to:
  /// **'查看交通中斷資訊'**
  String get text_20;

  /// No description provided for @text_21.
  ///
  /// In zh, this message translates to:
  /// **'票價細則'**
  String get text_21;

  /// No description provided for @text_22.
  ///
  /// In zh, this message translates to:
  /// **'1. 臺中市民、市民的新住民配偶及臺中就學的外縣市學生，使用綁定市民限定乘車優惠的電子票證可享「10公里免費＋超過10公里車資上限10元」的雙十優惠。'**
  String get text_22;

  /// No description provided for @text_23.
  ///
  /// In zh, this message translates to:
  /// **'2. 非市民搭乘依里程計費，投現上車應付車資全票20元、半票11元，超過基本里程再依實際搭乘距離計算下車應付車資；另使用電子票證，刷卡上車應付車資全票僅扣15元(享有5元的優惠)、半票11元，超過基本里程再依實際搭乘距離計算下車應付車資。'**
  String get text_23;

  /// No description provided for @text_24.
  ///
  /// In zh, this message translates to:
  /// **'3. 臺中市委託發行敬老愛心卡先享有雙十乘車優惠，即搭乘距離在10公里內不會扣點，搭乘超過10公里最多扣10點。'**
  String get text_24;

  /// No description provided for @text_25.
  ///
  /// In zh, this message translates to:
  /// **'無標題'**
  String get text_25;

  /// No description provided for @text_26.
  ///
  /// In zh, this message translates to:
  /// **'無描述'**
  String get text_26;

  /// No description provided for @text_27.
  ///
  /// In zh, this message translates to:
  /// **'暫無通阻消息'**
  String get text_27;

  /// No description provided for @text_28.
  ///
  /// In zh, this message translates to:
  /// **'選擇城市'**
  String get text_28;

  /// No description provided for @text_29.
  ///
  /// In zh, this message translates to:
  /// **'站牌'**
  String get text_29;

  /// No description provided for @text_30.
  ///
  /// In zh, this message translates to:
  /// **'搜尋公車路線或站牌...'**
  String get text_30;

  /// No description provided for @text_31.
  ///
  /// In zh, this message translates to:
  /// **'快去添加一些喜歡的吧！'**
  String get text_31;

  /// No description provided for @text_32.
  ///
  /// In zh, this message translates to:
  /// **'功能開發中'**
  String get text_32;

  /// No description provided for @text_33.
  ///
  /// In zh, this message translates to:
  /// **'沒有找到結果'**
  String get text_33;

  /// No description provided for @text_34.
  ///
  /// In zh, this message translates to:
  /// **'確定取消收藏嗎'**
  String get text_34;

  /// No description provided for @text_35.
  ///
  /// In zh, this message translates to:
  /// **'確認'**
  String get text_35;

  /// No description provided for @text_36.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get text_36;

  /// No description provided for @text_37.
  ///
  /// In zh, this message translates to:
  /// **'還沒有規劃的行程'**
  String get text_37;

  /// No description provided for @text_38.
  ///
  /// In zh, this message translates to:
  /// **'點擊下方按鈕來新增你的第一個行程吧！'**
  String get text_38;

  /// No description provided for @text_39.
  ///
  /// In zh, this message translates to:
  /// **'新增行程'**
  String get text_39;

  /// No description provided for @text_40.
  ///
  /// In zh, this message translates to:
  /// **'行程選項'**
  String get text_40;

  /// No description provided for @text_41.
  ///
  /// In zh, this message translates to:
  /// **'查看行程資訊'**
  String get text_41;

  /// No description provided for @text_42.
  ///
  /// In zh, this message translates to:
  /// **'編輯行程'**
  String get text_42;

  /// No description provided for @text_43.
  ///
  /// In zh, this message translates to:
  /// **'移除行程'**
  String get text_43;

  /// No description provided for @text_44.
  ///
  /// In zh, this message translates to:
  /// **'關閉'**
  String get text_44;

  /// No description provided for @text_45.
  ///
  /// In zh, this message translates to:
  /// **'行程錯誤！'**
  String get text_45;

  /// No description provided for @text_46.
  ///
  /// In zh, this message translates to:
  /// **'行程刪除成功！'**
  String get text_46;

  /// No description provided for @text_47.
  ///
  /// In zh, this message translates to:
  /// **'行程刪除失败。'**
  String get text_47;

  /// No description provided for @text_48.
  ///
  /// In zh, this message translates to:
  /// **'路線資訊'**
  String get text_48;

  /// No description provided for @text_49.
  ///
  /// In zh, this message translates to:
  /// **'路線起點'**
  String get text_49;

  /// No description provided for @text_50.
  ///
  /// In zh, this message translates to:
  /// **'路線終點'**
  String get text_50;

  /// No description provided for @text_51.
  ///
  /// In zh, this message translates to:
  /// **'用戶上車站'**
  String get text_51;

  /// No description provided for @text_52.
  ///
  /// In zh, this message translates to:
  /// **'用戶下車站'**
  String get text_52;

  /// No description provided for @text_53.
  ///
  /// In zh, this message translates to:
  /// **'未知路線'**
  String get text_53;

  /// No description provided for @text_54.
  ///
  /// In zh, this message translates to:
  /// **'城市'**
  String get text_54;

  /// No description provided for @text_55.
  ///
  /// In zh, this message translates to:
  /// **'起點'**
  String get text_55;

  /// No description provided for @text_56.
  ///
  /// In zh, this message translates to:
  /// **'未設定'**
  String get text_56;

  /// No description provided for @text_57.
  ///
  /// In zh, this message translates to:
  /// **'終點'**
  String get text_57;

  /// No description provided for @text_58.
  ///
  /// In zh, this message translates to:
  /// **'市區公車服務'**
  String get text_58;

  /// No description provided for @text_59.
  ///
  /// In zh, this message translates to:
  /// **'輸入座位號'**
  String get text_59;

  /// No description provided for @text_60.
  ///
  /// In zh, this message translates to:
  /// **'請輸入座位號'**
  String get text_60;

  /// No description provided for @text_61.
  ///
  /// In zh, this message translates to:
  /// **'更新失敗。'**
  String get text_61;

  /// No description provided for @text_62.
  ///
  /// In zh, this message translates to:
  /// **'更新成功！'**
  String get text_62;

  /// No description provided for @text_63.
  ///
  /// In zh, this message translates to:
  /// **'出發站'**
  String get text_63;

  /// No description provided for @text_64.
  ///
  /// In zh, this message translates to:
  /// **'抵達站'**
  String get text_64;

  /// No description provided for @text_65.
  ///
  /// In zh, this message translates to:
  /// **'區間車'**
  String get text_65;

  /// No description provided for @text_66.
  ///
  /// In zh, this message translates to:
  /// **'區間快'**
  String get text_66;

  /// No description provided for @text_67.
  ///
  /// In zh, this message translates to:
  /// **'出發'**
  String get text_67;

  /// No description provided for @text_68.
  ///
  /// In zh, this message translates to:
  /// **'抵達'**
  String get text_68;

  /// No description provided for @text_69.
  ///
  /// In zh, this message translates to:
  /// **'填寫座位'**
  String get text_69;

  /// No description provided for @text_70.
  ///
  /// In zh, this message translates to:
  /// **'上班通勤'**
  String get text_70;

  /// No description provided for @text_71.
  ///
  /// In zh, this message translates to:
  /// **'旅行'**
  String get text_71;

  /// No description provided for @text_72.
  ///
  /// In zh, this message translates to:
  /// **'繁體中文'**
  String get text_72;

  /// No description provided for @text_73.
  ///
  /// In zh, this message translates to:
  /// **'宜蘭'**
  String get text_73;

  /// No description provided for @text_74.
  ///
  /// In zh, this message translates to:
  /// **'宜蘭縣'**
  String get text_74;

  /// No description provided for @text_75.
  ///
  /// In zh, this message translates to:
  /// **'花蓮'**
  String get text_75;

  /// No description provided for @text_76.
  ///
  /// In zh, this message translates to:
  /// **'花蓮縣'**
  String get text_76;

  /// No description provided for @text_77.
  ///
  /// In zh, this message translates to:
  /// **'台東'**
  String get text_77;

  /// No description provided for @text_78.
  ///
  /// In zh, this message translates to:
  /// **'臺東縣'**
  String get text_78;

  /// No description provided for @text_79.
  ///
  /// In zh, this message translates to:
  /// **'澎湖'**
  String get text_79;

  /// No description provided for @text_80.
  ///
  /// In zh, this message translates to:
  /// **'澎湖縣'**
  String get text_80;

  /// No description provided for @text_81.
  ///
  /// In zh, this message translates to:
  /// **'金門'**
  String get text_81;

  /// No description provided for @text_82.
  ///
  /// In zh, this message translates to:
  /// **'金門縣'**
  String get text_82;

  /// No description provided for @text_83.
  ///
  /// In zh, this message translates to:
  /// **'連江'**
  String get text_83;

  /// No description provided for @text_84.
  ///
  /// In zh, this message translates to:
  /// **'連江縣'**
  String get text_84;

  /// No description provided for @text_85.
  ///
  /// In zh, this message translates to:
  /// **'台北'**
  String get text_85;

  /// No description provided for @text_86.
  ///
  /// In zh, this message translates to:
  /// **'新北'**
  String get text_86;

  /// No description provided for @text_87.
  ///
  /// In zh, this message translates to:
  /// **'桃園'**
  String get text_87;

  /// No description provided for @text_88.
  ///
  /// In zh, this message translates to:
  /// **'台中'**
  String get text_88;

  /// No description provided for @text_89.
  ///
  /// In zh, this message translates to:
  /// **'台南'**
  String get text_89;

  /// No description provided for @text_90.
  ///
  /// In zh, this message translates to:
  /// **'高雄'**
  String get text_90;

  /// No description provided for @text_91.
  ///
  /// In zh, this message translates to:
  /// **'基隆'**
  String get text_91;

  /// No description provided for @text_92.
  ///
  /// In zh, this message translates to:
  /// **'新竹縣'**
  String get text_92;

  /// No description provided for @text_93.
  ///
  /// In zh, this message translates to:
  /// **'苗栗'**
  String get text_93;

  /// No description provided for @text_94.
  ///
  /// In zh, this message translates to:
  /// **'苗栗縣'**
  String get text_94;

  /// No description provided for @text_95.
  ///
  /// In zh, this message translates to:
  /// **'彰化'**
  String get text_95;

  /// No description provided for @text_96.
  ///
  /// In zh, this message translates to:
  /// **'彰化縣'**
  String get text_96;

  /// No description provided for @text_97.
  ///
  /// In zh, this message translates to:
  /// **'南投'**
  String get text_97;

  /// No description provided for @text_98.
  ///
  /// In zh, this message translates to:
  /// **'南投縣'**
  String get text_98;

  /// No description provided for @text_99.
  ///
  /// In zh, this message translates to:
  /// **'雲林'**
  String get text_99;

  /// No description provided for @text_100.
  ///
  /// In zh, this message translates to:
  /// **'雲林縣'**
  String get text_100;

  /// No description provided for @text_101.
  ///
  /// In zh, this message translates to:
  /// **'嘉義縣'**
  String get text_101;

  /// No description provided for @text_102.
  ///
  /// In zh, this message translates to:
  /// **'嘉義市'**
  String get text_102;

  /// No description provided for @text_103.
  ///
  /// In zh, this message translates to:
  /// **'屏東'**
  String get text_103;

  /// No description provided for @text_104.
  ///
  /// In zh, this message translates to:
  /// **'屏東縣'**
  String get text_104;

  /// No description provided for @text_105.
  ///
  /// In zh, this message translates to:
  /// **'連接失敗'**
  String get text_105;

  /// No description provided for @text_106.
  ///
  /// In zh, this message translates to:
  /// **'查詢失敗，請稍後再試'**
  String get text_106;

  /// No description provided for @text_107.
  ///
  /// In zh, this message translates to:
  /// **'獲取公車資料失敗，請稍後再試'**
  String get text_107;

  /// No description provided for @text_108.
  ///
  /// In zh, this message translates to:
  /// **'獲取公車路線資料失敗，請稍後再試'**
  String get text_108;

  /// No description provided for @text_109.
  ///
  /// In zh, this message translates to:
  /// **'沒有符合的行車方向'**
  String get text_109;

  /// No description provided for @text_110.
  ///
  /// In zh, this message translates to:
  /// **'多個方向符合路線'**
  String get text_110;

  /// No description provided for @text_111.
  ///
  /// In zh, this message translates to:
  /// **'晴'**
  String get text_111;

  /// No description provided for @text_112.
  ///
  /// In zh, this message translates to:
  /// **'雨'**
  String get text_112;

  /// No description provided for @text_113.
  ///
  /// In zh, this message translates to:
  /// **'雲'**
  String get text_113;

  /// No description provided for @text_114.
  ///
  /// In zh, this message translates to:
  /// **'臺北捷運'**
  String get text_114;

  /// No description provided for @text_115.
  ///
  /// In zh, this message translates to:
  /// **'桃園捷運'**
  String get text_115;

  /// No description provided for @text_116.
  ///
  /// In zh, this message translates to:
  /// **'臺中捷運'**
  String get text_116;

  /// No description provided for @text_117.
  ///
  /// In zh, this message translates to:
  /// **'新北捷運'**
  String get text_117;

  /// No description provided for @text_118.
  ///
  /// In zh, this message translates to:
  /// **'項目'**
  String get text_118;

  /// No description provided for @text_119.
  ///
  /// In zh, this message translates to:
  /// **'已存在於列表中，不會重複添加。'**
  String get text_119;

  /// No description provided for @text_120.
  ///
  /// In zh, this message translates to:
  /// **'儲存項目時發生錯誤'**
  String get text_120;

  /// No description provided for @text_121.
  ///
  /// In zh, this message translates to:
  /// **'載入項目時發生錯誤'**
  String get text_121;

  /// No description provided for @text_122.
  ///
  /// In zh, this message translates to:
  /// **'移除項目時發生錯誤'**
  String get text_122;

  /// No description provided for @text_123.
  ///
  /// In zh, this message translates to:
  /// **'時間在前後 30 分鐘內，載入即時列車資訊'**
  String get text_123;

  /// No description provided for @text_124.
  ///
  /// In zh, this message translates to:
  /// **'時間超出範圍，僅載入時刻表'**
  String get text_124;

  /// No description provided for @text_125.
  ///
  /// In zh, this message translates to:
  /// **'使用快取資料'**
  String get text_125;

  /// No description provided for @text_126.
  ///
  /// In zh, this message translates to:
  /// **'發生錯誤'**
  String get text_126;

  /// No description provided for @text_127.
  ///
  /// In zh, this message translates to:
  /// **'前景訊息處理已啟動'**
  String get text_127;

  /// No description provided for @text_128.
  ///
  /// In zh, this message translates to:
  /// **'無内容'**
  String get text_128;

  /// No description provided for @text_129.
  ///
  /// In zh, this message translates to:
  /// **'無法取得目前位置'**
  String get text_129;

  /// No description provided for @text_130.
  ///
  /// In zh, this message translates to:
  /// **'請選擇站點'**
  String get text_130;

  /// No description provided for @text_131.
  ///
  /// In zh, this message translates to:
  /// **'資料載入失敗'**
  String get text_131;

  /// No description provided for @text_132.
  ///
  /// In zh, this message translates to:
  /// **'暫無可用資料'**
  String get text_132;

  /// No description provided for @text_133.
  ///
  /// In zh, this message translates to:
  /// **'載入中...'**
  String get text_133;

  /// No description provided for @text_134.
  ///
  /// In zh, this message translates to:
  /// **'可租借'**
  String get text_134;

  /// No description provided for @text_135.
  ///
  /// In zh, this message translates to:
  /// **'可歸還'**
  String get text_135;

  /// No description provided for @text_136.
  ///
  /// In zh, this message translates to:
  /// **'車輛類型'**
  String get text_136;

  /// No description provided for @text_137.
  ///
  /// In zh, this message translates to:
  /// **'普通車'**
  String get text_137;

  /// No description provided for @text_138.
  ///
  /// In zh, this message translates to:
  /// **'電輔車'**
  String get text_138;

  /// No description provided for @text_139.
  ///
  /// In zh, this message translates to:
  /// **'搜尋站點名稱或地址'**
  String get text_139;

  /// No description provided for @text_140.
  ///
  /// In zh, this message translates to:
  /// **'可借'**
  String get text_140;

  /// No description provided for @text_141.
  ///
  /// In zh, this message translates to:
  /// **'加載站點失敗'**
  String get text_141;

  /// No description provided for @text_142.
  ///
  /// In zh, this message translates to:
  /// **'最近搜尋'**
  String get text_142;

  /// No description provided for @text_143.
  ///
  /// In zh, this message translates to:
  /// **'搜尋站點...'**
  String get text_143;

  /// No description provided for @text_144.
  ///
  /// In zh, this message translates to:
  /// **'高鐵查詢系統'**
  String get text_144;

  /// No description provided for @text_145.
  ///
  /// In zh, this message translates to:
  /// **'按車次查詢'**
  String get text_145;

  /// No description provided for @text_146.
  ///
  /// In zh, this message translates to:
  /// **'按出發地和目的地查詢'**
  String get text_146;

  /// No description provided for @text_147.
  ///
  /// In zh, this message translates to:
  /// **'按車站查詢'**
  String get text_147;

  /// No description provided for @text_148.
  ///
  /// In zh, this message translates to:
  /// **'高鐵車次查詢'**
  String get text_148;

  /// No description provided for @text_149.
  ///
  /// In zh, this message translates to:
  /// **'輸入高鐵車次號碼查詢時刻表'**
  String get text_149;

  /// No description provided for @text_150.
  ///
  /// In zh, this message translates to:
  /// **'輸入高鐵車次，例如：1110'**
  String get text_150;

  /// No description provided for @text_151.
  ///
  /// In zh, this message translates to:
  /// **'查無此車次'**
  String get text_151;

  /// No description provided for @text_152.
  ///
  /// In zh, this message translates to:
  /// **'查詢失敗'**
  String get text_152;

  /// No description provided for @text_153.
  ///
  /// In zh, this message translates to:
  /// **'立即查詢'**
  String get text_153;

  /// No description provided for @text_154.
  ///
  /// In zh, this message translates to:
  /// **'查詢提示'**
  String get text_154;

  /// No description provided for @text_155.
  ///
  /// In zh, this message translates to:
  /// **'請輸入完整的4碼高鐵車次號碼'**
  String get text_155;

  /// No description provided for @text_156.
  ///
  /// In zh, this message translates to:
  /// **'常見車次'**
  String get text_156;

  /// No description provided for @text_157.
  ///
  /// In zh, this message translates to:
  /// **'出發地和目的地不能相同'**
  String get text_157;

  /// No description provided for @text_158.
  ///
  /// In zh, this message translates to:
  /// **'高鐵站站查詢'**
  String get text_158;

  /// No description provided for @text_159.
  ///
  /// In zh, this message translates to:
  /// **'選擇出發站、到達站與出發時間'**
  String get text_159;

  /// No description provided for @text_160.
  ///
  /// In zh, this message translates to:
  /// **'未知車站'**
  String get text_160;

  /// No description provided for @text_161.
  ///
  /// In zh, this message translates to:
  /// **'請選擇出發站'**
  String get text_161;

  /// No description provided for @text_162.
  ///
  /// In zh, this message translates to:
  /// **'到達站'**
  String get text_162;

  /// No description provided for @text_163.
  ///
  /// In zh, this message translates to:
  /// **'請選擇到達站'**
  String get text_163;

  /// No description provided for @text_164.
  ///
  /// In zh, this message translates to:
  /// **'出發時間'**
  String get text_164;

  /// No description provided for @text_165.
  ///
  /// In zh, this message translates to:
  /// **'現在時間'**
  String get text_165;

  /// No description provided for @text_166.
  ///
  /// In zh, this message translates to:
  /// **'查詢班次'**
  String get text_166;

  /// No description provided for @text_167.
  ///
  /// In zh, this message translates to:
  /// **'高鐵可查詢未來90天內的班次'**
  String get text_167;

  /// No description provided for @text_168.
  ///
  /// In zh, this message translates to:
  /// **'熱門路線'**
  String get text_168;

  /// No description provided for @text_169.
  ///
  /// In zh, this message translates to:
  /// **'台北→左營'**
  String get text_169;

  /// No description provided for @text_170.
  ///
  /// In zh, this message translates to:
  /// **'台北→台中'**
  String get text_170;

  /// No description provided for @text_171.
  ///
  /// In zh, this message translates to:
  /// **'台中→左營'**
  String get text_171;

  /// No description provided for @text_172.
  ///
  /// In zh, this message translates to:
  /// **'左營→台北'**
  String get text_172;

  /// No description provided for @text_173.
  ///
  /// In zh, this message translates to:
  /// **'台中→台北'**
  String get text_173;

  /// No description provided for @text_174.
  ///
  /// In zh, this message translates to:
  /// **'台北市'**
  String get text_174;

  /// No description provided for @text_175.
  ///
  /// In zh, this message translates to:
  /// **'台北車站'**
  String get text_175;

  /// No description provided for @text_176.
  ///
  /// In zh, this message translates to:
  /// **'大安站'**
  String get text_176;

  /// No description provided for @text_177.
  ///
  /// In zh, this message translates to:
  /// **'松山站'**
  String get text_177;

  /// No description provided for @text_178.
  ///
  /// In zh, this message translates to:
  /// **'板橋車站'**
  String get text_178;

  /// No description provided for @text_179.
  ///
  /// In zh, this message translates to:
  /// **'新店站'**
  String get text_179;

  /// No description provided for @text_180.
  ///
  /// In zh, this message translates to:
  /// **'淡水站'**
  String get text_180;

  /// No description provided for @text_181.
  ///
  /// In zh, this message translates to:
  /// **'桃園車站'**
  String get text_181;

  /// No description provided for @text_182.
  ///
  /// In zh, this message translates to:
  /// **'中壢站'**
  String get text_182;

  /// No description provided for @text_183.
  ///
  /// In zh, this message translates to:
  /// **'機場站'**
  String get text_183;

  /// No description provided for @text_184.
  ///
  /// In zh, this message translates to:
  /// **'台中市'**
  String get text_184;

  /// No description provided for @text_185.
  ///
  /// In zh, this message translates to:
  /// **'台中車站'**
  String get text_185;

  /// No description provided for @text_186.
  ///
  /// In zh, this message translates to:
  /// **'豐原站'**
  String get text_186;

  /// No description provided for @text_187.
  ///
  /// In zh, this message translates to:
  /// **'后里站'**
  String get text_187;

  /// No description provided for @text_188.
  ///
  /// In zh, this message translates to:
  /// **'台南市'**
  String get text_188;

  /// No description provided for @text_189.
  ///
  /// In zh, this message translates to:
  /// **'台南車站'**
  String get text_189;

  /// No description provided for @text_190.
  ///
  /// In zh, this message translates to:
  /// **'新營站'**
  String get text_190;

  /// No description provided for @text_191.
  ///
  /// In zh, this message translates to:
  /// **'善化站'**
  String get text_191;

  /// No description provided for @text_192.
  ///
  /// In zh, this message translates to:
  /// **'高雄車站'**
  String get text_192;

  /// No description provided for @text_193.
  ///
  /// In zh, this message translates to:
  /// **'左營站'**
  String get text_193;

  /// No description provided for @text_194.
  ///
  /// In zh, this message translates to:
  /// **'楠梓站'**
  String get text_194;

  /// No description provided for @text_195.
  ///
  /// In zh, this message translates to:
  /// **'無法打開連結'**
  String get text_195;

  /// No description provided for @text_196.
  ///
  /// In zh, this message translates to:
  /// **'開啟連結失敗'**
  String get text_196;

  /// No description provided for @text_197.
  ///
  /// In zh, this message translates to:
  /// **'高鐵車站查詢'**
  String get text_197;

  /// No description provided for @text_198.
  ///
  /// In zh, this message translates to:
  /// **'選擇高鐵車站查詢相關資訊'**
  String get text_198;

  /// No description provided for @text_199.
  ///
  /// In zh, this message translates to:
  /// **'高鐵車站'**
  String get text_199;

  /// No description provided for @text_200.
  ///
  /// In zh, this message translates to:
  /// **'請選擇車站'**
  String get text_200;

  /// No description provided for @text_201.
  ///
  /// In zh, this message translates to:
  /// **'查詢車站'**
  String get text_201;

  /// No description provided for @text_202.
  ///
  /// In zh, this message translates to:
  /// **'選擇車站後可查詢該站的詳細資訊'**
  String get text_202;

  /// No description provided for @text_203.
  ///
  /// In zh, this message translates to:
  /// **'熱門車站'**
  String get text_203;

  /// No description provided for @text_204.
  ///
  /// In zh, this message translates to:
  /// **'查詢高鐵班次中...'**
  String get text_204;

  /// No description provided for @text_205.
  ///
  /// In zh, this message translates to:
  /// **'載入失敗'**
  String get text_205;

  /// No description provided for @text_206.
  ///
  /// In zh, this message translates to:
  /// **'請檢查網路連線後重試'**
  String get text_206;

  /// No description provided for @text_207.
  ///
  /// In zh, this message translates to:
  /// **'無符合條件的列車'**
  String get text_207;

  /// No description provided for @text_208.
  ///
  /// In zh, this message translates to:
  /// **'請調整查詢條件後重新搜尋'**
  String get text_208;

  /// No description provided for @text_209.
  ///
  /// In zh, this message translates to:
  /// **'標準車廂'**
  String get text_209;

  /// No description provided for @text_210.
  ///
  /// In zh, this message translates to:
  /// **'標準'**
  String get text_210;

  /// No description provided for @text_211.
  ///
  /// In zh, this message translates to:
  /// **'商務'**
  String get text_211;

  /// No description provided for @text_212.
  ///
  /// In zh, this message translates to:
  /// **'獲取座位狀態失敗'**
  String get text_212;

  /// No description provided for @text_213.
  ///
  /// In zh, this message translates to:
  /// **'標準座艙'**
  String get text_213;

  /// No description provided for @text_214.
  ///
  /// In zh, this message translates to:
  /// **'有座'**
  String get text_214;

  /// No description provided for @text_215.
  ///
  /// In zh, this message translates to:
  /// **'無座'**
  String get text_215;

  /// No description provided for @text_216.
  ///
  /// In zh, this message translates to:
  /// **'商務座艙'**
  String get text_216;

  /// No description provided for @text_217.
  ///
  /// In zh, this message translates to:
  /// **'獲取運輸資訊失敗'**
  String get text_217;

  /// No description provided for @text_218.
  ///
  /// In zh, this message translates to:
  /// **'台灣好行資訊'**
  String get text_218;

  /// No description provided for @text_219.
  ///
  /// In zh, this message translates to:
  /// **'應用程式啟動'**
  String get text_219;

  /// No description provided for @text_220.
  ///
  /// In zh, this message translates to:
  /// **'台灣通'**
  String get text_220;

  /// No description provided for @text_221.
  ///
  /// In zh, this message translates to:
  /// **'選擇地區'**
  String get text_221;

  /// No description provided for @text_222.
  ///
  /// In zh, this message translates to:
  /// **'首頁'**
  String get text_222;

  /// No description provided for @text_223.
  ///
  /// In zh, this message translates to:
  /// **'行程'**
  String get text_223;

  /// No description provided for @text_224.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get text_224;

  /// No description provided for @text_225.
  ///
  /// In zh, this message translates to:
  /// **'臺中市測試'**
  String get text_225;

  /// No description provided for @text_226.
  ///
  /// In zh, this message translates to:
  /// **'車站'**
  String get text_226;

  /// No description provided for @text_227.
  ///
  /// In zh, this message translates to:
  /// **'路線圖'**
  String get text_227;

  /// No description provided for @text_228.
  ///
  /// In zh, this message translates to:
  /// **'捷運資訊'**
  String get text_228;

  /// No description provided for @text_229.
  ///
  /// In zh, this message translates to:
  /// **'選擇縣市'**
  String get text_229;

  /// No description provided for @text_230.
  ///
  /// In zh, this message translates to:
  /// **'查看捷運路線與資訊'**
  String get text_230;

  /// No description provided for @text_231.
  ///
  /// In zh, this message translates to:
  /// **'車票資訊'**
  String get text_231;

  /// No description provided for @text_232.
  ///
  /// In zh, this message translates to:
  /// **'票價與購票說明'**
  String get text_232;

  /// No description provided for @text_233.
  ///
  /// In zh, this message translates to:
  /// **'發車班距'**
  String get text_233;

  /// No description provided for @text_234.
  ///
  /// In zh, this message translates to:
  /// **'查看列車發車班距頻率'**
  String get text_234;

  /// No description provided for @text_235.
  ///
  /// In zh, this message translates to:
  /// **'發車時刻表'**
  String get text_235;

  /// No description provided for @text_236.
  ///
  /// In zh, this message translates to:
  /// **'查看列車發車時間'**
  String get text_236;

  /// No description provided for @text_237.
  ///
  /// In zh, this message translates to:
  /// **'導航到捷運資訊'**
  String get text_237;

  /// No description provided for @text_238.
  ///
  /// In zh, this message translates to:
  /// **'導航到車票資訊'**
  String get text_238;

  /// No description provided for @text_239.
  ///
  /// In zh, this message translates to:
  /// **'導航到發車時刻表'**
  String get text_239;

  /// No description provided for @text_240.
  ///
  /// In zh, this message translates to:
  /// **'導航到使用說明'**
  String get text_240;

  /// No description provided for @text_241.
  ///
  /// In zh, this message translates to:
  /// **'車站資訊'**
  String get text_241;

  /// No description provided for @text_242.
  ///
  /// In zh, this message translates to:
  /// **'轉乘資訊'**
  String get text_242;

  /// No description provided for @text_243.
  ///
  /// In zh, this message translates to:
  /// **'未知的城市'**
  String get text_243;

  /// No description provided for @text_244.
  ///
  /// In zh, this message translates to:
  /// **'這裡顯示車站的轉乘資訊，包括可以轉乘的其他交通工具或路線。'**
  String get text_244;

  /// No description provided for @text_245.
  ///
  /// In zh, this message translates to:
  /// **'載入車站資訊中...'**
  String get text_245;

  /// No description provided for @text_246.
  ///
  /// In zh, this message translates to:
  /// **'無法載入車站資訊'**
  String get text_246;

  /// No description provided for @text_247.
  ///
  /// In zh, this message translates to:
  /// **'車站出口資訊'**
  String get text_247;

  /// No description provided for @text_248.
  ///
  /// In zh, this message translates to:
  /// **'車站設施'**
  String get text_248;

  /// No description provided for @text_249.
  ///
  /// In zh, this message translates to:
  /// **'未找到車站資訊'**
  String get text_249;

  /// No description provided for @text_250.
  ///
  /// In zh, this message translates to:
  /// **'車站地圖'**
  String get text_250;

  /// No description provided for @text_251.
  ///
  /// In zh, this message translates to:
  /// **'圖片預覽'**
  String get text_251;

  /// No description provided for @text_252.
  ///
  /// In zh, this message translates to:
  /// **'無法載入圖片'**
  String get text_252;

  /// No description provided for @text_253.
  ///
  /// In zh, this message translates to:
  /// **'未命名地圖'**
  String get text_253;

  /// No description provided for @text_254.
  ///
  /// In zh, this message translates to:
  /// **'樓梯'**
  String get text_254;

  /// No description provided for @text_255.
  ///
  /// In zh, this message translates to:
  /// **'電梯'**
  String get text_255;

  /// No description provided for @text_256.
  ///
  /// In zh, this message translates to:
  /// **'手扶梯'**
  String get text_256;

  /// No description provided for @text_257.
  ///
  /// In zh, this message translates to:
  /// **'北屯總站'**
  String get text_257;

  /// No description provided for @text_258.
  ///
  /// In zh, this message translates to:
  /// **'舊社'**
  String get text_258;

  /// No description provided for @text_259.
  ///
  /// In zh, this message translates to:
  /// **'松竹'**
  String get text_259;

  /// No description provided for @text_260.
  ///
  /// In zh, this message translates to:
  /// **'四維國小'**
  String get text_260;

  /// No description provided for @text_261.
  ///
  /// In zh, this message translates to:
  /// **'文心崇德'**
  String get text_261;

  /// No description provided for @text_262.
  ///
  /// In zh, this message translates to:
  /// **'文心中清'**
  String get text_262;

  /// No description provided for @text_263.
  ///
  /// In zh, this message translates to:
  /// **'文華高中'**
  String get text_263;

  /// No description provided for @text_264.
  ///
  /// In zh, this message translates to:
  /// **'文心櫻花'**
  String get text_264;

  /// No description provided for @text_265.
  ///
  /// In zh, this message translates to:
  /// **'市政府'**
  String get text_265;

  /// No description provided for @text_266.
  ///
  /// In zh, this message translates to:
  /// **'水安宮'**
  String get text_266;

  /// No description provided for @text_267.
  ///
  /// In zh, this message translates to:
  /// **'文心森林公園'**
  String get text_267;

  /// No description provided for @text_268.
  ///
  /// In zh, this message translates to:
  /// **'南屯'**
  String get text_268;

  /// No description provided for @text_269.
  ///
  /// In zh, this message translates to:
  /// **'豐樂公園'**
  String get text_269;

  /// No description provided for @text_270.
  ///
  /// In zh, this message translates to:
  /// **'大慶'**
  String get text_270;

  /// No description provided for @text_271.
  ///
  /// In zh, this message translates to:
  /// **'九張犁'**
  String get text_271;

  /// No description provided for @text_272.
  ///
  /// In zh, this message translates to:
  /// **'九德'**
  String get text_272;

  /// No description provided for @text_273.
  ///
  /// In zh, this message translates to:
  /// **'烏日'**
  String get text_273;

  /// No description provided for @text_274.
  ///
  /// In zh, this message translates to:
  /// **'高鐵臺中站'**
  String get text_274;

  /// No description provided for @text_275.
  ///
  /// In zh, this message translates to:
  /// **'淡水'**
  String get text_275;

  /// No description provided for @text_276.
  ///
  /// In zh, this message translates to:
  /// **'北投'**
  String get text_276;

  /// No description provided for @text_277.
  ///
  /// In zh, this message translates to:
  /// **'劍潭'**
  String get text_277;

  /// No description provided for @text_278.
  ///
  /// In zh, this message translates to:
  /// **'大安'**
  String get text_278;

  /// No description provided for @text_279.
  ///
  /// In zh, this message translates to:
  /// **'象山'**
  String get text_279;

  /// No description provided for @text_280.
  ///
  /// In zh, this message translates to:
  /// **'松山'**
  String get text_280;

  /// No description provided for @text_281.
  ///
  /// In zh, this message translates to:
  /// **'南京復興'**
  String get text_281;

  /// No description provided for @text_282.
  ///
  /// In zh, this message translates to:
  /// **'古亭'**
  String get text_282;

  /// No description provided for @text_283.
  ///
  /// In zh, this message translates to:
  /// **'公館'**
  String get text_283;

  /// No description provided for @text_284.
  ///
  /// In zh, this message translates to:
  /// **'新店'**
  String get text_284;

  /// No description provided for @text_285.
  ///
  /// In zh, this message translates to:
  /// **'南港展覽館'**
  String get text_285;

  /// No description provided for @text_286.
  ///
  /// In zh, this message translates to:
  /// **'龍山寺'**
  String get text_286;

  /// No description provided for @text_287.
  ///
  /// In zh, this message translates to:
  /// **'板橋'**
  String get text_287;

  /// No description provided for @text_288.
  ///
  /// In zh, this message translates to:
  /// **'紅線'**
  String get text_288;

  /// No description provided for @text_289.
  ///
  /// In zh, this message translates to:
  /// **'綠線'**
  String get text_289;

  /// No description provided for @text_290.
  ///
  /// In zh, this message translates to:
  /// **'其他路線'**
  String get text_290;

  /// No description provided for @text_291.
  ///
  /// In zh, this message translates to:
  /// **'可能匹配'**
  String get text_291;

  /// No description provided for @text_292.
  ///
  /// In zh, this message translates to:
  /// **'\\n初始化距離:'**
  String get text_292;

  /// No description provided for @text_293.
  ///
  /// In zh, this message translates to:
  /// **'⚠️ 找不到更多可到達的節點，停止計算'**
  String get text_293;

  /// No description provided for @text_294.
  ///
  /// In zh, this message translates to:
  /// **'起始站自己: 1 個'**
  String get text_294;

  /// No description provided for @text_295.
  ///
  /// In zh, this message translates to:
  /// **'\\n前10個車站結果:'**
  String get text_295;

  /// No description provided for @text_296.
  ///
  /// In zh, this message translates to:
  /// **'無法到達'**
  String get text_296;

  /// No description provided for @text_297.
  ///
  /// In zh, this message translates to:
  /// **'發車時刻 / 班距'**
  String get text_297;

  /// No description provided for @text_298.
  ///
  /// In zh, this message translates to:
  /// **'載入時刻表中...'**
  String get text_298;

  /// No description provided for @text_299.
  ///
  /// In zh, this message translates to:
  /// **'請稍後再試'**
  String get text_299;

  /// No description provided for @text_300.
  ///
  /// In zh, this message translates to:
  /// **'暫無時刻表資料'**
  String get text_300;

  /// No description provided for @text_301.
  ///
  /// In zh, this message translates to:
  /// **'該城市目前沒有可用的時刻表'**
  String get text_301;

  /// No description provided for @text_302.
  ///
  /// In zh, this message translates to:
  /// **'營運中'**
  String get text_302;

  /// No description provided for @text_303.
  ///
  /// In zh, this message translates to:
  /// **'未營運'**
  String get text_303;

  /// No description provided for @text_304.
  ///
  /// In zh, this message translates to:
  /// **'營運時間'**
  String get text_304;

  /// No description provided for @text_305.
  ///
  /// In zh, this message translates to:
  /// **'班距時段'**
  String get text_305;

  /// No description provided for @text_306.
  ///
  /// In zh, this message translates to:
  /// **'一'**
  String get text_306;

  /// No description provided for @text_307.
  ///
  /// In zh, this message translates to:
  /// **'二'**
  String get text_307;

  /// No description provided for @text_308.
  ///
  /// In zh, this message translates to:
  /// **'三'**
  String get text_308;

  /// No description provided for @text_309.
  ///
  /// In zh, this message translates to:
  /// **'四'**
  String get text_309;

  /// No description provided for @text_310.
  ///
  /// In zh, this message translates to:
  /// **'五'**
  String get text_310;

  /// No description provided for @text_311.
  ///
  /// In zh, this message translates to:
  /// **'六'**
  String get text_311;

  /// No description provided for @text_312.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get text_312;

  /// No description provided for @text_313.
  ///
  /// In zh, this message translates to:
  /// **'尖峰'**
  String get text_313;

  /// No description provided for @text_314.
  ///
  /// In zh, this message translates to:
  /// **'離峰'**
  String get text_314;

  /// No description provided for @text_315.
  ///
  /// In zh, this message translates to:
  /// **'現在'**
  String get text_315;

  /// No description provided for @text_316.
  ///
  /// In zh, this message translates to:
  /// **'即將到站'**
  String get text_316;

  /// No description provided for @text_317.
  ///
  /// In zh, this message translates to:
  /// **'班次結束'**
  String get text_317;

  /// No description provided for @text_318.
  ///
  /// In zh, this message translates to:
  /// **'選擇排序方式'**
  String get text_318;

  /// No description provided for @text_319.
  ///
  /// In zh, this message translates to:
  /// **'時間 早→晚'**
  String get text_319;

  /// No description provided for @text_320.
  ///
  /// In zh, this message translates to:
  /// **'時間 晚→早'**
  String get text_320;

  /// No description provided for @text_321.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get text_321;

  /// No description provided for @text_322.
  ///
  /// In zh, this message translates to:
  /// **'未知站名'**
  String get text_322;

  /// No description provided for @text_323.
  ///
  /// In zh, this message translates to:
  /// **'未知方向'**
  String get text_323;

  /// No description provided for @text_324.
  ///
  /// In zh, this message translates to:
  /// **'批次查詢失敗: \$e, 啟動併發降級查詢'**
  String get text_324;

  /// No description provided for @text_325.
  ///
  /// In zh, this message translates to:
  /// **'未知出發站'**
  String get text_325;

  /// No description provided for @text_326.
  ///
  /// In zh, this message translates to:
  /// **'未知目的站'**
  String get text_326;

  /// No description provided for @text_327.
  ///
  /// In zh, this message translates to:
  /// **'處理資料失敗'**
  String get text_327;

  /// No description provided for @text_328.
  ///
  /// In zh, this message translates to:
  /// **'測試資料庫查詢...'**
  String get text_328;

  /// No description provided for @text_329.
  ///
  /// In zh, this message translates to:
  /// **'第一筆結果:'**
  String get text_329;

  /// No description provided for @text_330.
  ///
  /// In zh, this message translates to:
  /// **'測試失敗'**
  String get text_330;

  /// No description provided for @text_331.
  ///
  /// In zh, this message translates to:
  /// **'X 分鐘'**
  String get text_331;

  /// No description provided for @text_332.
  ///
  /// In zh, this message translates to:
  /// **'分鐘'**
  String get text_332;

  /// No description provided for @text_333.
  ///
  /// In zh, this message translates to:
  /// **'站牌資訊'**
  String get text_333;

  /// No description provided for @text_334.
  ///
  /// In zh, this message translates to:
  /// **'加入收藏'**
  String get text_334;

  /// No description provided for @text_335.
  ///
  /// In zh, this message translates to:
  /// **'排序方式'**
  String get text_335;

  /// No description provided for @text_336.
  ///
  /// In zh, this message translates to:
  /// **'儲存項目時發生錯誤'**
  String get text_336;

  /// No description provided for @text_337.
  ///
  /// In zh, this message translates to:
  /// **'載入路線形狀失敗'**
  String get text_337;

  /// No description provided for @text_338.
  ///
  /// In zh, this message translates to:
  /// **'載入路線失敗'**
  String get text_338;

  /// No description provided for @text_339.
  ///
  /// In zh, this message translates to:
  /// **'無資料'**
  String get text_339;

  /// No description provided for @text_340.
  ///
  /// In zh, this message translates to:
  /// **'已過站'**
  String get text_340;

  /// No description provided for @text_341.
  ///
  /// In zh, this message translates to:
  /// **'收藏成功'**
  String get text_341;

  /// No description provided for @text_342.
  ///
  /// In zh, this message translates to:
  /// **'已收藏'**
  String get text_342;

  /// No description provided for @text_343.
  ///
  /// In zh, this message translates to:
  /// **'收藏失敗'**
  String get text_343;

  /// No description provided for @text_344.
  ///
  /// In zh, this message translates to:
  /// **'查看詳細資訊'**
  String get text_344;

  /// No description provided for @text_345.
  ///
  /// In zh, this message translates to:
  /// **'收藏此路線'**
  String get text_345;

  /// No description provided for @text_346.
  ///
  /// In zh, this message translates to:
  /// **'查看路線地圖'**
  String get text_346;

  /// No description provided for @text_347.
  ///
  /// In zh, this message translates to:
  /// **'歷史時間'**
  String get text_347;

  /// No description provided for @text_348.
  ///
  /// In zh, this message translates to:
  /// **'查看歷史班次'**
  String get text_348;

  /// No description provided for @text_349.
  ///
  /// In zh, this message translates to:
  /// **'已停止自動更新'**
  String get text_349;

  /// No description provided for @text_350.
  ///
  /// In zh, this message translates to:
  /// **'最近'**
  String get text_350;

  /// No description provided for @text_351.
  ///
  /// In zh, this message translates to:
  /// **'公車站牌選項'**
  String get text_351;

  /// No description provided for @text_352.
  ///
  /// In zh, this message translates to:
  /// **'下班車資訊'**
  String get text_352;

  /// No description provided for @text_353.
  ///
  /// In zh, this message translates to:
  /// **'查看預計到站時間'**
  String get text_353;

  /// No description provided for @text_354.
  ///
  /// In zh, this message translates to:
  /// **'站牌查詢'**
  String get text_354;

  /// No description provided for @text_355.
  ///
  /// In zh, this message translates to:
  /// **'查看詳細站牌資訊'**
  String get text_355;

  /// No description provided for @text_356.
  ///
  /// In zh, this message translates to:
  /// **'到站通知'**
  String get text_356;

  /// No description provided for @text_357.
  ///
  /// In zh, this message translates to:
  /// **'設定公車到站提醒'**
  String get text_357;

  /// No description provided for @text_358.
  ///
  /// In zh, this message translates to:
  /// **'收藏此站牌'**
  String get text_358;

  /// No description provided for @text_359.
  ///
  /// In zh, this message translates to:
  /// **'路線規劃'**
  String get text_359;

  /// No description provided for @text_360.
  ///
  /// In zh, this message translates to:
  /// **'規劃乘車路線'**
  String get text_360;

  /// No description provided for @text_361.
  ///
  /// In zh, this message translates to:
  /// **'目前沒有公車預估時間'**
  String get text_361;

  /// No description provided for @text_362.
  ///
  /// In zh, this message translates to:
  /// **'時間格式錯誤'**
  String get text_362;

  /// No description provided for @text_363.
  ///
  /// In zh, this message translates to:
  /// **'公車歷史資料'**
  String get text_363;

  /// No description provided for @text_364.
  ///
  /// In zh, this message translates to:
  /// **'搜尋站點名稱'**
  String get text_364;

  /// No description provided for @text_365.
  ///
  /// In zh, this message translates to:
  /// **'沒有符合的資料'**
  String get text_365;

  /// No description provided for @text_366.
  ///
  /// In zh, this message translates to:
  /// **'去程'**
  String get text_366;

  /// No description provided for @text_367.
  ///
  /// In zh, this message translates to:
  /// **'回程'**
  String get text_367;

  /// No description provided for @text_368.
  ///
  /// In zh, this message translates to:
  /// **'探索台灣城市'**
  String get text_368;

  /// No description provided for @text_369.
  ///
  /// In zh, this message translates to:
  /// **'充電樁資訊'**
  String get text_369;

  /// No description provided for @text_370.
  ///
  /// In zh, this message translates to:
  /// **'載入充電站資訊中...'**
  String get text_370;

  /// No description provided for @text_371.
  ///
  /// In zh, this message translates to:
  /// **'找不到符合的充電站'**
  String get text_371;

  /// No description provided for @text_372.
  ///
  /// In zh, this message translates to:
  /// **'請嘗試不同的搜尋關鍵字'**
  String get text_372;

  /// No description provided for @text_373.
  ///
  /// In zh, this message translates to:
  /// **'未命名充電站'**
  String get text_373;

  /// No description provided for @text_374.
  ///
  /// In zh, this message translates to:
  /// **'充電費率'**
  String get text_374;

  /// No description provided for @text_375.
  ///
  /// In zh, this message translates to:
  /// **'詳情見App'**
  String get text_375;

  /// No description provided for @text_376.
  ///
  /// In zh, this message translates to:
  /// **'停車費率'**
  String get text_376;

  /// No description provided for @text_377.
  ///
  /// In zh, this message translates to:
  /// **'依現場為準'**
  String get text_377;

  /// No description provided for @text_378.
  ///
  /// In zh, this message translates to:
  /// **'聯絡'**
  String get text_378;

  /// No description provided for @text_379.
  ///
  /// In zh, this message translates to:
  /// **'導航'**
  String get text_379;

  /// No description provided for @text_380.
  ///
  /// In zh, this message translates to:
  /// **'充電站'**
  String get text_380;

  /// No description provided for @text_381.
  ///
  /// In zh, this message translates to:
  /// **'分享'**
  String get text_381;

  /// No description provided for @text_382.
  ///
  /// In zh, this message translates to:
  /// **'充電站詳情'**
  String get text_382;

  /// No description provided for @text_383.
  ///
  /// In zh, this message translates to:
  /// **'最大功率'**
  String get text_383;

  /// No description provided for @text_384.
  ///
  /// In zh, this message translates to:
  /// **'可用接口'**
  String get text_384;

  /// No description provided for @text_385.
  ///
  /// In zh, this message translates to:
  /// **'分佈位置'**
  String get text_385;

  /// No description provided for @text_386.
  ///
  /// In zh, this message translates to:
  /// **'可用'**
  String get text_386;

  /// No description provided for @text_387.
  ///
  /// In zh, this message translates to:
  /// **'已滿'**
  String get text_387;

  /// No description provided for @text_388.
  ///
  /// In zh, this message translates to:
  /// **'維護中'**
  String get text_388;

  /// No description provided for @text_389.
  ///
  /// In zh, this message translates to:
  /// **'特斯拉'**
  String get text_389;

  /// No description provided for @text_390.
  ///
  /// In zh, this message translates to:
  /// **'未知類型'**
  String get text_390;

  /// No description provided for @text_391.
  ///
  /// In zh, this message translates to:
  /// **'沒有可用的充電接口'**
  String get text_391;

  /// No description provided for @text_392.
  ///
  /// In zh, this message translates to:
  /// **'此站點目前沒有提供充電服務'**
  String get text_392;

  /// No description provided for @text_393.
  ///
  /// In zh, this message translates to:
  /// **'高鐵列車時刻表'**
  String get text_393;

  /// No description provided for @text_394.
  ///
  /// In zh, this message translates to:
  /// **'台灣高鐵700T'**
  String get text_394;

  /// No description provided for @text_395.
  ///
  /// In zh, this message translates to:
  /// **'該行程已經存在'**
  String get text_395;

  /// No description provided for @text_396.
  ///
  /// In zh, this message translates to:
  /// **'行程添加成功'**
  String get text_396;

  /// No description provided for @text_397.
  ///
  /// In zh, this message translates to:
  /// **'添加行程失敗'**
  String get text_397;

  /// No description provided for @text_398.
  ///
  /// In zh, this message translates to:
  /// **'停靠站資訊'**
  String get text_398;

  /// No description provided for @text_399.
  ///
  /// In zh, this message translates to:
  /// **'列車編組'**
  String get text_399;

  /// No description provided for @text_400.
  ///
  /// In zh, this message translates to:
  /// **'列車長度'**
  String get text_400;

  /// No description provided for @text_401.
  ///
  /// In zh, this message translates to:
  /// **'最高時速'**
  String get text_401;

  /// No description provided for @text_402.
  ///
  /// In zh, this message translates to:
  /// **'營運速度'**
  String get text_402;

  /// No description provided for @text_403.
  ///
  /// In zh, this message translates to:
  /// **'座位配置'**
  String get text_403;

  /// No description provided for @text_404.
  ///
  /// In zh, this message translates to:
  /// **'標準座艙 + 商務座艙'**
  String get text_404;

  /// No description provided for @text_405.
  ///
  /// In zh, this message translates to:
  /// **'無障礙設施'**
  String get text_405;

  /// No description provided for @text_406.
  ///
  /// In zh, this message translates to:
  /// **'第5車廂'**
  String get text_406;

  /// No description provided for @text_407.
  ///
  /// In zh, this message translates to:
  /// **'哺集乳室'**
  String get text_407;

  /// No description provided for @text_408.
  ///
  /// In zh, this message translates to:
  /// **'台灣高鐵'**
  String get text_408;

  /// No description provided for @text_409.
  ///
  /// In zh, this message translates to:
  /// **'起站'**
  String get text_409;

  /// No description provided for @text_410.
  ///
  /// In zh, this message translates to:
  /// **'終站'**
  String get text_410;

  /// No description provided for @text_411.
  ///
  /// In zh, this message translates to:
  /// **'正常停靠'**
  String get text_411;

  /// No description provided for @text_412.
  ///
  /// In zh, this message translates to:
  /// **'北高時間'**
  String get text_412;

  /// No description provided for @text_413.
  ///
  /// In zh, this message translates to:
  /// **'座位數'**
  String get text_413;

  /// No description provided for @text_414.
  ///
  /// In zh, this message translates to:
  /// **'取得站點資料失敗'**
  String get text_414;

  /// No description provided for @text_415.
  ///
  /// In zh, this message translates to:
  /// **'公車站'**
  String get text_415;

  /// No description provided for @text_416.
  ///
  /// In zh, this message translates to:
  /// **'捷運站'**
  String get text_416;

  /// No description provided for @text_417.
  ///
  /// In zh, this message translates to:
  /// **'火車站'**
  String get text_417;

  /// No description provided for @text_418.
  ///
  /// In zh, this message translates to:
  /// **'高鐵站'**
  String get text_418;

  /// No description provided for @text_419.
  ///
  /// In zh, this message translates to:
  /// **'找不到附近的站牌'**
  String get text_419;

  /// No description provided for @text_420.
  ///
  /// In zh, this message translates to:
  /// **'重試'**
  String get text_420;

  /// No description provided for @text_421.
  ///
  /// In zh, this message translates to:
  /// **'這是高鐵站的內容'**
  String get text_421;

  /// No description provided for @text_422.
  ///
  /// In zh, this message translates to:
  /// **'開發中'**
  String get text_422;

  /// No description provided for @text_423.
  ///
  /// In zh, this message translates to:
  /// **'無數據，返回空列表'**
  String get text_423;

  /// No description provided for @text_424.
  ///
  /// In zh, this message translates to:
  /// **'批次查詢失敗'**
  String get text_424;

  /// No description provided for @text_425.
  ///
  /// In zh, this message translates to:
  /// **'開始逐個查詢...'**
  String get text_425;

  /// No description provided for @text_426.
  ///
  /// In zh, this message translates to:
  /// **'開始合併路線資訊...'**
  String get text_426;

  /// No description provided for @text_427.
  ///
  /// In zh, this message translates to:
  /// **'和'**
  String get text_427;

  /// No description provided for @text_428.
  ///
  /// In zh, this message translates to:
  /// **'未知目的地'**
  String get text_428;

  /// No description provided for @text_429.
  ///
  /// In zh, this message translates to:
  /// **'未知出發地'**
  String get text_429;

  /// No description provided for @text_430.
  ///
  /// In zh, this message translates to:
  /// **'沒有資料'**
  String get text_430;

  /// No description provided for @text_431.
  ///
  /// In zh, this message translates to:
  /// **'城市_站點名'**
  String get text_431;

  /// No description provided for @text_432.
  ///
  /// In zh, this message translates to:
  /// **'[Cache] 快取未命中或過期，請求遠端資料 \$key'**
  String get text_432;

  /// No description provided for @text_433.
  ///
  /// In zh, this message translates to:
  /// **'無內容'**
  String get text_433;

  /// No description provided for @text_434.
  ///
  /// In zh, this message translates to:
  /// **'用戶拒絕通知'**
  String get text_434;

  /// No description provided for @text_435.
  ///
  /// In zh, this message translates to:
  /// **'通知中心'**
  String get text_435;

  /// No description provided for @text_436.
  ///
  /// In zh, this message translates to:
  /// **'暫無新通知'**
  String get text_436;

  /// No description provided for @text_437.
  ///
  /// In zh, this message translates to:
  /// **'所有重要資訊都會在這裡顯示'**
  String get text_437;

  /// No description provided for @text_438.
  ///
  /// In zh, this message translates to:
  /// **'重新整理'**
  String get text_438;

  /// No description provided for @text_439.
  ///
  /// In zh, this message translates to:
  /// **'全部通知'**
  String get text_439;

  /// No description provided for @text_440.
  ///
  /// In zh, this message translates to:
  /// **'警告'**
  String get text_440;

  /// No description provided for @text_441.
  ///
  /// In zh, this message translates to:
  /// **'錯誤'**
  String get text_441;

  /// No description provided for @text_442.
  ///
  /// In zh, this message translates to:
  /// **'成功'**
  String get text_442;

  /// No description provided for @text_443.
  ///
  /// In zh, this message translates to:
  /// **'優惠'**
  String get text_443;

  /// No description provided for @text_444.
  ///
  /// In zh, this message translates to:
  /// **'資訊'**
  String get text_444;

  /// No description provided for @text_445.
  ///
  /// In zh, this message translates to:
  /// **'交通助手'**
  String get text_445;

  /// No description provided for @text_446.
  ///
  /// In zh, this message translates to:
  /// **'設定'**
  String get text_446;

  /// No description provided for @text_447.
  ///
  /// In zh, this message translates to:
  /// **'系統設定'**
  String get text_447;

  /// No description provided for @text_448.
  ///
  /// In zh, this message translates to:
  /// **'啟用即時通知'**
  String get text_448;

  /// No description provided for @text_449.
  ///
  /// In zh, this message translates to:
  /// **'接收公車到站與天氣警報'**
  String get text_449;

  /// No description provided for @text_450.
  ///
  /// In zh, this message translates to:
  /// **'深色模式'**
  String get text_450;

  /// No description provided for @text_451.
  ///
  /// In zh, this message translates to:
  /// **'語言設定'**
  String get text_451;

  /// No description provided for @text_452.
  ///
  /// In zh, this message translates to:
  /// **'資料管理'**
  String get text_452;

  /// No description provided for @text_453.
  ///
  /// In zh, this message translates to:
  /// **'資料來源說明'**
  String get text_453;

  /// No description provided for @text_454.
  ///
  /// In zh, this message translates to:
  /// **'清除數據庫'**
  String get text_454;

  /// No description provided for @text_455.
  ///
  /// In zh, this message translates to:
  /// **'刪除所有儲存的常用行程與快取'**
  String get text_455;

  /// No description provided for @text_456.
  ///
  /// In zh, this message translates to:
  /// **'支援與關於'**
  String get text_456;

  /// No description provided for @text_457.
  ///
  /// In zh, this message translates to:
  /// **'評分我們'**
  String get text_457;

  /// No description provided for @text_458.
  ///
  /// In zh, this message translates to:
  /// **'問題回饋'**
  String get text_458;

  /// No description provided for @text_459.
  ///
  /// In zh, this message translates to:
  /// **'關於我們'**
  String get text_459;

  /// No description provided for @text_460.
  ///
  /// In zh, this message translates to:
  /// **'開發者設定'**
  String get text_460;

  /// No description provided for @text_461.
  ///
  /// In zh, this message translates to:
  /// **'選擇語言'**
  String get text_461;

  /// No description provided for @text_462.
  ///
  /// In zh, this message translates to:
  /// **'確認清除？'**
  String get text_462;

  /// No description provided for @text_463.
  ///
  /// In zh, this message translates to:
  /// **'這將刪除所有儲存的資料，且無法復原。是否繼續？'**
  String get text_463;

  /// No description provided for @text_464.
  ///
  /// In zh, this message translates to:
  /// **'✅ 數據庫已清除'**
  String get text_464;

  /// No description provided for @text_465.
  ///
  /// In zh, this message translates to:
  /// **'確定清除'**
  String get text_465;

  /// No description provided for @text_466.
  ///
  /// In zh, this message translates to:
  /// **'資料來源'**
  String get text_466;

  /// No description provided for @text_467.
  ///
  /// In zh, this message translates to:
  /// **'本應用的數據來源於以下平台：'**
  String get text_467;

  /// No description provided for @text_468.
  ///
  /// In zh, this message translates to:
  /// **'• TDX 交通部運輸資料流通服務平臺'**
  String get text_468;

  /// No description provided for @text_469.
  ///
  /// In zh, this message translates to:
  /// **'• CWA 中央氣象署開放資料平臺'**
  String get text_469;

  /// No description provided for @text_470.
  ///
  /// In zh, this message translates to:
  /// **'所有即時資訊以各平臺官方發佈為準。'**
  String get text_470;

  /// No description provided for @text_471.
  ///
  /// In zh, this message translates to:
  /// **'確定'**
  String get text_471;

  /// No description provided for @text_472.
  ///
  /// In zh, this message translates to:
  /// **'最高速度'**
  String get text_472;

  /// No description provided for @text_473.
  ///
  /// In zh, this message translates to:
  /// **'平均速度'**
  String get text_473;

  /// No description provided for @text_474.
  ///
  /// In zh, this message translates to:
  /// **'累計里程'**
  String get text_474;

  /// No description provided for @text_475.
  ///
  /// In zh, this message translates to:
  /// **'行程時間'**
  String get text_475;

  /// No description provided for @text_476.
  ///
  /// In zh, this message translates to:
  /// **'海拔'**
  String get text_476;

  /// No description provided for @text_477.
  ///
  /// In zh, this message translates to:
  /// **'定位精度'**
  String get text_477;

  /// No description provided for @text_478.
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get text_478;

  /// No description provided for @text_479.
  ///
  /// In zh, this message translates to:
  /// **'校準'**
  String get text_479;

  /// No description provided for @text_480.
  ///
  /// In zh, this message translates to:
  /// **'記錄'**
  String get text_480;

  /// No description provided for @text_481.
  ///
  /// In zh, this message translates to:
  /// **'速度記錄已保存'**
  String get text_481;

  /// No description provided for @text_482.
  ///
  /// In zh, this message translates to:
  /// **'設置'**
  String get text_482;

  /// No description provided for @text_483.
  ///
  /// In zh, this message translates to:
  /// **'速度單位'**
  String get text_483;

  /// No description provided for @text_484.
  ///
  /// In zh, this message translates to:
  /// **'小數位數'**
  String get text_484;

  /// No description provided for @text_485.
  ///
  /// In zh, this message translates to:
  /// **'主題顏色'**
  String get text_485;

  /// No description provided for @text_486.
  ///
  /// In zh, this message translates to:
  /// **'顯示選項'**
  String get text_486;

  /// No description provided for @text_487.
  ///
  /// In zh, this message translates to:
  /// **'數位顯示'**
  String get text_487;

  /// No description provided for @text_488.
  ///
  /// In zh, this message translates to:
  /// **'指針顯示'**
  String get text_488;

  /// No description provided for @text_489.
  ///
  /// In zh, this message translates to:
  /// **'速度記錄'**
  String get text_489;

  /// No description provided for @text_490.
  ///
  /// In zh, this message translates to:
  /// **'無記錄'**
  String get text_490;

  /// No description provided for @text_491.
  ///
  /// In zh, this message translates to:
  /// **'清除記錄'**
  String get text_491;

  /// No description provided for @text_492.
  ///
  /// In zh, this message translates to:
  /// **'重置確認'**
  String get text_492;

  /// No description provided for @text_493.
  ///
  /// In zh, this message translates to:
  /// **'確定要重置所有行程數據嗎？\\n（最高速度記錄將保留）'**
  String get text_493;

  /// No description provided for @text_494.
  ///
  /// In zh, this message translates to:
  /// **'行程數據已重置'**
  String get text_494;

  /// No description provided for @text_495.
  ///
  /// In zh, this message translates to:
  /// **'速度計校準'**
  String get text_495;

  /// No description provided for @text_496.
  ///
  /// In zh, this message translates to:
  /// **'輸入參考速度以校準儀表：'**
  String get text_496;

  /// No description provided for @text_497.
  ///
  /// In zh, this message translates to:
  /// **'停車資訊'**
  String get text_497;

  /// No description provided for @text_498.
  ///
  /// In zh, this message translates to:
  /// **'找不到停車場'**
  String get text_498;

  /// No description provided for @text_499.
  ///
  /// In zh, this message translates to:
  /// **'請嘗試不同的搜尋條件'**
  String get text_499;

  /// No description provided for @text_500.
  ///
  /// In zh, this message translates to:
  /// **'未命名停車場'**
  String get text_500;

  /// No description provided for @text_501.
  ///
  /// In zh, this message translates to:
  /// **'無地址資訊'**
  String get text_501;

  /// No description provided for @text_502.
  ///
  /// In zh, this message translates to:
  /// **'未知名稱'**
  String get text_502;

  /// No description provided for @text_503.
  ///
  /// In zh, this message translates to:
  /// **'充足'**
  String get text_503;

  /// No description provided for @text_504.
  ///
  /// In zh, this message translates to:
  /// **'普通'**
  String get text_504;

  /// No description provided for @text_505.
  ///
  /// In zh, this message translates to:
  /// **'緊張'**
  String get text_505;

  /// No description provided for @text_506.
  ///
  /// In zh, this message translates to:
  /// **'無車位資訊'**
  String get text_506;

  /// No description provided for @text_507.
  ///
  /// In zh, this message translates to:
  /// **'費用'**
  String get text_507;

  /// No description provided for @text_508.
  ///
  /// In zh, this message translates to:
  /// **'無資訊'**
  String get text_508;

  /// No description provided for @text_509.
  ///
  /// In zh, this message translates to:
  /// **'無法開啟地圖'**
  String get text_509;

  /// No description provided for @text_510.
  ///
  /// In zh, this message translates to:
  /// **'停車場詳情'**
  String get text_510;

  /// No description provided for @text_511.
  ///
  /// In zh, this message translates to:
  /// **'基本資訊'**
  String get text_511;

  /// No description provided for @text_512.
  ///
  /// In zh, this message translates to:
  /// **'停車場 ID'**
  String get text_512;

  /// No description provided for @text_513.
  ///
  /// In zh, this message translates to:
  /// **'地址'**
  String get text_513;

  /// No description provided for @text_514.
  ///
  /// In zh, this message translates to:
  /// **'聯絡電話'**
  String get text_514;

  /// No description provided for @text_515.
  ///
  /// In zh, this message translates to:
  /// **'費用資訊'**
  String get text_515;

  /// No description provided for @text_516.
  ///
  /// In zh, this message translates to:
  /// **'收費方式'**
  String get text_516;

  /// No description provided for @text_517.
  ///
  /// In zh, this message translates to:
  /// **'收費種類'**
  String get text_517;

  /// No description provided for @text_518.
  ///
  /// In zh, this message translates to:
  /// **'設施服務'**
  String get text_518;

  /// No description provided for @text_519.
  ///
  /// In zh, this message translates to:
  /// **'停車種類'**
  String get text_519;

  /// No description provided for @text_520.
  ///
  /// In zh, this message translates to:
  /// **'營運描述'**
  String get text_520;

  /// No description provided for @text_521.
  ///
  /// In zh, this message translates to:
  /// **'其他資訊'**
  String get text_521;

  /// No description provided for @text_522.
  ///
  /// In zh, this message translates to:
  /// **'全年無休'**
  String get text_522;

  /// No description provided for @text_523.
  ///
  /// In zh, this message translates to:
  /// **'充電樁'**
  String get text_523;

  /// No description provided for @text_524.
  ///
  /// In zh, this message translates to:
  /// **'可過夜'**
  String get text_524;

  /// No description provided for @text_525.
  ///
  /// In zh, this message translates to:
  /// **'車輛偵測'**
  String get text_525;

  /// No description provided for @text_526.
  ///
  /// In zh, this message translates to:
  /// **'無障礙車位'**
  String get text_526;

  /// No description provided for @text_527.
  ///
  /// In zh, this message translates to:
  /// **'位置資訊'**
  String get text_527;

  /// No description provided for @text_528.
  ///
  /// In zh, this message translates to:
  /// **'停車場'**
  String get text_528;

  /// No description provided for @text_529.
  ///
  /// In zh, this message translates to:
  /// **'無即時車位資訊'**
  String get text_529;

  /// No description provided for @text_530.
  ///
  /// In zh, this message translates to:
  /// **'剩餘車位'**
  String get text_530;

  /// No description provided for @text_531.
  ///
  /// In zh, this message translates to:
  /// **'是'**
  String get text_531;

  /// No description provided for @text_532.
  ///
  /// In zh, this message translates to:
  /// **'否'**
  String get text_532;

  /// No description provided for @text_533.
  ///
  /// In zh, this message translates to:
  /// **'地理位置'**
  String get text_533;

  /// No description provided for @text_534.
  ///
  /// In zh, this message translates to:
  /// **'撥打電話'**
  String get text_534;

  /// No description provided for @text_535.
  ///
  /// In zh, this message translates to:
  /// **'開始導航'**
  String get text_535;

  /// No description provided for @text_536.
  ///
  /// In zh, this message translates to:
  /// **'平面'**
  String get text_536;

  /// No description provided for @text_537.
  ///
  /// In zh, this message translates to:
  /// **'立體'**
  String get text_537;

  /// No description provided for @text_538.
  ///
  /// In zh, this message translates to:
  /// **'地下'**
  String get text_538;

  /// No description provided for @text_539.
  ///
  /// In zh, this message translates to:
  /// **'立體停車塔'**
  String get text_539;

  /// No description provided for @text_540.
  ///
  /// In zh, this message translates to:
  /// **'立體機械式'**
  String get text_540;

  /// No description provided for @text_541.
  ///
  /// In zh, this message translates to:
  /// **'同時涵蓋2種以上'**
  String get text_541;

  /// No description provided for @text_542.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get text_542;

  /// No description provided for @text_543.
  ///
  /// In zh, this message translates to:
  /// **'計時'**
  String get text_543;

  /// No description provided for @text_544.
  ///
  /// In zh, this message translates to:
  /// **'計次'**
  String get text_544;

  /// No description provided for @text_545.
  ///
  /// In zh, this message translates to:
  /// **'月租'**
  String get text_545;

  /// No description provided for @text_546.
  ///
  /// In zh, this message translates to:
  /// **'免費'**
  String get text_546;

  /// No description provided for @text_547.
  ///
  /// In zh, this message translates to:
  /// **'自行找尋停車位'**
  String get text_547;

  /// No description provided for @text_548.
  ///
  /// In zh, this message translates to:
  /// **'有導引輔助設施協助尋找停車位'**
  String get text_548;

  /// No description provided for @text_549.
  ///
  /// In zh, this message translates to:
  /// **'人工導引停找車位'**
  String get text_549;

  /// No description provided for @text_550.
  ///
  /// In zh, this message translates to:
  /// **'代客泊車'**
  String get text_550;

  /// No description provided for @text_551.
  ///
  /// In zh, this message translates to:
  /// **'混合型'**
  String get text_551;

  /// No description provided for @text_552.
  ///
  /// In zh, this message translates to:
  /// **'停車轉乘公共運輸'**
  String get text_552;

  /// No description provided for @text_553.
  ///
  /// In zh, this message translates to:
  /// **'臨時停車接送'**
  String get text_553;

  /// No description provided for @text_554.
  ///
  /// In zh, this message translates to:
  /// **'停車後轉使用公共自行車'**
  String get text_554;

  /// No description provided for @text_555.
  ///
  /// In zh, this message translates to:
  /// **'停車後步行'**
  String get text_555;

  /// No description provided for @text_556.
  ///
  /// In zh, this message translates to:
  /// **'活動專用停車場'**
  String get text_556;

  /// No description provided for @text_557.
  ///
  /// In zh, this message translates to:
  /// **'休息站專用停車場'**
  String get text_557;

  /// No description provided for @text_558.
  ///
  /// In zh, this message translates to:
  /// **'服務區專用停車場'**
  String get text_558;

  /// No description provided for @text_559.
  ///
  /// In zh, this message translates to:
  /// **'貨車及大型車停車場'**
  String get text_559;

  /// No description provided for @text_560.
  ///
  /// In zh, this message translates to:
  /// **'共享汽車租用服務停車場'**
  String get text_560;

  /// No description provided for @text_561.
  ///
  /// In zh, this message translates to:
  /// **'共乘服務停車場'**
  String get text_561;

  /// No description provided for @text_562.
  ///
  /// In zh, this message translates to:
  /// **'軌道場站'**
  String get text_562;

  /// No description provided for @text_563.
  ///
  /// In zh, this message translates to:
  /// **'機場場站'**
  String get text_563;

  /// No description provided for @text_564.
  ///
  /// In zh, this message translates to:
  /// **'船舶場站'**
  String get text_564;

  /// No description provided for @text_565.
  ///
  /// In zh, this message translates to:
  /// **'商圈'**
  String get text_565;

  /// No description provided for @text_566.
  ///
  /// In zh, this message translates to:
  /// **'餐廳'**
  String get text_566;

  /// No description provided for @text_567.
  ///
  /// In zh, this message translates to:
  /// **'運動場'**
  String get text_567;

  /// No description provided for @text_568.
  ///
  /// In zh, this message translates to:
  /// **'飯店'**
  String get text_568;

  /// No description provided for @text_569.
  ///
  /// In zh, this message translates to:
  /// **'觀光地標'**
  String get text_569;

  /// No description provided for @text_570.
  ///
  /// In zh, this message translates to:
  /// **'電影院'**
  String get text_570;

  /// No description provided for @text_571.
  ///
  /// In zh, this message translates to:
  /// **'觀光景點'**
  String get text_571;

  /// No description provided for @text_572.
  ///
  /// In zh, this message translates to:
  /// **'學校'**
  String get text_572;

  /// No description provided for @text_573.
  ///
  /// In zh, this message translates to:
  /// **'美術博物館'**
  String get text_573;

  /// No description provided for @text_574.
  ///
  /// In zh, this message translates to:
  /// **'展覽中心'**
  String get text_574;

  /// No description provided for @text_575.
  ///
  /// In zh, this message translates to:
  /// **'會議中心'**
  String get text_575;

  /// No description provided for @text_576.
  ///
  /// In zh, this message translates to:
  /// **'宗教機構'**
  String get text_576;

  /// No description provided for @text_577.
  ///
  /// In zh, this message translates to:
  /// **'賣場'**
  String get text_577;

  /// No description provided for @text_578.
  ///
  /// In zh, this message translates to:
  /// **'動物園'**
  String get text_578;

  /// No description provided for @text_579.
  ///
  /// In zh, this message translates to:
  /// **'高速公路'**
  String get text_579;

  /// No description provided for @text_580.
  ///
  /// In zh, this message translates to:
  /// **'政府部門'**
  String get text_580;

  /// No description provided for @text_581.
  ///
  /// In zh, this message translates to:
  /// **'住宅區'**
  String get text_581;

  /// No description provided for @text_582.
  ///
  /// In zh, this message translates to:
  /// **'夜市'**
  String get text_582;

  /// No description provided for @text_583.
  ///
  /// In zh, this message translates to:
  /// **'市場'**
  String get text_583;

  /// No description provided for @text_584.
  ///
  /// In zh, this message translates to:
  /// **'公園'**
  String get text_584;

  /// No description provided for @text_585.
  ///
  /// In zh, this message translates to:
  /// **'火車'**
  String get text_585;

  /// No description provided for @text_586.
  ///
  /// In zh, this message translates to:
  /// **'高鐵'**
  String get text_586;

  /// No description provided for @text_587.
  ///
  /// In zh, this message translates to:
  /// **'捷運'**
  String get text_587;

  /// No description provided for @text_588.
  ///
  /// In zh, this message translates to:
  /// **'公車'**
  String get text_588;

  /// No description provided for @text_589.
  ///
  /// In zh, this message translates to:
  /// **'飛機'**
  String get text_589;

  /// No description provided for @text_590.
  ///
  /// In zh, this message translates to:
  /// **'客運'**
  String get text_590;

  /// No description provided for @text_591.
  ///
  /// In zh, this message translates to:
  /// **'市政府站'**
  String get text_591;

  /// No description provided for @text_592.
  ///
  /// In zh, this message translates to:
  /// **'信義安和'**
  String get text_592;

  /// No description provided for @text_593.
  ///
  /// In zh, this message translates to:
  /// **'士林夜市'**
  String get text_593;

  /// No description provided for @text_594.
  ///
  /// In zh, this message translates to:
  /// **'劍潭站'**
  String get text_594;

  /// No description provided for @text_595.
  ///
  /// In zh, this message translates to:
  /// **'中山國中'**
  String get text_595;

  /// No description provided for @text_596.
  ///
  /// In zh, this message translates to:
  /// **'松山機場'**
  String get text_596;

  /// No description provided for @text_597.
  ///
  /// In zh, this message translates to:
  /// **'圓山飯店'**
  String get text_597;

  /// No description provided for @text_598.
  ///
  /// In zh, this message translates to:
  /// **'選擇站牌'**
  String get text_598;

  /// No description provided for @text_599.
  ///
  /// In zh, this message translates to:
  /// **'搜尋站牌'**
  String get text_599;

  /// No description provided for @text_600.
  ///
  /// In zh, this message translates to:
  /// **'正在載入路線數據...'**
  String get text_600;

  /// No description provided for @text_601.
  ///
  /// In zh, this message translates to:
  /// **'選擇路線'**
  String get text_601;

  /// No description provided for @text_602.
  ///
  /// In zh, this message translates to:
  /// **'請選擇路線'**
  String get text_602;

  /// No description provided for @text_603.
  ///
  /// In zh, this message translates to:
  /// **'確認行程'**
  String get text_603;

  /// No description provided for @text_604.
  ///
  /// In zh, this message translates to:
  /// **'行程規畫'**
  String get text_604;

  /// No description provided for @text_605.
  ///
  /// In zh, this message translates to:
  /// **'請選擇'**
  String get text_605;

  /// No description provided for @text_606.
  ///
  /// In zh, this message translates to:
  /// **'選擇到達站'**
  String get text_606;

  /// No description provided for @text_607.
  ///
  /// In zh, this message translates to:
  /// **'搜尋站點'**
  String get text_607;

  /// No description provided for @text_608.
  ///
  /// In zh, this message translates to:
  /// **'搜尋路線'**
  String get text_608;

  /// No description provided for @text_609.
  ///
  /// In zh, this message translates to:
  /// **'選擇類別'**
  String get text_609;

  /// No description provided for @text_610.
  ///
  /// In zh, this message translates to:
  /// **'將路線 \$route 添加到以下類別:'**
  String get text_610;

  /// No description provided for @text_611.
  ///
  /// In zh, this message translates to:
  /// **'該行程已經存在。'**
  String get text_611;

  /// No description provided for @text_612.
  ///
  /// In zh, this message translates to:
  /// **'行程添加成功！'**
  String get text_612;

  /// No description provided for @text_613.
  ///
  /// In zh, this message translates to:
  /// **'添加行程失敗。'**
  String get text_613;

  /// No description provided for @text_614.
  ///
  /// In zh, this message translates to:
  /// **'添加到旅行'**
  String get text_614;

  /// No description provided for @text_615.
  ///
  /// In zh, this message translates to:
  /// **'添加到上班通勤'**
  String get text_615;

  /// No description provided for @text_616.
  ///
  /// In zh, this message translates to:
  /// **'選擇站點'**
  String get text_616;

  /// No description provided for @text_617.
  ///
  /// In zh, this message translates to:
  /// **'輸入站名搜尋...'**
  String get text_617;

  /// No description provided for @text_618.
  ///
  /// In zh, this message translates to:
  /// **'找不到相關站點'**
  String get text_618;

  /// No description provided for @text_619.
  ///
  /// In zh, this message translates to:
  /// **'確認選擇'**
  String get text_619;

  /// No description provided for @text_620.
  ///
  /// In zh, this message translates to:
  /// **'搜尋'**
  String get text_620;

  /// No description provided for @text_621.
  ///
  /// In zh, this message translates to:
  /// **'尚未取得'**
  String get text_621;

  /// No description provided for @text_622.
  ///
  /// In zh, this message translates to:
  /// **'圓山交流道'**
  String get text_622;

  /// No description provided for @text_623.
  ///
  /// In zh, this message translates to:
  /// **'前方道路施工 請減速慢行'**
  String get text_623;

  /// No description provided for @text_624.
  ///
  /// In zh, this message translates to:
  /// **'施工'**
  String get text_624;

  /// No description provided for @text_625.
  ///
  /// In zh, this message translates to:
  /// **'定位未授權'**
  String get text_625;

  /// No description provided for @text_626.
  ///
  /// In zh, this message translates to:
  /// **'事故'**
  String get text_626;

  /// No description provided for @text_627.
  ///
  /// In zh, this message translates to:
  /// **'國道1號 25.2k 小客車追撞'**
  String get text_627;

  /// No description provided for @text_628.
  ///
  /// In zh, this message translates to:
  /// **'北'**
  String get text_628;

  /// No description provided for @text_629.
  ///
  /// In zh, this message translates to:
  /// **'東北'**
  String get text_629;

  /// No description provided for @text_630.
  ///
  /// In zh, this message translates to:
  /// **'東'**
  String get text_630;

  /// No description provided for @text_631.
  ///
  /// In zh, this message translates to:
  /// **'東南'**
  String get text_631;

  /// No description provided for @text_632.
  ///
  /// In zh, this message translates to:
  /// **'南'**
  String get text_632;

  /// No description provided for @text_633.
  ///
  /// In zh, this message translates to:
  /// **'西南'**
  String get text_633;

  /// No description provided for @text_634.
  ///
  /// In zh, this message translates to:
  /// **'西'**
  String get text_634;

  /// No description provided for @text_635.
  ///
  /// In zh, this message translates to:
  /// **'西北'**
  String get text_635;

  /// No description provided for @text_636.
  ///
  /// In zh, this message translates to:
  /// **'高速公路行車助理系統 (範例)'**
  String get text_636;

  /// No description provided for @text_637.
  ///
  /// In zh, this message translates to:
  /// **'目前位置'**
  String get text_637;

  /// No description provided for @text_638.
  ///
  /// In zh, this message translates to:
  /// **'最近交流道'**
  String get text_638;

  /// No description provided for @text_639.
  ///
  /// In zh, this message translates to:
  /// **'可變標誌 CMS'**
  String get text_639;

  /// No description provided for @text_640.
  ///
  /// In zh, this message translates to:
  /// **'前方 3 公里內事件'**
  String get text_640;

  /// No description provided for @text_641.
  ///
  /// In zh, this message translates to:
  /// **'無事故 / 無施工'**
  String get text_641;

  /// No description provided for @text_642.
  ///
  /// In zh, this message translates to:
  /// **'重新整理（示範）'**
  String get text_642;

  /// No description provided for @text_643.
  ///
  /// In zh, this message translates to:
  /// **'高速公路道路事件資訊'**
  String get text_643;

  /// No description provided for @text_644.
  ///
  /// In zh, this message translates to:
  /// **'查看高速公路道路事件資訊'**
  String get text_644;

  /// No description provided for @text_645.
  ///
  /// In zh, this message translates to:
  /// **'沒有事件資料'**
  String get text_645;

  /// No description provided for @text_646.
  ///
  /// In zh, this message translates to:
  /// **'事件'**
  String get text_646;

  /// No description provided for @text_647.
  ///
  /// In zh, this message translates to:
  /// **'未知位置'**
  String get text_647;

  /// No description provided for @text_648.
  ///
  /// In zh, this message translates to:
  /// **'無'**
  String get text_648;

  /// No description provided for @text_649.
  ///
  /// In zh, this message translates to:
  /// **'電力機車頭，最高時速130km/h'**
  String get text_649;

  /// No description provided for @text_650.
  ///
  /// In zh, this message translates to:
  /// **'城際電聯車，最高時速130km/h，12節編組'**
  String get text_650;

  /// No description provided for @text_651.
  ///
  /// In zh, this message translates to:
  /// **'區間通勤電聯車，最高時速130km/h，10節編組'**
  String get text_651;

  /// No description provided for @text_652.
  ///
  /// In zh, this message translates to:
  /// **'推拉式自強號'**
  String get text_652;

  /// No description provided for @text_653.
  ///
  /// In zh, this message translates to:
  /// **'推拉式電聯車，最高時速130km/h，12節編組'**
  String get text_653;

  /// No description provided for @text_654.
  ///
  /// In zh, this message translates to:
  /// **'列車時刻表'**
  String get text_654;

  /// No description provided for @text_655.
  ///
  /// In zh, this message translates to:
  /// **'列車資訊'**
  String get text_655;

  /// No description provided for @text_656.
  ///
  /// In zh, this message translates to:
  /// **'行李服務'**
  String get text_656;

  /// No description provided for @text_657.
  ///
  /// In zh, this message translates to:
  /// **'餐飲服務'**
  String get text_657;

  /// No description provided for @text_658.
  ///
  /// In zh, this message translates to:
  /// **'自行車車廂'**
  String get text_658;

  /// No description provided for @text_659.
  ///
  /// In zh, this message translates to:
  /// **'哺乳設施'**
  String get text_659;

  /// No description provided for @text_660.
  ///
  /// In zh, this message translates to:
  /// **'每日行駛'**
  String get text_660;

  /// No description provided for @text_661.
  ///
  /// In zh, this message translates to:
  /// **'加班列車'**
  String get text_661;

  /// No description provided for @text_662.
  ///
  /// In zh, this message translates to:
  /// **'停駛'**
  String get text_662;

  /// No description provided for @text_663.
  ///
  /// In zh, this message translates to:
  /// **'提供'**
  String get text_663;

  /// No description provided for @text_664.
  ///
  /// In zh, this message translates to:
  /// **'跨日行駛'**
  String get text_664;

  /// No description provided for @text_665.
  ///
  /// In zh, this message translates to:
  /// **'準點運行'**
  String get text_665;

  /// No description provided for @text_666.
  ///
  /// In zh, this message translates to:
  /// **'即時資訊'**
  String get text_666;

  /// No description provided for @text_667.
  ///
  /// In zh, this message translates to:
  /// **'自強(推拉式自強號且無自行車車廂)'**
  String get text_667;

  /// No description provided for @text_668.
  ///
  /// In zh, this message translates to:
  /// **'自強(推拉式自強號且有自行車車廂)'**
  String get text_668;

  /// No description provided for @text_669.
  ///
  /// In zh, this message translates to:
  /// **'太魯閣(太魯閣)'**
  String get text_669;

  /// No description provided for @text_670.
  ///
  /// In zh, this message translates to:
  /// **'普悠瑪(普悠瑪)'**
  String get text_670;

  /// No description provided for @text_671.
  ///
  /// In zh, this message translates to:
  /// **'列車編組資訊'**
  String get text_671;

  /// No description provided for @text_672.
  ///
  /// In zh, this message translates to:
  /// **'列車型號'**
  String get text_672;

  /// No description provided for @text_673.
  ///
  /// In zh, this message translates to:
  /// **'無障礙車廂'**
  String get text_673;

  /// No description provided for @text_674.
  ///
  /// In zh, this message translates to:
  /// **'車長室'**
  String get text_674;

  /// No description provided for @text_675.
  ///
  /// In zh, this message translates to:
  /// **'親子車廂'**
  String get text_675;

  /// No description provided for @text_676.
  ///
  /// In zh, this message translates to:
  /// **'測試BETA人員'**
  String get text_676;

  /// No description provided for @text_677.
  ///
  /// In zh, this message translates to:
  /// **'歷史行程'**
  String get text_677;

  /// No description provided for @text_678.
  ///
  /// In zh, this message translates to:
  /// **'里程'**
  String get text_678;

  /// No description provided for @text_679.
  ///
  /// In zh, this message translates to:
  /// **'版本資訊'**
  String get text_679;

  /// No description provided for @text_680.
  ///
  /// In zh, this message translates to:
  /// **'查看應用版本與詳細資訊'**
  String get text_680;

  /// No description provided for @text_681.
  ///
  /// In zh, this message translates to:
  /// **'Token 複製到剪貼簿'**
  String get text_681;

  /// No description provided for @text_682.
  ///
  /// In zh, this message translates to:
  /// **'回報BUG 和建議'**
  String get text_682;

  /// No description provided for @text_683.
  ///
  /// In zh, this message translates to:
  /// **'協助我們改進應用程式'**
  String get text_683;

  /// No description provided for @text_684.
  ///
  /// In zh, this message translates to:
  /// **'觸發通知'**
  String get text_684;

  /// No description provided for @text_685.
  ///
  /// In zh, this message translates to:
  /// **'測試推播通知功能'**
  String get text_685;

  /// No description provided for @text_686.
  ///
  /// In zh, this message translates to:
  /// **'桃園國際機場'**
  String get text_686;

  /// No description provided for @text_687.
  ///
  /// In zh, this message translates to:
  /// **'機場捷運'**
  String get text_687;

  /// No description provided for @text_688.
  ///
  /// In zh, this message translates to:
  /// **'直達台北車站，約35分鐘'**
  String get text_688;

  /// No description provided for @text_689.
  ///
  /// In zh, this message translates to:
  /// **'客運巴士'**
  String get text_689;

  /// No description provided for @text_690.
  ///
  /// In zh, this message translates to:
  /// **'多條路線通往全台各地'**
  String get text_690;

  /// No description provided for @text_691.
  ///
  /// In zh, this message translates to:
  /// **'計程車'**
  String get text_691;

  /// No description provided for @text_692.
  ///
  /// In zh, this message translates to:
  /// **'24小時排班服務'**
  String get text_692;

  /// No description provided for @text_693.
  ///
  /// In zh, this message translates to:
  /// **'租車服務'**
  String get text_693;

  /// No description provided for @text_694.
  ///
  /// In zh, this message translates to:
  /// **'各大租車公司進駐'**
  String get text_694;

  /// No description provided for @text_695.
  ///
  /// In zh, this message translates to:
  /// **'免稅商店'**
  String get text_695;

  /// No description provided for @text_696.
  ///
  /// In zh, this message translates to:
  /// **'貴賓室'**
  String get text_696;

  /// No description provided for @text_697.
  ///
  /// In zh, this message translates to:
  /// **'貨幣兌換'**
  String get text_697;

  /// No description provided for @text_698.
  ///
  /// In zh, this message translates to:
  /// **'行李寄存'**
  String get text_698;

  /// No description provided for @text_699.
  ///
  /// In zh, this message translates to:
  /// **'祈禱室'**
  String get text_699;

  /// No description provided for @text_700.
  ///
  /// In zh, this message translates to:
  /// **'育嬰室'**
  String get text_700;

  /// No description provided for @text_701.
  ///
  /// In zh, this message translates to:
  /// **'機場警察'**
  String get text_701;

  /// No description provided for @text_702.
  ///
  /// In zh, this message translates to:
  /// **'醫療中心'**
  String get text_702;

  /// No description provided for @text_703.
  ///
  /// In zh, this message translates to:
  /// **'遺失物協尋'**
  String get text_703;

  /// No description provided for @text_704.
  ///
  /// In zh, this message translates to:
  /// **'台北松山機場'**
  String get text_704;

  /// No description provided for @text_705.
  ///
  /// In zh, this message translates to:
  /// **'捷運文湖線'**
  String get text_705;

  /// No description provided for @text_706.
  ///
  /// In zh, this message translates to:
  /// **'松山機場站，直達市區'**
  String get text_706;

  /// No description provided for @text_707.
  ///
  /// In zh, this message translates to:
  /// **'多線公車可達'**
  String get text_707;

  /// No description provided for @text_708.
  ///
  /// In zh, this message translates to:
  /// **'排班服務'**
  String get text_708;

  /// No description provided for @text_709.
  ///
  /// In zh, this message translates to:
  /// **'機場外有站點'**
  String get text_709;

  /// No description provided for @text_710.
  ///
  /// In zh, this message translates to:
  /// **'便利商店'**
  String get text_710;

  /// No description provided for @text_711.
  ///
  /// In zh, this message translates to:
  /// **'觀景台'**
  String get text_711;

  /// No description provided for @text_712.
  ///
  /// In zh, this message translates to:
  /// **'機場服務台'**
  String get text_712;

  /// No description provided for @text_713.
  ///
  /// In zh, this message translates to:
  /// **'醫療協助'**
  String get text_713;

  /// No description provided for @text_714.
  ///
  /// In zh, this message translates to:
  /// **'警察局'**
  String get text_714;

  /// No description provided for @text_715.
  ///
  /// In zh, this message translates to:
  /// **'台中清泉崗機場'**
  String get text_715;

  /// No description provided for @text_716.
  ///
  /// In zh, this message translates to:
  /// **'多線公車可達市區'**
  String get text_716;

  /// No description provided for @text_717.
  ///
  /// In zh, this message translates to:
  /// **'機場內提供'**
  String get text_717;

  /// No description provided for @text_718.
  ///
  /// In zh, this message translates to:
  /// **'哺乳室'**
  String get text_718;

  /// No description provided for @text_719.
  ///
  /// In zh, this message translates to:
  /// **'服務中心'**
  String get text_719;

  /// No description provided for @text_720.
  ///
  /// In zh, this message translates to:
  /// **'醫療站'**
  String get text_720;

  /// No description provided for @text_721.
  ///
  /// In zh, this message translates to:
  /// **'警察隊'**
  String get text_721;

  /// No description provided for @text_722.
  ///
  /// In zh, this message translates to:
  /// **'高雄國際機場'**
  String get text_722;

  /// No description provided for @text_723.
  ///
  /// In zh, this message translates to:
  /// **'高雄捷運紅線'**
  String get text_723;

  /// No description provided for @text_724.
  ///
  /// In zh, this message translates to:
  /// **'直達機場站（R4）'**
  String get text_724;

  /// No description provided for @text_725.
  ///
  /// In zh, this message translates to:
  /// **'客運/計程車'**
  String get text_725;

  /// No description provided for @text_726.
  ///
  /// In zh, this message translates to:
  /// **'多線可達市區'**
  String get text_726;

  /// No description provided for @text_727.
  ///
  /// In zh, this message translates to:
  /// **'航站提供'**
  String get text_727;

  /// No description provided for @text_728.
  ///
  /// In zh, this message translates to:
  /// **'台南機場'**
  String get text_728;

  /// No description provided for @text_729.
  ///
  /// In zh, this message translates to:
  /// **'可達台南市區'**
  String get text_729;

  /// No description provided for @text_730.
  ///
  /// In zh, this message translates to:
  /// **'機場外可搭乘'**
  String get text_730;

  /// No description provided for @text_731.
  ///
  /// In zh, this message translates to:
  /// **'花蓮機場'**
  String get text_731;

  /// No description provided for @text_732.
  ///
  /// In zh, this message translates to:
  /// **'可達花蓮市'**
  String get text_732;

  /// No description provided for @text_733.
  ///
  /// In zh, this message translates to:
  /// **'台東機場'**
  String get text_733;

  /// No description provided for @text_734.
  ///
  /// In zh, this message translates to:
  /// **'可達台東市'**
  String get text_734;

  /// No description provided for @text_735.
  ///
  /// In zh, this message translates to:
  /// **'機場外服務'**
  String get text_735;

  /// No description provided for @text_736.
  ///
  /// In zh, this message translates to:
  /// **'嘉義機場'**
  String get text_736;

  /// No description provided for @text_737.
  ///
  /// In zh, this message translates to:
  /// **'可達嘉義市區 / 火車站'**
  String get text_737;

  /// No description provided for @text_738.
  ///
  /// In zh, this message translates to:
  /// **'金門機場'**
  String get text_738;

  /// No description provided for @text_739.
  ///
  /// In zh, this message translates to:
  /// **'鄉內路線可達'**
  String get text_739;

  /// No description provided for @text_740.
  ///
  /// In zh, this message translates to:
  /// **'澎湖馬公機場'**
  String get text_740;

  /// No description provided for @text_741.
  ///
  /// In zh, this message translates to:
  /// **'連接澎湖本島各地'**
  String get text_741;

  /// No description provided for @text_742.
  ///
  /// In zh, this message translates to:
  /// **'北竿機場'**
  String get text_742;

  /// No description provided for @text_743.
  ///
  /// In zh, this message translates to:
  /// **'機場外可搭'**
  String get text_743;

  /// No description provided for @text_744.
  ///
  /// In zh, this message translates to:
  /// **'南竿機場'**
  String get text_744;

  /// No description provided for @text_745.
  ///
  /// In zh, this message translates to:
  /// **'蘭嶼機場'**
  String get text_745;

  /// No description provided for @text_746.
  ///
  /// In zh, this message translates to:
  /// **'綠島機場'**
  String get text_746;

  /// No description provided for @text_747.
  ///
  /// In zh, this message translates to:
  /// **'機場資訊'**
  String get text_747;

  /// No description provided for @text_748.
  ///
  /// In zh, this message translates to:
  /// **'入境航班'**
  String get text_748;

  /// No description provided for @text_749.
  ///
  /// In zh, this message translates to:
  /// **'出境航班'**
  String get text_749;

  /// No description provided for @text_750.
  ///
  /// In zh, this message translates to:
  /// **'航班查詢'**
  String get text_750;

  /// No description provided for @text_751.
  ///
  /// In zh, this message translates to:
  /// **'機場交通'**
  String get text_751;

  /// No description provided for @text_752.
  ///
  /// In zh, this message translates to:
  /// **'特許商店'**
  String get text_752;

  /// No description provided for @text_753.
  ///
  /// In zh, this message translates to:
  /// **'餐飲美食'**
  String get text_753;

  /// No description provided for @text_754.
  ///
  /// In zh, this message translates to:
  /// **'電子登機牌'**
  String get text_754;

  /// No description provided for @text_755.
  ///
  /// In zh, this message translates to:
  /// **'安檢安保'**
  String get text_755;

  /// No description provided for @text_756.
  ///
  /// In zh, this message translates to:
  /// **'高雄機場'**
  String get text_756;

  /// No description provided for @text_757.
  ///
  /// In zh, this message translates to:
  /// **'桃園機場'**
  String get text_757;

  /// No description provided for @text_758.
  ///
  /// In zh, this message translates to:
  /// **'澎湖機場'**
  String get text_758;

  /// No description provided for @text_759.
  ///
  /// In zh, this message translates to:
  /// **'臺中機場'**
  String get text_759;

  /// No description provided for @text_760.
  ///
  /// In zh, this message translates to:
  /// **'臺南機場'**
  String get text_760;

  /// No description provided for @text_761.
  ///
  /// In zh, this message translates to:
  /// **'臺東機場'**
  String get text_761;

  /// No description provided for @text_762.
  ///
  /// In zh, this message translates to:
  /// **'航班資訊'**
  String get text_762;

  /// No description provided for @text_763.
  ///
  /// In zh, this message translates to:
  /// **'抵達航班'**
  String get text_763;

  /// No description provided for @text_764.
  ///
  /// In zh, this message translates to:
  /// **'出發航班'**
  String get text_764;

  /// No description provided for @text_765.
  ///
  /// In zh, this message translates to:
  /// **'搜尋航班'**
  String get text_765;

  /// No description provided for @text_766.
  ///
  /// In zh, this message translates to:
  /// **'航班狀態'**
  String get text_766;

  /// No description provided for @text_767.
  ///
  /// In zh, this message translates to:
  /// **'交通資訊'**
  String get text_767;

  /// No description provided for @text_768.
  ///
  /// In zh, this message translates to:
  /// **'購物餐飲'**
  String get text_768;

  /// No description provided for @text_769.
  ///
  /// In zh, this message translates to:
  /// **'服務設施'**
  String get text_769;

  /// No description provided for @text_770.
  ///
  /// In zh, this message translates to:
  /// **'緊急資訊'**
  String get text_770;

  /// No description provided for @text_771.
  ///
  /// In zh, this message translates to:
  /// **'航班搜尋'**
  String get text_771;

  /// No description provided for @text_772.
  ///
  /// In zh, this message translates to:
  /// **'輸入航班號碼，例如：CI123'**
  String get text_772;

  /// No description provided for @text_773.
  ///
  /// In zh, this message translates to:
  /// **'查詢'**
  String get text_773;

  /// No description provided for @text_774.
  ///
  /// In zh, this message translates to:
  /// **'搜尋航班資訊'**
  String get text_774;

  /// No description provided for @text_775.
  ///
  /// In zh, this message translates to:
  /// **'輸入航班號碼查詢即時航班狀態'**
  String get text_775;

  /// No description provided for @text_776.
  ///
  /// In zh, this message translates to:
  /// **'搜尋航班中...'**
  String get text_776;

  /// No description provided for @text_777.
  ///
  /// In zh, this message translates to:
  /// **'搜尋失敗'**
  String get text_777;

  /// No description provided for @text_778.
  ///
  /// In zh, this message translates to:
  /// **'未找到航班'**
  String get text_778;

  /// No description provided for @text_779.
  ///
  /// In zh, this message translates to:
  /// **'請檢查航班號碼是否正確'**
  String get text_779;

  /// No description provided for @text_780.
  ///
  /// In zh, this message translates to:
  /// **'暫無航班資訊'**
  String get text_780;

  /// No description provided for @text_781.
  ///
  /// In zh, this message translates to:
  /// **'貨機'**
  String get text_781;

  /// No description provided for @text_782.
  ///
  /// In zh, this message translates to:
  /// **'客機'**
  String get text_782;

  /// No description provided for @text_783.
  ///
  /// In zh, this message translates to:
  /// **'計劃'**
  String get text_783;

  /// No description provided for @text_784.
  ///
  /// In zh, this message translates to:
  /// **'實際'**
  String get text_784;

  /// No description provided for @text_785.
  ///
  /// In zh, this message translates to:
  /// **'航廈'**
  String get text_785;

  /// No description provided for @text_786.
  ///
  /// In zh, this message translates to:
  /// **'行李'**
  String get text_786;

  /// No description provided for @text_787.
  ///
  /// In zh, this message translates to:
  /// **'登機門'**
  String get text_787;

  /// No description provided for @text_788.
  ///
  /// In zh, this message translates to:
  /// **'延誤'**
  String get text_788;

  /// No description provided for @text_789.
  ///
  /// In zh, this message translates to:
  /// **'準時'**
  String get text_789;

  /// No description provided for @text_790.
  ///
  /// In zh, this message translates to:
  /// **'行李轉盤'**
  String get text_790;

  /// No description provided for @text_791.
  ///
  /// In zh, this message translates to:
  /// **'報到櫃台'**
  String get text_791;

  /// No description provided for @text_792.
  ///
  /// In zh, this message translates to:
  /// **'最後更新'**
  String get text_792;

  /// No description provided for @text_793.
  ///
  /// In zh, this message translates to:
  /// **'正在查詢航班資訊...'**
  String get text_793;

  /// No description provided for @text_794.
  ///
  /// In zh, this message translates to:
  /// **'未找到相關航班資訊'**
  String get text_794;

  /// No description provided for @text_795.
  ///
  /// In zh, this message translates to:
  /// **'重試查詢'**
  String get text_795;

  /// No description provided for @text_796.
  ///
  /// In zh, this message translates to:
  /// **'到站提醒'**
  String get text_796;

  /// No description provided for @text_797.
  ///
  /// In zh, this message translates to:
  /// **'到站提醒通知'**
  String get text_797;

  /// No description provided for @text_798.
  ///
  /// In zh, this message translates to:
  /// **'已停止所有背景任務'**
  String get text_798;

  /// No description provided for @text_799.
  ///
  /// In zh, this message translates to:
  /// **'到站提醒測試'**
  String get text_799;

  /// No description provided for @text_800.
  ///
  /// In zh, this message translates to:
  /// **'【測試類型】測試路線 即將抵達 測試站牌！'**
  String get text_800;

  /// No description provided for @text_801.
  ///
  /// In zh, this message translates to:
  /// **'測試通知已觸發'**
  String get text_801;

  /// No description provided for @text_802.
  ///
  /// In zh, this message translates to:
  /// **'當前分鐘數為奇數，未觸發通知'**
  String get text_802;

  /// No description provided for @text_803.
  ///
  /// In zh, this message translates to:
  /// **'通知發送失敗'**
  String get text_803;

  /// No description provided for @text_804.
  ///
  /// In zh, this message translates to:
  /// **'舊社站'**
  String get text_804;

  /// No description provided for @text_805.
  ///
  /// In zh, this message translates to:
  /// **'松竹站'**
  String get text_805;

  /// No description provided for @text_806.
  ///
  /// In zh, this message translates to:
  /// **'四維國小站'**
  String get text_806;

  /// No description provided for @text_807.
  ///
  /// In zh, this message translates to:
  /// **'文心崇德站'**
  String get text_807;

  /// No description provided for @text_808.
  ///
  /// In zh, this message translates to:
  /// **'文心中清站'**
  String get text_808;

  /// No description provided for @text_809.
  ///
  /// In zh, this message translates to:
  /// **'文華高中站'**
  String get text_809;

  /// No description provided for @text_810.
  ///
  /// In zh, this message translates to:
  /// **'文心櫻花站'**
  String get text_810;

  /// No description provided for @text_811.
  ///
  /// In zh, this message translates to:
  /// **'水安宮站'**
  String get text_811;

  /// No description provided for @text_812.
  ///
  /// In zh, this message translates to:
  /// **'文心森林公園站'**
  String get text_812;

  /// No description provided for @text_813.
  ///
  /// In zh, this message translates to:
  /// **'南屯站'**
  String get text_813;

  /// No description provided for @text_814.
  ///
  /// In zh, this message translates to:
  /// **'豐樂公園站'**
  String get text_814;

  /// No description provided for @text_815.
  ///
  /// In zh, this message translates to:
  /// **'大慶站'**
  String get text_815;

  /// No description provided for @text_816.
  ///
  /// In zh, this message translates to:
  /// **'九張犁站'**
  String get text_816;

  /// No description provided for @text_817.
  ///
  /// In zh, this message translates to:
  /// **'九德站'**
  String get text_817;

  /// No description provided for @text_818.
  ///
  /// In zh, this message translates to:
  /// **'烏日站'**
  String get text_818;

  /// No description provided for @text_819.
  ///
  /// In zh, this message translates to:
  /// **'高鐵台中站'**
  String get text_819;

  /// No description provided for @text_820.
  ///
  /// In zh, this message translates to:
  /// **'靜宜大學站 (B6)'**
  String get text_820;

  /// No description provided for @text_821.
  ///
  /// In zh, this message translates to:
  /// **'弘光科大站 (B7)'**
  String get text_821;

  /// No description provided for @text_822.
  ///
  /// In zh, this message translates to:
  /// **'東海別墅站 (B9)'**
  String get text_822;

  /// No description provided for @text_823.
  ///
  /// In zh, this message translates to:
  /// **'帝國製糖廠站 (B20)'**
  String get text_823;

  /// No description provided for @text_824.
  ///
  /// In zh, this message translates to:
  /// **'動態捷運路線圖'**
  String get text_824;

  /// No description provided for @text_825.
  ///
  /// In zh, this message translates to:
  /// **'未找到任何車站資訊'**
  String get text_825;

  /// No description provided for @text_826.
  ///
  /// In zh, this message translates to:
  /// **'火車查詢系統'**
  String get text_826;

  /// No description provided for @text_827.
  ///
  /// In zh, this message translates to:
  /// **'線路資訊'**
  String get text_827;

  /// No description provided for @text_828.
  ///
  /// In zh, this message translates to:
  /// **'沒有數據'**
  String get text_828;

  /// No description provided for @text_829.
  ///
  /// In zh, this message translates to:
  /// **'未知區間'**
  String get text_829;

  /// No description provided for @text_830.
  ///
  /// In zh, this message translates to:
  /// **'車次查詢'**
  String get text_830;

  /// No description provided for @text_831.
  ///
  /// In zh, this message translates to:
  /// **'輸入車次號碼查詢時刻表'**
  String get text_831;

  /// No description provided for @text_832.
  ///
  /// In zh, this message translates to:
  /// **'輸入車次號碼，例如：101'**
  String get text_832;

  /// No description provided for @text_833.
  ///
  /// In zh, this message translates to:
  /// **'請輸入車次號碼'**
  String get text_833;

  /// No description provided for @text_834.
  ///
  /// In zh, this message translates to:
  /// **'查無此車次資訊'**
  String get text_834;

  /// No description provided for @text_835.
  ///
  /// In zh, this message translates to:
  /// **'使用提示'**
  String get text_835;

  /// No description provided for @text_836.
  ///
  /// In zh, this message translates to:
  /// **'請輸入完整的車次號碼進行查詢'**
  String get text_836;

  /// No description provided for @text_837.
  ///
  /// In zh, this message translates to:
  /// **'松山車站'**
  String get text_837;

  /// No description provided for @text_838.
  ///
  /// In zh, this message translates to:
  /// **'中和車站'**
  String get text_838;

  /// No description provided for @text_839.
  ///
  /// In zh, this message translates to:
  /// **'新莊車站'**
  String get text_839;

  /// No description provided for @text_840.
  ///
  /// In zh, this message translates to:
  /// **'蘆洲車站'**
  String get text_840;

  /// No description provided for @text_841.
  ///
  /// In zh, this message translates to:
  /// **'鳳山車站'**
  String get text_841;

  /// No description provided for @text_842.
  ///
  /// In zh, this message translates to:
  /// **'新左營車站'**
  String get text_842;

  /// No description provided for @text_843.
  ///
  /// In zh, this message translates to:
  /// **'站站查詢'**
  String get text_843;

  /// No description provided for @text_844.
  ///
  /// In zh, this message translates to:
  /// **'選擇出發地、目的地與時間'**
  String get text_844;

  /// No description provided for @text_845.
  ///
  /// In zh, this message translates to:
  /// **'出發地'**
  String get text_845;

  /// No description provided for @text_846.
  ///
  /// In zh, this message translates to:
  /// **'目的地'**
  String get text_846;

  /// No description provided for @text_847.
  ///
  /// In zh, this message translates to:
  /// **'請選擇目的站'**
  String get text_847;

  /// No description provided for @text_848.
  ///
  /// In zh, this message translates to:
  /// **'請選擇出發地'**
  String get text_848;

  /// No description provided for @text_849.
  ///
  /// In zh, this message translates to:
  /// **'請選擇目的地'**
  String get text_849;

  /// No description provided for @text_850.
  ///
  /// In zh, this message translates to:
  /// **'可選擇出發時間，預設為最近班次'**
  String get text_850;

  /// No description provided for @text_851.
  ///
  /// In zh, this message translates to:
  /// **'車站查詢'**
  String get text_851;

  /// No description provided for @text_852.
  ///
  /// In zh, this message translates to:
  /// **'輸入車站名稱查詢列車時刻'**
  String get text_852;

  /// No description provided for @text_853.
  ///
  /// In zh, this message translates to:
  /// **'車站名稱'**
  String get text_853;

  /// No description provided for @text_854.
  ///
  /// In zh, this message translates to:
  /// **'查詢列車'**
  String get text_854;

  /// No description provided for @text_855.
  ///
  /// In zh, this message translates to:
  /// **'選擇車站後可設定查詢時間，預設為最近班次'**
  String get text_855;

  /// No description provided for @text_856.
  ///
  /// In zh, this message translates to:
  /// **'主頁'**
  String get text_856;

  /// No description provided for @text_857.
  ///
  /// In zh, this message translates to:
  /// **'特等站'**
  String get text_857;

  /// No description provided for @text_858.
  ///
  /// In zh, this message translates to:
  /// **'一等站'**
  String get text_858;

  /// No description provided for @text_859.
  ///
  /// In zh, this message translates to:
  /// **'二等站'**
  String get text_859;

  /// No description provided for @text_860.
  ///
  /// In zh, this message translates to:
  /// **'三等站'**
  String get text_860;

  /// No description provided for @text_861.
  ///
  /// In zh, this message translates to:
  /// **'簡易站'**
  String get text_861;

  /// No description provided for @text_862.
  ///
  /// In zh, this message translates to:
  /// **'招呼站'**
  String get text_862;

  /// No description provided for @text_863.
  ///
  /// In zh, this message translates to:
  /// **'未知等級'**
  String get text_863;

  /// No description provided for @text_864.
  ///
  /// In zh, this message translates to:
  /// **'暫無車站資訊'**
  String get text_864;

  /// No description provided for @text_865.
  ///
  /// In zh, this message translates to:
  /// **'無法取得此車站的詳細資訊'**
  String get text_865;

  /// No description provided for @text_866.
  ///
  /// In zh, this message translates to:
  /// **'車站地址'**
  String get text_866;

  /// No description provided for @text_867.
  ///
  /// In zh, this message translates to:
  /// **'未知地址'**
  String get text_867;

  /// No description provided for @text_868.
  ///
  /// In zh, this message translates to:
  /// **'車站等級'**
  String get text_868;

  /// No description provided for @text_869.
  ///
  /// In zh, this message translates to:
  /// **'車站電話'**
  String get text_869;

  /// No description provided for @text_870.
  ///
  /// In zh, this message translates to:
  /// **'未知電話'**
  String get text_870;

  /// No description provided for @text_871.
  ///
  /// In zh, this message translates to:
  /// **'車站ID'**
  String get text_871;

  /// No description provided for @text_872.
  ///
  /// In zh, this message translates to:
  /// **'未知ID'**
  String get text_872;

  /// No description provided for @text_873.
  ///
  /// In zh, this message translates to:
  /// **'無法載入地圖'**
  String get text_873;

  /// No description provided for @text_874.
  ///
  /// In zh, this message translates to:
  /// **'載入列車資訊中...'**
  String get text_874;

  /// No description provided for @text_875.
  ///
  /// In zh, this message translates to:
  /// **'加載失敗'**
  String get text_875;

  /// No description provided for @text_876.
  ///
  /// In zh, this message translates to:
  /// **'暫無列車資訊'**
  String get text_876;

  /// No description provided for @text_877.
  ///
  /// In zh, this message translates to:
  /// **'自強'**
  String get text_877;

  /// No description provided for @text_878.
  ///
  /// In zh, this message translates to:
  /// **'普悠瑪'**
  String get text_878;

  /// No description provided for @text_879.
  ///
  /// In zh, this message translates to:
  /// **'太魯閣'**
  String get text_879;

  /// No description provided for @text_880.
  ///
  /// In zh, this message translates to:
  /// **'快速'**
  String get text_880;

  /// No description provided for @text_881.
  ///
  /// In zh, this message translates to:
  /// **'準點'**
  String get text_881;

  /// No description provided for @text_882.
  ///
  /// In zh, this message translates to:
  /// **'莒光'**
  String get text_882;

  /// No description provided for @text_883.
  ///
  /// In zh, this message translates to:
  /// **'區間'**
  String get text_883;

  /// No description provided for @text_884.
  ///
  /// In zh, this message translates to:
  /// **'復興'**
  String get text_884;

  /// No description provided for @text_885.
  ///
  /// In zh, this message translates to:
  /// **'特快車'**
  String get text_885;

  /// No description provided for @text_886.
  ///
  /// In zh, this message translates to:
  /// **'快車'**
  String get text_886;

  /// No description provided for @text_887.
  ///
  /// In zh, this message translates to:
  /// **'車次'**
  String get text_887;

  /// No description provided for @text_888.
  ///
  /// In zh, this message translates to:
  /// **'發車'**
  String get text_888;

  /// No description provided for @text_889.
  ///
  /// In zh, this message translates to:
  /// **'車種'**
  String get text_889;

  /// No description provided for @text_890.
  ///
  /// In zh, this message translates to:
  /// **'狀態'**
  String get text_890;

  /// No description provided for @text_891.
  ///
  /// In zh, this message translates to:
  /// **'查詢車次詳情失敗'**
  String get text_891;

  /// No description provided for @text_892.
  ///
  /// In zh, this message translates to:
  /// **'直達'**
  String get text_892;

  /// No description provided for @text_893.
  ///
  /// In zh, this message translates to:
  /// **'轉乘時間較短，請留意'**
  String get text_893;

  /// No description provided for @text_894.
  ///
  /// In zh, this message translates to:
  /// **'查詢列車資訊中...'**
  String get text_894;

  /// No description provided for @text_895.
  ///
  /// In zh, this message translates to:
  /// **'請調整篩選條件後重新查詢'**
  String get text_895;

  /// No description provided for @text_896.
  ///
  /// In zh, this message translates to:
  /// **'新自強'**
  String get text_896;

  /// No description provided for @text_897.
  ///
  /// In zh, this message translates to:
  /// **'莒光號'**
  String get text_897;

  /// No description provided for @text_898.
  ///
  /// In zh, this message translates to:
  /// **'普快'**
  String get text_898;

  /// No description provided for @text_899.
  ///
  /// In zh, this message translates to:
  /// **'柴聯'**
  String get text_899;

  /// No description provided for @text_900.
  ///
  /// In zh, this message translates to:
  /// **'柴聯自強'**
  String get text_900;

  /// No description provided for @text_901.
  ///
  /// In zh, this message translates to:
  /// **'自強號'**
  String get text_901;

  /// No description provided for @text_902.
  ///
  /// In zh, this message translates to:
  /// **'淡水信義線'**
  String get text_902;

  /// No description provided for @text_903.
  ///
  /// In zh, this message translates to:
  /// **'松山新店線'**
  String get text_903;

  /// No description provided for @text_904.
  ///
  /// In zh, this message translates to:
  /// **'板南線'**
  String get text_904;

  /// No description provided for @text_905.
  ///
  /// In zh, this message translates to:
  /// **'中和新蘆線'**
  String get text_905;

  /// No description provided for @text_906.
  ///
  /// In zh, this message translates to:
  /// **'文湖線'**
  String get text_906;

  /// No description provided for @text_907.
  ///
  /// In zh, this message translates to:
  /// **'環狀線'**
  String get text_907;

  /// No description provided for @text_908.
  ///
  /// In zh, this message translates to:
  /// **'橘線'**
  String get text_908;

  /// No description provided for @text_909.
  ///
  /// In zh, this message translates to:
  /// **'烏日文心北屯線'**
  String get text_909;

  /// No description provided for @text_910.
  ///
  /// In zh, this message translates to:
  /// **'桃園機場捷運'**
  String get text_910;

  /// No description provided for @text_911.
  ///
  /// In zh, this message translates to:
  /// **'三鶯線'**
  String get text_911;

  /// No description provided for @text_912.
  ///
  /// In zh, this message translates to:
  /// **'無法開啟地圖連結：\$url'**
  String get text_912;

  /// No description provided for @text_913.
  ///
  /// In zh, this message translates to:
  /// **'找不到此公車路線'**
  String get text_913;

  /// No description provided for @text_914.
  ///
  /// In zh, this message translates to:
  /// **'請嘗試其他搜尋關鍵字'**
  String get text_914;

  /// No description provided for @text_915.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get text_915;

  /// No description provided for @text_916.
  ///
  /// In zh, this message translates to:
  /// **'定位服務未啟用'**
  String get text_916;

  /// No description provided for @text_917.
  ///
  /// In zh, this message translates to:
  /// **'定位權限被拒絕'**
  String get text_917;

  /// No description provided for @text_918.
  ///
  /// In zh, this message translates to:
  /// **'定位權限被永久拒絕'**
  String get text_918;

  /// No description provided for @text_919.
  ///
  /// In zh, this message translates to:
  /// **'無法取得城市'**
  String get text_919;

  /// No description provided for @text_920.
  ///
  /// In zh, this message translates to:
  /// **'選擇高鐵車站'**
  String get text_920;

  /// No description provided for @text_921.
  ///
  /// In zh, this message translates to:
  /// **'請選擇您要查詢的高鐵車站'**
  String get text_921;

  /// No description provided for @text_922.
  ///
  /// In zh, this message translates to:
  /// **'高鐵車站列表'**
  String get text_922;

  /// No description provided for @text_923.
  ///
  /// In zh, this message translates to:
  /// **'無法獲取位置'**
  String get text_923;

  /// No description provided for @text_924.
  ///
  /// In zh, this message translates to:
  /// **'新竹'**
  String get text_924;

  /// No description provided for @text_925.
  ///
  /// In zh, this message translates to:
  /// **'選擇車站'**
  String get text_925;

  /// No description provided for @text_926.
  ///
  /// In zh, this message translates to:
  /// **'類型'**
  String get text_926;

  /// No description provided for @text_927.
  ///
  /// In zh, this message translates to:
  /// **'請選擇類型'**
  String get text_927;

  /// No description provided for @text_928.
  ///
  /// In zh, this message translates to:
  /// **'座位號碼'**
  String get text_928;

  /// No description provided for @text_929.
  ///
  /// In zh, this message translates to:
  /// **'座位號碼最多 10 個字'**
  String get text_929;

  /// No description provided for @text_930.
  ///
  /// In zh, this message translates to:
  /// **'請選擇縣市及車站'**
  String get text_930;

  /// No description provided for @text_931.
  ///
  /// In zh, this message translates to:
  /// **'縣市'**
  String get text_931;

  /// No description provided for @text_932.
  ///
  /// In zh, this message translates to:
  /// **'暫無車站資料'**
  String get text_932;

  /// No description provided for @text_933.
  ///
  /// In zh, this message translates to:
  /// **'路況'**
  String get text_933;

  /// No description provided for @text_934.
  ///
  /// In zh, this message translates to:
  /// **'租車'**
  String get text_934;

  /// No description provided for @text_935.
  ///
  /// In zh, this message translates to:
  /// **'時速表'**
  String get text_935;

  /// No description provided for @text_936.
  ///
  /// In zh, this message translates to:
  /// **'臺中'**
  String get text_936;

  /// No description provided for @text_937.
  ///
  /// In zh, this message translates to:
  /// **'臺北'**
  String get text_937;

  /// No description provided for @text_938.
  ///
  /// In zh, this message translates to:
  /// **'臺南'**
  String get text_938;

  /// No description provided for @text_939.
  ///
  /// In zh, this message translates to:
  /// **'臺東'**
  String get text_939;

  /// No description provided for @text_940.
  ///
  /// In zh, this message translates to:
  /// **'市'**
  String get text_940;

  /// No description provided for @text_941.
  ///
  /// In zh, this message translates to:
  /// **'縣'**
  String get text_941;

  /// No description provided for @text_942.
  ///
  /// In zh, this message translates to:
  /// **'陰'**
  String get text_942;

  /// No description provided for @text_943.
  ///
  /// In zh, this message translates to:
  /// **'地震'**
  String get text_943;

  /// No description provided for @text_944.
  ///
  /// In zh, this message translates to:
  /// **'海嘯'**
  String get text_944;

  /// No description provided for @text_945.
  ///
  /// In zh, this message translates to:
  /// **'豪雨'**
  String get text_945;

  /// No description provided for @text_946.
  ///
  /// In zh, this message translates to:
  /// **'大雨'**
  String get text_946;

  /// No description provided for @text_947.
  ///
  /// In zh, this message translates to:
  /// **'強風'**
  String get text_947;

  /// No description provided for @text_948.
  ///
  /// In zh, this message translates to:
  /// **'低溫'**
  String get text_948;

  /// No description provided for @text_949.
  ///
  /// In zh, this message translates to:
  /// **'海嘯警報'**
  String get text_949;

  /// No description provided for @text_950.
  ///
  /// In zh, this message translates to:
  /// **'天氣警報'**
  String get text_950;

  /// No description provided for @text_951.
  ///
  /// In zh, this message translates to:
  /// **'地震時間解析錯誤'**
  String get text_951;

  /// No description provided for @text_952.
  ///
  /// In zh, this message translates to:
  /// **'目前無詳細說明。'**
  String get text_952;

  /// No description provided for @text_953.
  ///
  /// In zh, this message translates to:
  /// **'點擊查看完整警報資訊'**
  String get text_953;

  /// No description provided for @text_954.
  ///
  /// In zh, this message translates to:
  /// **'最低溫'**
  String get text_954;

  /// No description provided for @text_955.
  ///
  /// In zh, this message translates to:
  /// **'最高溫'**
  String get text_955;

  /// No description provided for @text_956.
  ///
  /// In zh, this message translates to:
  /// **'舒適度'**
  String get text_956;

  /// No description provided for @text_957.
  ///
  /// In zh, this message translates to:
  /// **'收藏路線'**
  String get text_957;

  /// No description provided for @text_958.
  ///
  /// In zh, this message translates to:
  /// **'收藏站牌'**
  String get text_958;

  /// No description provided for @text_959.
  ///
  /// In zh, this message translates to:
  /// **'規劃'**
  String get text_959;

  /// No description provided for @text_960.
  ///
  /// In zh, this message translates to:
  /// **'接駁車'**
  String get text_960;

  /// No description provided for @text_961.
  ///
  /// In zh, this message translates to:
  /// **'設定儲存失敗，請稍後再試。'**
  String get text_961;

  /// No description provided for @text_962.
  ///
  /// In zh, this message translates to:
  /// **'重新載入'**
  String get text_962;

  /// No description provided for @text_963.
  ///
  /// In zh, this message translates to:
  /// **'聯絡'**
  String get text_963;

  /// No description provided for @text_964.
  ///
  /// In zh, this message translates to:
  /// **'導航'**
  String get text_964;

  /// No description provided for @text_965.
  ///
  /// In zh, this message translates to:
  /// **'分享'**
  String get text_965;

  /// No description provided for @text_966.
  ///
  /// In zh, this message translates to:
  /// **'無法載入停車資訊，請稍後再試。'**
  String get text_966;

  /// No description provided for @taxiPageTitle.
  ///
  /// In zh, this message translates to:
  /// **'Uber 計程車'**
  String get taxiPageTitle;

  /// No description provided for @taxiEstimatePending.
  ///
  /// In zh, this message translates to:
  /// **'車資預估尚未開放；需先完成 Uber API 核准及安全的後端串接。你仍可前往 Uber App 填入行程。'**
  String get taxiEstimatePending;

  /// No description provided for @taxiUseCurrentLocation.
  ///
  /// In zh, this message translates to:
  /// **'使用目前位置作為上車地點'**
  String get taxiUseCurrentLocation;

  /// No description provided for @taxiPickupLocationReady.
  ///
  /// In zh, this message translates to:
  /// **'已取得目前位置'**
  String get taxiPickupLocationReady;

  /// No description provided for @taxiDestinationLabel.
  ///
  /// In zh, this message translates to:
  /// **'目的地'**
  String get taxiDestinationLabel;

  /// No description provided for @taxiDestinationHint.
  ///
  /// In zh, this message translates to:
  /// **'輸入地址或地標'**
  String get taxiDestinationHint;

  /// No description provided for @taxiOpenUber.
  ///
  /// In zh, this message translates to:
  /// **'在 Uber 中查看行程'**
  String get taxiOpenUber;

  /// No description provided for @taxiUberClientIdInfo.
  ///
  /// In zh, this message translates to:
  /// **'需在建置時設定 Uber Developer Client ID：--dart-define=UBER_CLIENT_ID=你的ClientID。Client ID 不是密鑰；請勿將 Access Token 或 Client Secret 放入 App。'**
  String get taxiUberClientIdInfo;

  /// No description provided for @taxiLocationServicesDisabled.
  ///
  /// In zh, this message translates to:
  /// **'請先開啟裝置定位服務。'**
  String get taxiLocationServicesDisabled;

  /// No description provided for @taxiLocationPermissionDenied.
  ///
  /// In zh, this message translates to:
  /// **'需要定位權限才能設定上車地點。'**
  String get taxiLocationPermissionDenied;

  /// No description provided for @taxiLocationPermissionDeniedForever.
  ///
  /// In zh, this message translates to:
  /// **'定位權限已永久拒絕，請至系統設定開啟。'**
  String get taxiLocationPermissionDeniedForever;

  /// No description provided for @taxiLocationUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'無法取得目前位置，請確認定位服務與權限後重試。'**
  String get taxiLocationUnavailable;

  /// No description provided for @taxiDestinationRequired.
  ///
  /// In zh, this message translates to:
  /// **'請輸入目的地。'**
  String get taxiDestinationRequired;

  /// No description provided for @taxiDestinationNotFound.
  ///
  /// In zh, this message translates to:
  /// **'找不到目的地，請確認地址或地標。'**
  String get taxiDestinationNotFound;

  /// No description provided for @taxiClientIdNotConfigured.
  ///
  /// In zh, this message translates to:
  /// **'尚未設定 Uber Developer Client ID，暫時無法開啟行程連結。'**
  String get taxiClientIdNotConfigured;

  /// No description provided for @taxiOpenUberFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法開啟 Uber 連結，請稍後再試。'**
  String get taxiOpenUberFailed;

  /// No description provided for @authLoginTitle.
  ///
  /// In zh, this message translates to:
  /// **'登入台灣通'**
  String get authLoginTitle;

  /// No description provided for @authLoginDescription.
  ///
  /// In zh, this message translates to:
  /// **'登入以同步你的帳戶資料；你也可以繼續以訪客身分使用 App。'**
  String get authLoginDescription;

  /// No description provided for @authRegisterTitle.
  ///
  /// In zh, this message translates to:
  /// **'建立帳戶'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterDescription.
  ///
  /// In zh, this message translates to:
  /// **'使用 Email 建立台灣通帳戶。'**
  String get authRegisterDescription;

  /// No description provided for @authForgotPassword.
  ///
  /// In zh, this message translates to:
  /// **'忘記密碼？'**
  String get authForgotPassword;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In zh, this message translates to:
  /// **'重設密碼'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordDescription.
  ///
  /// In zh, this message translates to:
  /// **'輸入帳戶 Email，我們會寄送重設密碼連結。'**
  String get authForgotPasswordDescription;

  /// No description provided for @authEmail.
  ///
  /// In zh, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In zh, this message translates to:
  /// **'密碼'**
  String get authPassword;

  /// No description provided for @authConfirmPassword.
  ///
  /// In zh, this message translates to:
  /// **'確認密碼'**
  String get authConfirmPassword;

  /// No description provided for @authLogin.
  ///
  /// In zh, this message translates to:
  /// **'登入'**
  String get authLogin;

  /// No description provided for @authRegister.
  ///
  /// In zh, this message translates to:
  /// **'註冊'**
  String get authRegister;

  /// No description provided for @authShowPassword.
  ///
  /// In zh, this message translates to:
  /// **'顯示密碼'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In zh, this message translates to:
  /// **'隱藏密碼'**
  String get authHidePassword;

  /// No description provided for @authLoading.
  ///
  /// In zh, this message translates to:
  /// **'處理中…'**
  String get authLoading;

  /// No description provided for @authNoAccount.
  ///
  /// In zh, this message translates to:
  /// **'還沒有帳戶？'**
  String get authNoAccount;

  /// No description provided for @authGoToRegister.
  ///
  /// In zh, this message translates to:
  /// **'立即註冊'**
  String get authGoToRegister;

  /// No description provided for @authHaveAccount.
  ///
  /// In zh, this message translates to:
  /// **'已經有帳戶？'**
  String get authHaveAccount;

  /// No description provided for @authBackToLogin.
  ///
  /// In zh, this message translates to:
  /// **'返回登入'**
  String get authBackToLogin;

  /// No description provided for @authValidationEmail.
  ///
  /// In zh, this message translates to:
  /// **'請輸入有效的 Email 地址。'**
  String get authValidationEmail;

  /// No description provided for @authValidationPasswordRequired.
  ///
  /// In zh, this message translates to:
  /// **'請輸入密碼。'**
  String get authValidationPasswordRequired;

  /// No description provided for @authValidationPasswordLength.
  ///
  /// In zh, this message translates to:
  /// **'密碼至少需要 6 個字元。'**
  String get authValidationPasswordLength;

  /// No description provided for @authValidationPasswordMismatch.
  ///
  /// In zh, this message translates to:
  /// **'兩次輸入的密碼不一致。'**
  String get authValidationPasswordMismatch;

  /// No description provided for @authSendResetEmail.
  ///
  /// In zh, this message translates to:
  /// **'寄送重設連結'**
  String get authSendResetEmail;

  /// No description provided for @authResetEmailSent.
  ///
  /// In zh, this message translates to:
  /// **'如果此 Email 已註冊，重設密碼信件將會寄出。請檢查收件匣。'**
  String get authResetEmailSent;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In zh, this message translates to:
  /// **'Email 格式不正確。'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In zh, this message translates to:
  /// **'此帳戶已停用，請聯絡支援人員。'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In zh, this message translates to:
  /// **'Email 或密碼不正確。'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In zh, this message translates to:
  /// **'此 Email 已註冊，請改為登入。'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In zh, this message translates to:
  /// **'密碼強度不足，請使用至少 6 個字元。'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorNotEnabled.
  ///
  /// In zh, this message translates to:
  /// **'目前尚未啟用此登入方式，請稍後再試。'**
  String get authErrorNotEnabled;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In zh, this message translates to:
  /// **'嘗試次數過多，請稍後再試。'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorNetwork.
  ///
  /// In zh, this message translates to:
  /// **'網路連線失敗，請檢查連線後重試。'**
  String get authErrorNetwork;

  /// No description provided for @authErrorUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'登入服務目前無法使用，請稍後再試。'**
  String get authErrorUnavailable;

  /// No description provided for @authErrorUnknown.
  ///
  /// In zh, this message translates to:
  /// **'無法完成要求，請稍後再試。'**
  String get authErrorUnknown;

  /// No description provided for @authErrorSignOut.
  ///
  /// In zh, this message translates to:
  /// **'登出失敗，請稍後再試。'**
  String get authErrorSignOut;

  /// No description provided for @authAccountSection.
  ///
  /// In zh, this message translates to:
  /// **'帳戶'**
  String get authAccountSection;

  /// No description provided for @authGuestAccount.
  ///
  /// In zh, this message translates to:
  /// **'訪客模式'**
  String get authGuestAccount;

  /// No description provided for @authGuestDescription.
  ///
  /// In zh, this message translates to:
  /// **'目前未登入，仍可使用台灣通的交通功能。'**
  String get authGuestDescription;

  /// No description provided for @authLoginOrRegister.
  ///
  /// In zh, this message translates to:
  /// **'登入或建立帳戶'**
  String get authLoginOrRegister;

  /// No description provided for @authSignOut.
  ///
  /// In zh, this message translates to:
  /// **'登出'**
  String get authSignOut;

  /// No description provided for @authEmailVerified.
  ///
  /// In zh, this message translates to:
  /// **'Email 已驗證'**
  String get authEmailVerified;

  /// No description provided for @authEmailNotVerified.
  ///
  /// In zh, this message translates to:
  /// **'Email 尚未驗證'**
  String get authEmailNotVerified;

  /// No description provided for @nearStopLoadError.
  ///
  /// In zh, this message translates to:
  /// **'錯誤：{error}'**
  String nearStopLoadError(String error);

  /// No description provided for @nearStopSaved.
  ///
  /// In zh, this message translates to:
  /// **'{stop}已儲存'**
  String nearStopSaved(String stop);

  /// No description provided for @nearStopAlreadySaved.
  ///
  /// In zh, this message translates to:
  /// **'{stop}已經儲存'**
  String nearStopAlreadySaved(String stop);

  /// No description provided for @nearStopLabel.
  ///
  /// In zh, this message translates to:
  /// **'{label}'**
  String nearStopLabel(String label);

  /// No description provided for @nearStopMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分鐘'**
  String nearStopMinutes(String minutes);

  /// No description provided for @nearStopSortAsc.
  ///
  /// In zh, this message translates to:
  /// **'從 1 到 10'**
  String get nearStopSortAsc;

  /// No description provided for @nearStopSortDesc.
  ///
  /// In zh, this message translates to:
  /// **'從 10 到 1'**
  String get nearStopSortDesc;

  /// No description provided for @nearStopTo.
  ///
  /// In zh, this message translates to:
  /// **'往 {destination}'**
  String nearStopTo(String destination);

  /// No description provided for @authErrorRecentLogin.
  ///
  /// In zh, this message translates to:
  /// **'為了安全，請輸入密碼確認身分後再試。'**
  String get authErrorRecentLogin;

  /// No description provided for @authErrorStorage.
  ///
  /// In zh, this message translates to:
  /// **'雲端資料處理失敗，請稍後再試。'**
  String get authErrorStorage;

  /// No description provided for @profileTitle.
  ///
  /// In zh, this message translates to:
  /// **'個人帳號'**
  String get profileTitle;

  /// No description provided for @profileViewProfile.
  ///
  /// In zh, this message translates to:
  /// **'檢視個人資料'**
  String get profileViewProfile;

  /// No description provided for @profileDisplayName.
  ///
  /// In zh, this message translates to:
  /// **'暱稱'**
  String get profileDisplayName;

  /// No description provided for @profileDisplayNameHint.
  ///
  /// In zh, this message translates to:
  /// **'請輸入暱稱'**
  String get profileDisplayNameHint;

  /// No description provided for @profileChangeAvatar.
  ///
  /// In zh, this message translates to:
  /// **'更換頭像'**
  String get profileChangeAvatar;

  /// No description provided for @profileEmail.
  ///
  /// In zh, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileCreatedAt.
  ///
  /// In zh, this message translates to:
  /// **'帳號建立時間'**
  String get profileCreatedAt;

  /// No description provided for @profileLastSignIn.
  ///
  /// In zh, this message translates to:
  /// **'最後登入時間'**
  String get profileLastSignIn;

  /// No description provided for @profileLoginMethod.
  ///
  /// In zh, this message translates to:
  /// **'登入方式'**
  String get profileLoginMethod;

  /// No description provided for @profileProviderPassword.
  ///
  /// In zh, this message translates to:
  /// **'Email / 密碼'**
  String get profileProviderPassword;

  /// No description provided for @profileProviderGoogle.
  ///
  /// In zh, this message translates to:
  /// **'Google'**
  String get profileProviderGoogle;

  /// No description provided for @profileProviderApple.
  ///
  /// In zh, this message translates to:
  /// **'Apple'**
  String get profileProviderApple;

  /// No description provided for @profileProviderOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get profileProviderOther;

  /// No description provided for @profileSave.
  ///
  /// In zh, this message translates to:
  /// **'儲存'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In zh, this message translates to:
  /// **'個人資料已更新'**
  String get profileSaved;

  /// No description provided for @profileUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get profileUnknown;

  /// No description provided for @profileSyncSection.
  ///
  /// In zh, this message translates to:
  /// **'跨裝置同步'**
  String get profileSyncSection;

  /// No description provided for @profileSyncNow.
  ///
  /// In zh, this message translates to:
  /// **'立即同步行程'**
  String get profileSyncNow;

  /// No description provided for @profileSyncing.
  ///
  /// In zh, this message translates to:
  /// **'同步中…'**
  String get profileSyncing;

  /// No description provided for @profileSyncFailed.
  ///
  /// In zh, this message translates to:
  /// **'同步失敗，請檢查網路後再試。'**
  String get profileSyncFailed;

  /// No description provided for @profileSyncNever.
  ///
  /// In zh, this message translates to:
  /// **'尚未同步'**
  String get profileSyncNever;

  /// No description provided for @profileLastSynced.
  ///
  /// In zh, this message translates to:
  /// **'上次同步：{time}'**
  String profileLastSynced(String time);

  /// No description provided for @profileSyncResult.
  ///
  /// In zh, this message translates to:
  /// **'上傳 {up} 筆、下載 {down} 筆'**
  String profileSyncResult(String up, String down);

  /// No description provided for @profileDeleteAccount.
  ///
  /// In zh, this message translates to:
  /// **'刪除帳號'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'確定要刪除帳號？'**
  String get profileDeleteTitle;

  /// No description provided for @profileDeleteBody.
  ///
  /// In zh, this message translates to:
  /// **'帳號、頭像與雲端同步的行程將被永久刪除，無法復原。本機資料不受影響。'**
  String get profileDeleteBody;

  /// No description provided for @profileDeletePassword.
  ///
  /// In zh, this message translates to:
  /// **'請輸入密碼以確認'**
  String get profileDeletePassword;

  /// No description provided for @profileDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'永久刪除'**
  String get profileDeleteConfirm;

  /// No description provided for @profileCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get profileCancel;

  /// No description provided for @profileDeleted.
  ///
  /// In zh, this message translates to:
  /// **'帳號已刪除'**
  String get profileDeleted;

  /// No description provided for @airport_name_TPE.
  ///
  /// In zh, this message translates to:
  /// **'桃園國際機場'**
  String get airport_name_TPE;

  /// No description provided for @airport_name_TSA.
  ///
  /// In zh, this message translates to:
  /// **'台北松山機場'**
  String get airport_name_TSA;

  /// No description provided for @airport_name_RMQ.
  ///
  /// In zh, this message translates to:
  /// **'台中清泉崗機場'**
  String get airport_name_RMQ;

  /// No description provided for @airport_name_KHH.
  ///
  /// In zh, this message translates to:
  /// **'高雄國際機場'**
  String get airport_name_KHH;

  /// No description provided for @airport_name_TNN.
  ///
  /// In zh, this message translates to:
  /// **'台南機場'**
  String get airport_name_TNN;

  /// No description provided for @airport_name_HUN.
  ///
  /// In zh, this message translates to:
  /// **'花蓮機場'**
  String get airport_name_HUN;

  /// No description provided for @airport_name_TTT.
  ///
  /// In zh, this message translates to:
  /// **'台東機場'**
  String get airport_name_TTT;

  /// No description provided for @airport_name_CYI.
  ///
  /// In zh, this message translates to:
  /// **'嘉義機場'**
  String get airport_name_CYI;

  /// No description provided for @airport_name_KNH.
  ///
  /// In zh, this message translates to:
  /// **'金門機場'**
  String get airport_name_KNH;

  /// No description provided for @airport_name_MZG.
  ///
  /// In zh, this message translates to:
  /// **'澎湖馬公機場'**
  String get airport_name_MZG;

  /// No description provided for @airport_name_MFK.
  ///
  /// In zh, this message translates to:
  /// **'北竿機場'**
  String get airport_name_MFK;

  /// No description provided for @airport_name_LZN.
  ///
  /// In zh, this message translates to:
  /// **'南竿機場'**
  String get airport_name_LZN;

  /// No description provided for @airport_name_KYD.
  ///
  /// In zh, this message translates to:
  /// **'蘭嶼機場'**
  String get airport_name_KYD;

  /// No description provided for @airport_name_GNI.
  ///
  /// In zh, this message translates to:
  /// **'綠島機場'**
  String get airport_name_GNI;

  /// No description provided for @airport_transport_airport_mrt.
  ///
  /// In zh, this message translates to:
  /// **'機場捷運'**
  String get airport_transport_airport_mrt;

  /// No description provided for @airport_transport_direct_taipei.
  ///
  /// In zh, this message translates to:
  /// **'直達台北車站，約35分鐘'**
  String get airport_transport_direct_taipei;

  /// No description provided for @airport_transport_intercity_bus.
  ///
  /// In zh, this message translates to:
  /// **'客運巴士'**
  String get airport_transport_intercity_bus;

  /// No description provided for @airport_transport_multiple_routes.
  ///
  /// In zh, this message translates to:
  /// **'多條路線通往全台各地'**
  String get airport_transport_multiple_routes;

  /// No description provided for @airport_transport_taxi.
  ///
  /// In zh, this message translates to:
  /// **'計程車'**
  String get airport_transport_taxi;

  /// No description provided for @airport_transport_taxi_24h.
  ///
  /// In zh, this message translates to:
  /// **'24小時排班服務'**
  String get airport_transport_taxi_24h;

  /// No description provided for @airport_transport_car_rental.
  ///
  /// In zh, this message translates to:
  /// **'租車服務'**
  String get airport_transport_car_rental;

  /// No description provided for @airport_transport_major_rental.
  ///
  /// In zh, this message translates to:
  /// **'各大租車公司進駐'**
  String get airport_transport_major_rental;

  /// No description provided for @airport_service_duty_free.
  ///
  /// In zh, this message translates to:
  /// **'免稅商店'**
  String get airport_service_duty_free;

  /// No description provided for @airport_service_lounge.
  ///
  /// In zh, this message translates to:
  /// **'貴賓室'**
  String get airport_service_lounge;

  /// No description provided for @airport_service_dining.
  ///
  /// In zh, this message translates to:
  /// **'餐飲服務'**
  String get airport_service_dining;

  /// No description provided for @airport_service_wifi.
  ///
  /// In zh, this message translates to:
  /// **'免費WiFi'**
  String get airport_service_wifi;

  /// No description provided for @airport_service_currency_exchange.
  ///
  /// In zh, this message translates to:
  /// **'貨幣兌換'**
  String get airport_service_currency_exchange;

  /// No description provided for @airport_service_luggage_storage.
  ///
  /// In zh, this message translates to:
  /// **'行李寄存'**
  String get airport_service_luggage_storage;

  /// No description provided for @airport_service_prayer_room.
  ///
  /// In zh, this message translates to:
  /// **'祈禱室'**
  String get airport_service_prayer_room;

  /// No description provided for @airport_service_nursery.
  ///
  /// In zh, this message translates to:
  /// **'育嬰室'**
  String get airport_service_nursery;

  /// No description provided for @airport_service_convenience_store.
  ///
  /// In zh, this message translates to:
  /// **'便利商店'**
  String get airport_service_convenience_store;

  /// No description provided for @airport_service_observation_deck.
  ///
  /// In zh, this message translates to:
  /// **'觀景台'**
  String get airport_service_observation_deck;

  /// No description provided for @airport_service_nursing_room.
  ///
  /// In zh, this message translates to:
  /// **'哺乳室'**
  String get airport_service_nursing_room;

  /// No description provided for @airport_emergency_airport_police.
  ///
  /// In zh, this message translates to:
  /// **'機場警察'**
  String get airport_emergency_airport_police;

  /// No description provided for @airport_emergency_medical_center.
  ///
  /// In zh, this message translates to:
  /// **'醫療中心'**
  String get airport_emergency_medical_center;

  /// No description provided for @airport_emergency_lost_and_found.
  ///
  /// In zh, this message translates to:
  /// **'遺失物協尋'**
  String get airport_emergency_lost_and_found;

  /// No description provided for @airport_emergency_info_desk.
  ///
  /// In zh, this message translates to:
  /// **'機場服務台'**
  String get airport_emergency_info_desk;

  /// No description provided for @airport_emergency_medical_assistance.
  ///
  /// In zh, this message translates to:
  /// **'醫療協助'**
  String get airport_emergency_medical_assistance;

  /// No description provided for @airport_emergency_police_station.
  ///
  /// In zh, this message translates to:
  /// **'警察局'**
  String get airport_emergency_police_station;

  /// No description provided for @airport_emergency_service_center.
  ///
  /// In zh, this message translates to:
  /// **'服務中心'**
  String get airport_emergency_service_center;

  /// No description provided for @airport_emergency_medical_station.
  ///
  /// In zh, this message translates to:
  /// **'醫療站'**
  String get airport_emergency_medical_station;

  /// No description provided for @airport_for_emergencies_call.
  ///
  /// In zh, this message translates to:
  /// **'緊急情況請撥打：119'**
  String get airport_for_emergencies_call;

  /// No description provided for @airport_info_desk.
  ///
  /// In zh, this message translates to:
  /// **'機場服務台：{phone}'**
  String airport_info_desk(String phone);

  /// No description provided for @airport_overview_title.
  ///
  /// In zh, this message translates to:
  /// **'{name}概況'**
  String airport_overview_title(String name);

  /// No description provided for @airport_overview_content.
  ///
  /// In zh, this message translates to:
  /// **'• IATA代碼：{iataCode}\n• 總面積：{area}公頃\n• 航廈數：{terminals}座\n• 年旅客量：約{passengers}人次\n• 24小時服務電話：{phone}'**
  String airport_overview_content(String iataCode, String area, int terminals,
      String passengers, String phone);

  /// No description provided for @airport_emergency_info.
  ///
  /// In zh, this message translates to:
  /// **'緊急情況請撥打：119\n機場服務台：{phone}'**
  String airport_emergency_info(String phone);

  /// No description provided for @airport_load_failed.
  ///
  /// In zh, this message translates to:
  /// **'載入機場資料失敗'**
  String get airport_load_failed;

  /// No description provided for @airport_retry.
  ///
  /// In zh, this message translates to:
  /// **'重試'**
  String get airport_retry;

  /// No description provided for @airport_no_data.
  ///
  /// In zh, this message translates to:
  /// **'無機場資料'**
  String get airport_no_data;

  /// No description provided for @authVerificationSent.
  ///
  /// In zh, this message translates to:
  /// **'帳號建立成功，驗證信已寄出，請前往電子信箱完成驗證。'**
  String get authVerificationSent;

  /// No description provided for @authVerificationSendFailed.
  ///
  /// In zh, this message translates to:
  /// **'帳號已建立，但驗證信寄送失敗。請稍後重新寄送驗證信。'**
  String get authVerificationSendFailed;

  /// No description provided for @profileEmailVerified.
  ///
  /// In zh, this message translates to:
  /// **'電子郵件已驗證'**
  String get profileEmailVerified;

  /// No description provided for @profileEmailNotVerified.
  ///
  /// In zh, this message translates to:
  /// **'電子郵件尚未驗證'**
  String get profileEmailNotVerified;

  /// No description provided for @profileSendVerification.
  ///
  /// In zh, this message translates to:
  /// **'重新寄送驗證信'**
  String get profileSendVerification;

  /// No description provided for @profileRefreshVerification.
  ///
  /// In zh, this message translates to:
  /// **'重新檢查驗證狀態'**
  String get profileRefreshVerification;

  /// No description provided for @profileVerificationSent.
  ///
  /// In zh, this message translates to:
  /// **'驗證信已送出，請檢查電子郵件'**
  String get profileVerificationSent;

  /// No description provided for @profileVerificationSendFailed.
  ///
  /// In zh, this message translates to:
  /// **'驗證信寄送失敗，請稍後再試'**
  String get profileVerificationSendFailed;

  /// No description provided for @profileVerificationRefreshFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法更新驗證狀態，請稍後再試'**
  String get profileVerificationRefreshFailed;

  /// EV 充電接口數量
  ///
  /// In zh, this message translates to:
  /// **'{count} 個接口'**
  String evConnectorCount(int count);

  /// EV 充電點 ID
  ///
  /// In zh, this message translates to:
  /// **'充電點 ID: {id}'**
  String evChargingPointId(String id);

  /// No description provided for @traMainStation.
  ///
  /// In zh, this message translates to:
  /// **'TRA MAIN STATION'**
  String get traMainStation;

  /// No description provided for @departureBoard.
  ///
  /// In zh, this message translates to:
  /// **'現場發車看板'**
  String get departureBoard;

  /// No description provided for @liveSync.
  ///
  /// In zh, this message translates to:
  /// **'即時同步'**
  String get liveSync;

  /// No description provided for @northboundTrains.
  ///
  /// In zh, this message translates to:
  /// **'北上列車 ({count})'**
  String northboundTrains(int count);

  /// No description provided for @southboundTrains.
  ///
  /// In zh, this message translates to:
  /// **'南下列車 ({count})'**
  String southboundTrains(int count);

  /// No description provided for @noNorthboundTrains.
  ///
  /// In zh, this message translates to:
  /// **'目前無北上列車'**
  String get noNorthboundTrains;

  /// No description provided for @noSouthboundTrains.
  ///
  /// In zh, this message translates to:
  /// **'目前無南下列車'**
  String get noSouthboundTrains;

  /// No description provided for @invalidTrainNo.
  ///
  /// In zh, this message translates to:
  /// **'車次號碼無效：{trainNo}'**
  String invalidTrainNo(String trainNo);

  /// No description provided for @toStation.
  ///
  /// In zh, this message translates to:
  /// **'往 {station}'**
  String toStation(String station);

  /// No description provided for @onTime.
  ///
  /// In zh, this message translates to:
  /// **'準點 ON TIME'**
  String get onTime;

  /// No description provided for @delayMinutes.
  ///
  /// In zh, this message translates to:
  /// **'延遲 {minutes} 分'**
  String delayMinutes(int minutes);

  /// No description provided for @transitAlertCenterTitle.
  ///
  /// In zh, this message translates to:
  /// **'交通公告中心'**
  String get transitAlertCenterTitle;

  /// No description provided for @transitAlertRefreshTooltip.
  ///
  /// In zh, this message translates to:
  /// **'重新整理公告'**
  String get transitAlertRefreshTooltip;

  /// No description provided for @transitAlertViewAll.
  ///
  /// In zh, this message translates to:
  /// **'查看全部'**
  String get transitAlertViewAll;

  /// No description provided for @transitAlertNoNew.
  ///
  /// In zh, this message translates to:
  /// **'目前無新公告'**
  String get transitAlertNoNew;

  /// No description provided for @transitAlertCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 則最新公告'**
  String transitAlertCount(int count);

  /// No description provided for @transitAlertCountSuffix.
  ///
  /// In zh, this message translates to:
  /// **'{count} 則'**
  String transitAlertCountSuffix(int count);

  /// No description provided for @transitAlertLoading.
  ///
  /// In zh, this message translates to:
  /// **'載入公告中...'**
  String get transitAlertLoading;

  /// No description provided for @transitAlertEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'暫無公告'**
  String get transitAlertEmptyTitle;

  /// No description provided for @transitAlertEmptyMessage.
  ///
  /// In zh, this message translates to:
  /// **'目前沒有交通公告'**
  String get transitAlertEmptyMessage;

  /// No description provided for @transitAlertPartialSourceError.
  ///
  /// In zh, this message translates to:
  /// **'部分公告來源暫時無法取得，將保留可用資料'**
  String get transitAlertPartialSourceError;

  /// No description provided for @transitAlertLastUpdated.
  ///
  /// In zh, this message translates to:
  /// **'資料更新 {time}'**
  String transitAlertLastUpdated(String time);

  /// No description provided for @transitAlertAllTitle.
  ///
  /// In zh, this message translates to:
  /// **'全部交通公告'**
  String get transitAlertAllTitle;

  /// No description provided for @transitAlertDetailImpact.
  ///
  /// In zh, this message translates to:
  /// **'影響範圍'**
  String get transitAlertDetailImpact;

  /// No description provided for @transitAlertDetailLocation.
  ///
  /// In zh, this message translates to:
  /// **'地點'**
  String get transitAlertDetailLocation;

  /// No description provided for @transitAlertDetailSource.
  ///
  /// In zh, this message translates to:
  /// **'來源'**
  String get transitAlertDetailSource;

  /// No description provided for @transitAlertDetailPublishedAt.
  ///
  /// In zh, this message translates to:
  /// **'發布時間'**
  String get transitAlertDetailPublishedAt;

  /// No description provided for @transitAlertDetailUpdatedAt.
  ///
  /// In zh, this message translates to:
  /// **'最後更新'**
  String get transitAlertDetailUpdatedAt;

  /// No description provided for @transitAlertViewOriginal.
  ///
  /// In zh, this message translates to:
  /// **'查看原始公告'**
  String get transitAlertViewOriginal;

  /// No description provided for @transitAlertClose.
  ///
  /// In zh, this message translates to:
  /// **'關閉'**
  String get transitAlertClose;

  /// No description provided for @transitAlertOpenLinkFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法開啟原始公告連結'**
  String get transitAlertOpenLinkFailed;

  /// No description provided for @transitAlertUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get transitAlertUnknown;

  /// No description provided for @transitAlertNotProvided.
  ///
  /// In zh, this message translates to:
  /// **'未提供'**
  String get transitAlertNotProvided;

  /// No description provided for @transitAlertFilterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get transitAlertFilterAll;

  /// No description provided for @transportBus.
  ///
  /// In zh, this message translates to:
  /// **'公車'**
  String get transportBus;

  /// No description provided for @transportMetro.
  ///
  /// In zh, this message translates to:
  /// **'捷運'**
  String get transportMetro;

  /// No description provided for @transportTra.
  ///
  /// In zh, this message translates to:
  /// **'台鐵'**
  String get transportTra;

  /// No description provided for @transportThsr.
  ///
  /// In zh, this message translates to:
  /// **'高鐵'**
  String get transportThsr;

  /// No description provided for @transportAviation.
  ///
  /// In zh, this message translates to:
  /// **'航空'**
  String get transportAviation;

  /// No description provided for @transportYoubike.
  ///
  /// In zh, this message translates to:
  /// **'YouBike'**
  String get transportYoubike;

  /// No description provided for @transportOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get transportOther;

  /// No description provided for @alertTypeServiceDisruption.
  ///
  /// In zh, this message translates to:
  /// **'營運異常'**
  String get alertTypeServiceDisruption;

  /// No description provided for @alertTypeRouteDetour.
  ///
  /// In zh, this message translates to:
  /// **'路線改道'**
  String get alertTypeRouteDetour;

  /// No description provided for @alertTypeSuspension.
  ///
  /// In zh, this message translates to:
  /// **'停駛或停運'**
  String get alertTypeSuspension;

  /// No description provided for @alertTypeDelay.
  ///
  /// In zh, this message translates to:
  /// **'延誤'**
  String get alertTypeDelay;

  /// No description provided for @alertTypeScheduleChange.
  ///
  /// In zh, this message translates to:
  /// **'班次異動'**
  String get alertTypeScheduleChange;

  /// No description provided for @alertTypeStationNotice.
  ///
  /// In zh, this message translates to:
  /// **'車站公告'**
  String get alertTypeStationNotice;

  /// No description provided for @alertTypeFacilityNotice.
  ///
  /// In zh, this message translates to:
  /// **'設施異常'**
  String get alertTypeFacilityNotice;

  /// No description provided for @alertTypeWeatherImpact.
  ///
  /// In zh, this message translates to:
  /// **'天候影響'**
  String get alertTypeWeatherImpact;

  /// No description provided for @alertTypeGeneralNotice.
  ///
  /// In zh, this message translates to:
  /// **'一般公告'**
  String get alertTypeGeneralNotice;

  /// No description provided for @alertSeverityInfo.
  ///
  /// In zh, this message translates to:
  /// **'資訊'**
  String get alertSeverityInfo;

  /// No description provided for @alertSeverityMinor.
  ///
  /// In zh, this message translates to:
  /// **'輕微'**
  String get alertSeverityMinor;

  /// No description provided for @alertSeverityModerate.
  ///
  /// In zh, this message translates to:
  /// **'中度'**
  String get alertSeverityModerate;

  /// No description provided for @alertSeverityMajor.
  ///
  /// In zh, this message translates to:
  /// **'重大'**
  String get alertSeverityMajor;

  /// No description provided for @alertSeverityCritical.
  ///
  /// In zh, this message translates to:
  /// **'緊急'**
  String get alertSeverityCritical;

  /// No description provided for @alertSeverityUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get alertSeverityUnknown;

  /// No description provided for @busScheduleMenuTitle.
  ///
  /// In zh, this message translates to:
  /// **'班表'**
  String get busScheduleMenuTitle;

  /// No description provided for @busScheduleMenuSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'今日各站預定班次'**
  String get busScheduleMenuSubtitle;

  /// No description provided for @busScheduleTitle.
  ///
  /// In zh, this message translates to:
  /// **'{route} 班表'**
  String busScheduleTitle(String route);

  /// No description provided for @busScheduleRefresh.
  ///
  /// In zh, this message translates to:
  /// **'重新整理班表'**
  String get busScheduleRefresh;

  /// No description provided for @busScheduleLoading.
  ///
  /// In zh, this message translates to:
  /// **'正在載入班表…'**
  String get busScheduleLoading;

  /// No description provided for @busScheduleNotice.
  ///
  /// In zh, this message translates to:
  /// **'此為業者提供的每日預定班表，並非即時預估到站時間。'**
  String get busScheduleNotice;

  /// No description provided for @busScheduleEstimatedNotice.
  ///
  /// In zh, this message translates to:
  /// **'各站時間為依發車時刻推算的估算值，實際到站請以即時資訊為準。'**
  String get busScheduleEstimatedNotice;

  /// No description provided for @busScheduleServiceDate.
  ///
  /// In zh, this message translates to:
  /// **'適用日期 {date}'**
  String busScheduleServiceDate(String date);

  /// No description provided for @busScheduleUpdated.
  ///
  /// In zh, this message translates to:
  /// **'資料更新 {time}'**
  String busScheduleUpdated(String time);

  /// No description provided for @busScheduleOutdated.
  ///
  /// In zh, this message translates to:
  /// **'班表適用日期為 {date}，不是今天，僅供參考。'**
  String busScheduleOutdated(String date);

  /// No description provided for @busScheduleStale.
  ///
  /// In zh, this message translates to:
  /// **'目前無法連線，顯示上次取得的班表（{time}）。'**
  String busScheduleStale(String time);

  /// No description provided for @busScheduleDirectionLabel.
  ///
  /// In zh, this message translates to:
  /// **'方向'**
  String get busScheduleDirectionLabel;

  /// No description provided for @busScheduleTowards.
  ///
  /// In zh, this message translates to:
  /// **'往 {destination}'**
  String busScheduleTowards(String destination);

  /// No description provided for @busScheduleStopLabel.
  ///
  /// In zh, this message translates to:
  /// **'站牌'**
  String get busScheduleStopLabel;

  /// No description provided for @busScheduleNext.
  ///
  /// In zh, this message translates to:
  /// **'下一班 {time}'**
  String busScheduleNext(String time);

  /// No description provided for @busScheduleNoMore.
  ///
  /// In zh, this message translates to:
  /// **'今日已無班次'**
  String get busScheduleNoMore;

  /// No description provided for @busScheduleTrips.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 班'**
  String busScheduleTrips(int count);

  /// No description provided for @busScheduleFirstLast.
  ///
  /// In zh, this message translates to:
  /// **'首班 {first}・末班 {last}'**
  String busScheduleFirstLast(String first, String last);

  /// No description provided for @busScheduleNextDay.
  ///
  /// In zh, this message translates to:
  /// **'隔日'**
  String get busScheduleNextDay;

  /// No description provided for @busScheduleLowFloor.
  ///
  /// In zh, this message translates to:
  /// **'低地板'**
  String get busScheduleLowFloor;

  /// No description provided for @busScheduleEmpty.
  ///
  /// In zh, this message translates to:
  /// **'此路線目前沒有提供每日班表。'**
  String get busScheduleEmpty;

  /// No description provided for @busScheduleError.
  ///
  /// In zh, this message translates to:
  /// **'無法載入班表，請檢查網路後重試。'**
  String get busScheduleError;

  /// No description provided for @busScheduleUnsupportedTitle.
  ///
  /// In zh, this message translates to:
  /// **'此縣市尚未提供班表'**
  String get busScheduleUnsupportedTitle;

  /// No description provided for @busScheduleUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'TDX 目前只提供臺中市、桃園市、高雄市的市區公車每日班表，{city} 尚未支援。'**
  String busScheduleUnsupported(String city);

  /// No description provided for @busHistoryPlate.
  ///
  /// In zh, this message translates to:
  /// **'公車號碼'**
  String get busHistoryPlate;

  /// No description provided for @busHistoryRoute.
  ///
  /// In zh, this message translates to:
  /// **'路線'**
  String get busHistoryRoute;

  /// No description provided for @busHistoryStop.
  ///
  /// In zh, this message translates to:
  /// **'站點'**
  String get busHistoryStop;

  /// No description provided for @busHistoryTime.
  ///
  /// In zh, this message translates to:
  /// **'時間'**
  String get busHistoryTime;

  /// No description provided for @busHistoryDirection.
  ///
  /// In zh, this message translates to:
  /// **'方向'**
  String get busHistoryDirection;

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'台灣通'**
  String get appTitle;

  /// No description provided for @commonRetry.
  ///
  /// In zh, this message translates to:
  /// **'重試'**
  String get commonRetry;

  /// No description provided for @commonClose.
  ///
  /// In zh, this message translates to:
  /// **'關閉'**
  String get commonClose;

  /// No description provided for @commonCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In zh, this message translates to:
  /// **'確定'**
  String get commonConfirm;

  /// No description provided for @commonRefresh.
  ///
  /// In zh, this message translates to:
  /// **'重新整理'**
  String get commonRefresh;

  /// No description provided for @commonMoreOptions.
  ///
  /// In zh, this message translates to:
  /// **'更多選項'**
  String get commonMoreOptions;

  /// No description provided for @commonAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get commonAll;

  /// No description provided for @commonDetails.
  ///
  /// In zh, this message translates to:
  /// **'詳情'**
  String get commonDetails;

  /// No description provided for @commonInfo.
  ///
  /// In zh, this message translates to:
  /// **'資訊'**
  String get commonInfo;

  /// No description provided for @commonNoData.
  ///
  /// In zh, this message translates to:
  /// **'無資料'**
  String get commonNoData;

  /// No description provided for @commonUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get commonUnknown;

  /// No description provided for @commonOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get commonOther;

  /// No description provided for @commonLoading.
  ///
  /// In zh, this message translates to:
  /// **'載入中…'**
  String get commonLoading;

  /// No description provided for @commonLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'資料載入失敗，請稍後再試。'**
  String get commonLoadFailed;

  /// No description provided for @commonTryAgainLater.
  ///
  /// In zh, this message translates to:
  /// **'目前無法完成，請稍後再試。'**
  String get commonTryAgainLater;

  /// No description provided for @commonSkip.
  ///
  /// In zh, this message translates to:
  /// **'略過'**
  String get commonSkip;

  /// No description provided for @commonNext.
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In zh, this message translates to:
  /// **'上一步'**
  String get commonBack;

  /// No description provided for @commonGetStarted.
  ///
  /// In zh, this message translates to:
  /// **'開始使用'**
  String get commonGetStarted;

  /// No description provided for @commonUntitled.
  ///
  /// In zh, this message translates to:
  /// **'無標題'**
  String get commonUntitled;

  /// No description provided for @commonNoContent.
  ///
  /// In zh, this message translates to:
  /// **'無內容'**
  String get commonNoContent;

  /// No description provided for @commonCannotOpenLink.
  ///
  /// In zh, this message translates to:
  /// **'無法開啟連結'**
  String get commonCannotOpenLink;

  /// No description provided for @commonPageIndicator.
  ///
  /// In zh, this message translates to:
  /// **'第 {current} 頁，共 {total} 頁'**
  String commonPageIndicator(int current, int total);

  /// {subject} 為已翻譯的名詞
  ///
  /// In zh, this message translates to:
  /// **'暫無{subject}'**
  String commonEmptyWithSubject(String subject);

  /// No description provided for @commonErrorWithDetail.
  ///
  /// In zh, this message translates to:
  /// **'錯誤：{detail}'**
  String commonErrorWithDetail(String detail);

  /// No description provided for @commonSavedToFavorites.
  ///
  /// In zh, this message translates to:
  /// **'{name} 已加入收藏'**
  String commonSavedToFavorites(String name);

  /// No description provided for @commonAlreadyInFavorites.
  ///
  /// In zh, this message translates to:
  /// **'{name} 已在收藏列表中'**
  String commonAlreadyInFavorites(String name);

  /// No description provided for @commonUpdatedMinutesAgo.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分鐘前更新'**
  String commonUpdatedMinutesAgo(int minutes);

  /// No description provided for @unitMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分鐘'**
  String unitMinutes(int minutes);

  /// No description provided for @unitHours.
  ///
  /// In zh, this message translates to:
  /// **'{hours} 小時'**
  String unitHours(int hours);

  /// No description provided for @unitHoursMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{hours} 小時 {minutes} 分'**
  String unitHoursMinutes(int hours, int minutes);

  /// No description provided for @unitSeconds.
  ///
  /// In zh, this message translates to:
  /// **'{seconds} 秒'**
  String unitSeconds(int seconds);

  /// No description provided for @unitVehicles.
  ///
  /// In zh, this message translates to:
  /// **'{count} 台'**
  String unitVehicles(int count);

  /// No description provided for @unitDocks.
  ///
  /// In zh, this message translates to:
  /// **'{count} 位'**
  String unitDocks(int count);

  /// No description provided for @unitStations.
  ///
  /// In zh, this message translates to:
  /// **'{count} 個車站'**
  String unitStations(int count);

  /// No description provided for @unitNotifications.
  ///
  /// In zh, this message translates to:
  /// **'{count} 則通知'**
  String unitNotifications(int count);

  /// {distance} 由 TransitFormat.distance 產生，例如 500 m
  ///
  /// In zh, this message translates to:
  /// **'距離目的地還有 {distance}'**
  String distanceToDestination(String distance);

  /// No description provided for @distanceLabel.
  ///
  /// In zh, this message translates to:
  /// **'距離 {distance}'**
  String distanceLabel(String distance);

  /// No description provided for @walkMinutes.
  ///
  /// In zh, this message translates to:
  /// **'步行約 {minutes} 分鐘'**
  String walkMinutes(int minutes);

  /// No description provided for @transportRail.
  ///
  /// In zh, this message translates to:
  /// **'鐵道'**
  String get transportRail;

  /// No description provided for @transportIntercityBus.
  ///
  /// In zh, this message translates to:
  /// **'公路客運'**
  String get transportIntercityBus;

  /// No description provided for @transportTaxi.
  ///
  /// In zh, this message translates to:
  /// **'計程車'**
  String get transportTaxi;

  /// No description provided for @settingsThemeMode.
  ///
  /// In zh, this message translates to:
  /// **'主題模式'**
  String get settingsThemeMode;

  /// No description provided for @settingsThemeLight.
  ///
  /// In zh, this message translates to:
  /// **'淺色模式'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In zh, this message translates to:
  /// **'深色模式'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟隨系統'**
  String get settingsThemeSystem;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟隨系統'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageZhTw.
  ///
  /// In zh, this message translates to:
  /// **'繁體中文'**
  String get settingsLanguageZhTw;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsReplayOnboarding.
  ///
  /// In zh, this message translates to:
  /// **'重新查看導覽'**
  String get settingsReplayOnboarding;

  /// No description provided for @settingsReplayOnboardingSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'再次了解台灣通的主要功能'**
  String get settingsReplayOnboardingSubtitle;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In zh, this message translates to:
  /// **'隱私權政策'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsTermsOfService.
  ///
  /// In zh, this message translates to:
  /// **'服務條款'**
  String get settingsTermsOfService;

  /// No description provided for @settingsAppUpdates.
  ///
  /// In zh, this message translates to:
  /// **'版本更新'**
  String get settingsAppUpdates;

  /// No description provided for @settingsQaDiagnostics.
  ///
  /// In zh, this message translates to:
  /// **'QA 診斷（Crashlytics / 效能）'**
  String get settingsQaDiagnostics;

  /// No description provided for @settingsClearSchedulesFailed.
  ///
  /// In zh, this message translates to:
  /// **'清除行程失敗，請稍後再試。'**
  String get settingsClearSchedulesFailed;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In zh, this message translates to:
  /// **'版本 {version}（{build}）'**
  String settingsVersionLabel(String version, String build);

  /// No description provided for @onboardingEyebrow1.
  ///
  /// In zh, this message translates to:
  /// **'一站掌握'**
  String get onboardingEyebrow1;

  /// No description provided for @onboardingTitle1.
  ///
  /// In zh, this message translates to:
  /// **'公共運輸，\n都在台灣通'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In zh, this message translates to:
  /// **'公車、捷運、台鐵、高鐵與航空資訊，\n一個 App 快速找到。'**
  String get onboardingBody1;

  /// No description provided for @onboardingEyebrow2.
  ///
  /// In zh, this message translates to:
  /// **'即時掌握'**
  String get onboardingEyebrow2;

  /// No description provided for @onboardingTitle2.
  ///
  /// In zh, this message translates to:
  /// **'出門前，\n先看最新動態'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In zh, this message translates to:
  /// **'掌握公車到站、YouBike 站點與道路資訊，\n讓每一段等待更有把握。'**
  String get onboardingBody2;

  /// No description provided for @onboardingEyebrow3.
  ///
  /// In zh, this message translates to:
  /// **'智慧規劃'**
  String get onboardingEyebrow3;

  /// No description provided for @onboardingTitle3.
  ///
  /// In zh, this message translates to:
  /// **'轉乘更順，\n抵達更快'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In zh, this message translates to:
  /// **'跨運具規劃路線與轉乘建議，\n搭配 GPS 導航，安心走完最後一哩。'**
  String get onboardingBody3;

  /// No description provided for @onboardingEyebrow4.
  ///
  /// In zh, this message translates to:
  /// **'專屬你的'**
  String get onboardingEyebrow4;

  /// No description provided for @onboardingTitle4.
  ///
  /// In zh, this message translates to:
  /// **'常用行程，\n一點就出發'**
  String get onboardingTitle4;

  /// No description provided for @onboardingBody4.
  ///
  /// In zh, this message translates to:
  /// **'收藏喜愛路線、設定個人偏好，\n重要交通通知不錯過。'**
  String get onboardingBody4;

  /// No description provided for @onboardingTagArrivals.
  ///
  /// In zh, this message translates to:
  /// **'到站預估'**
  String get onboardingTagArrivals;

  /// No description provided for @onboardingTagRoadAlerts.
  ///
  /// In zh, this message translates to:
  /// **'路況提醒'**
  String get onboardingTagRoadAlerts;

  /// No description provided for @onboardingTagRoutePlanning.
  ///
  /// In zh, this message translates to:
  /// **'路線規劃'**
  String get onboardingTagRoutePlanning;

  /// No description provided for @onboardingTagTransfers.
  ///
  /// In zh, this message translates to:
  /// **'轉乘建議'**
  String get onboardingTagTransfers;

  /// No description provided for @onboardingTagGpsNavigation.
  ///
  /// In zh, this message translates to:
  /// **'GPS 導航'**
  String get onboardingTagGpsNavigation;

  /// No description provided for @onboardingTagFavoriteRoutes.
  ///
  /// In zh, this message translates to:
  /// **'收藏路線'**
  String get onboardingTagFavoriteRoutes;

  /// No description provided for @onboardingTagPreferences.
  ///
  /// In zh, this message translates to:
  /// **'偏好設定'**
  String get onboardingTagPreferences;

  /// No description provided for @onboardingTagNotifications.
  ///
  /// In zh, this message translates to:
  /// **'通知提醒'**
  String get onboardingTagNotifications;

  /// No description provided for @onboardingSlideSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{eyebrow}：{title}'**
  String onboardingSlideSemantics(String eyebrow, String title);

  /// No description provided for @splashLoadingSemantics.
  ///
  /// In zh, this message translates to:
  /// **'正在載入台灣通'**
  String get splashLoadingSemantics;

  /// No description provided for @legalPrivacyHeading.
  ///
  /// In zh, this message translates to:
  /// **'台灣通隱私權政策'**
  String get legalPrivacyHeading;

  /// No description provided for @legalTermsHeading.
  ///
  /// In zh, this message translates to:
  /// **'台灣通服務條款'**
  String get legalTermsHeading;

  /// No description provided for @legalLastUpdated.
  ///
  /// In zh, this message translates to:
  /// **'最後更新：{date}'**
  String legalLastUpdated(String date);

  /// No description provided for @legalPrivacyDataTitle.
  ///
  /// In zh, this message translates to:
  /// **'我們蒐集的資料'**
  String get legalPrivacyDataTitle;

  /// No description provided for @legalPrivacyDataBody.
  ///
  /// In zh, this message translates to:
  /// **'• 帳號資料（只在你選擇註冊或登入時）：電子郵件、暱稱、大頭照。\n• 你建立的內容：收藏的路線與站牌、通勤行程、航班與臺鐵里程紀錄。未登入時只存在裝置上；登入後同步到雲端。\n• 位置資料：精確與概略位置，詳見「位置資料」。\n• 相機：只在你掃描 QR Code 時開啟，影像在裝置上即時辨識，不會上傳或保存。\n• 相片：只在你更換大頭照時讀取你選取的那一張，上傳後作為大頭照。\n• 診斷與使用資料：當機紀錄、效能數據、功能使用事件（例如開啟的功能、查詢的縣市），以及 Firebase 產生的裝置識別碼。功能使用事件只含功能與縣市代碼，不含搜尋文字、站名、座標或帳號；可在「設定 › 傳送使用統計」關閉，關閉後不再傳送。\n• 推播識別碼：用來傳送交通提醒與服務通知。'**
  String get legalPrivacyDataBody;

  /// No description provided for @legalPrivacyUseTitle.
  ///
  /// In zh, this message translates to:
  /// **'資料用途'**
  String get legalPrivacyUseTitle;

  /// No description provided for @legalPrivacyUseBody.
  ///
  /// In zh, this message translates to:
  /// **'我們使用資料來：提供交通查詢與提醒、同步你的收藏與紀錄、修正錯誤與改善效能、了解功能使用情形以改進服務，以及維護服務安全（例如防止濫用）。我們不販售你的個人資料、不投放廣告，也不會把資料用於跨 App 追蹤。'**
  String get legalPrivacyUseBody;

  /// No description provided for @legalPrivacyRetentionTitle.
  ///
  /// In zh, this message translates to:
  /// **'保存與刪除'**
  String get legalPrivacyRetentionTitle;

  /// No description provided for @legalPrivacyRetentionBody.
  ///
  /// In zh, this message translates to:
  /// **'• 裝置上的設定、收藏與快取：在你清除 App 資料或解除安裝時刪除。\n• 雲端資料：在「個人資料」頁刪除帳號時，會一併刪除帳號、個人檔案、大頭照、通勤行程、里程紀錄與足跡等雲端資料。\n• 診斷與分析資料：依 Firebase 的保存設定到期後自動刪除，不包含你的帳號資料。\n• 你可以隨時在系統設定撤銷定位、相機、相片與通知權限，或在 Android 設定中重設或刪除廣告 ID。'**
  String get legalPrivacyRetentionBody;

  /// No description provided for @legalPrivacyContactTitle.
  ///
  /// In zh, this message translates to:
  /// **'聯絡方式'**
  String get legalPrivacyContactTitle;

  /// No description provided for @legalPrivacyContactBody.
  ///
  /// In zh, this message translates to:
  /// **'對本政策或你的資料有任何問題或請求，請在「設定 › 問題回報」開啟 GitHub Issues 與服務維護者聯絡（https://github.com/RSMN574/APP/issues）。'**
  String get legalPrivacyContactBody;

  /// No description provided for @legalTermsServiceTitle.
  ///
  /// In zh, this message translates to:
  /// **'服務內容'**
  String get legalTermsServiceTitle;

  /// No description provided for @legalTermsServiceBody.
  ///
  /// In zh, this message translates to:
  /// **'台灣通提供公車、捷運、鐵路、航空、公共自行車與其他交通資訊查詢。資料來自第三方資料服務，可能因來源更新、網路或系統狀態而延遲或暫時無法使用。'**
  String get legalTermsServiceBody;

  /// No description provided for @legalTermsSafetyTitle.
  ///
  /// In zh, this message translates to:
  /// **'安全與責任'**
  String get legalTermsSafetyTitle;

  /// No description provided for @legalTermsSafetyBody.
  ///
  /// In zh, this message translates to:
  /// **'請在安全且合法的情況下使用本 App。即時資訊與路線建議僅供參考，實際行程請以現場標示、運輸業者公告與交通法規為準；駕駛中不得操作裝置。'**
  String get legalTermsSafetyBody;

  /// No description provided for @legalTermsAccountTitle.
  ///
  /// In zh, this message translates to:
  /// **'帳號與內容'**
  String get legalTermsAccountTitle;

  /// No description provided for @legalTermsAccountBody.
  ///
  /// In zh, this message translates to:
  /// **'你應妥善保管帳號資訊，不得以違法、干擾服務或侵害他人權益的方式使用本 App。服務可能因維護、法規或資料來源變更而調整。'**
  String get legalTermsAccountBody;

  /// No description provided for @legalTermsChangesTitle.
  ///
  /// In zh, this message translates to:
  /// **'條款變更'**
  String get legalTermsChangesTitle;

  /// No description provided for @legalTermsChangesBody.
  ///
  /// In zh, this message translates to:
  /// **'服務條款更新時，將在 App 內提供最新版本。繼續使用服務即表示你已閱讀並同意更新後的條款。'**
  String get legalTermsChangesBody;

  /// No description provided for @updateChecking.
  ///
  /// In zh, this message translates to:
  /// **'正在檢查更新…'**
  String get updateChecking;

  /// No description provided for @updateAvailable.
  ///
  /// In zh, this message translates to:
  /// **'發現新版本 {version}。'**
  String updateAvailable(String version);

  /// No description provided for @updateLatest.
  ///
  /// In zh, this message translates to:
  /// **'目前已是最新版本。'**
  String get updateLatest;

  /// No description provided for @updateFailed.
  ///
  /// In zh, this message translates to:
  /// **'目前無法檢查更新，請稍後再試。'**
  String get updateFailed;

  /// No description provided for @updateOpenFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法開啟 Release 頁面。'**
  String get updateOpenFailed;

  /// No description provided for @updateCurrentVersionUnknown.
  ///
  /// In zh, this message translates to:
  /// **'無法讀取目前版本'**
  String get updateCurrentVersionUnknown;

  /// No description provided for @updateCurrentVersion.
  ///
  /// In zh, this message translates to:
  /// **'目前版本：{version}'**
  String updateCurrentVersion(String version);

  /// No description provided for @updateCheck.
  ///
  /// In zh, this message translates to:
  /// **'檢查更新'**
  String get updateCheck;

  /// No description provided for @updateReleaseNotes.
  ///
  /// In zh, this message translates to:
  /// **'更新說明'**
  String get updateReleaseNotes;

  /// No description provided for @updateViewRelease.
  ///
  /// In zh, this message translates to:
  /// **'查看更新'**
  String get updateViewRelease;

  /// No description provided for @youbikeStationId.
  ///
  /// In zh, this message translates to:
  /// **'站點代號 #{id}'**
  String youbikeStationId(String id);

  /// No description provided for @youbikeNavigate.
  ///
  /// In zh, this message translates to:
  /// **'路線指引'**
  String get youbikeNavigate;

  /// No description provided for @youbikeAvailableBikes.
  ///
  /// In zh, this message translates to:
  /// **'可借車輛'**
  String get youbikeAvailableBikes;

  /// No description provided for @youbikeAvailableDocks.
  ///
  /// In zh, this message translates to:
  /// **'可還空位'**
  String get youbikeAvailableDocks;

  /// No description provided for @youbikeTotalDocks.
  ///
  /// In zh, this message translates to:
  /// **'總車柱 {count} 柱'**
  String youbikeTotalDocks(int count);

  /// No description provided for @youbikeCapacityShort.
  ///
  /// In zh, this message translates to:
  /// **'{count} 柱'**
  String youbikeCapacityShort(int count);

  /// No description provided for @youbikeServiceNormal.
  ///
  /// In zh, this message translates to:
  /// **'車況即時檢修正常'**
  String get youbikeServiceNormal;

  /// No description provided for @youbikeNearbyStations.
  ///
  /// In zh, this message translates to:
  /// **'周邊其他站點'**
  String get youbikeNearbyStations;

  /// No description provided for @youbikeLiveStatus.
  ///
  /// In zh, this message translates to:
  /// **'即時動態'**
  String get youbikeLiveStatus;

  /// No description provided for @youbikeLoadStationsFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法載入站點，點此重試'**
  String get youbikeLoadStationsFailed;

  /// No description provided for @youbikeMarkerCapacity.
  ///
  /// In zh, this message translates to:
  /// **'車柱：{count}'**
  String youbikeMarkerCapacity(int count);

  /// No description provided for @youbikeUnitBikes.
  ///
  /// In zh, this message translates to:
  /// **'台'**
  String get youbikeUnitBikes;

  /// No description provided for @youbikeUnitDocks.
  ///
  /// In zh, this message translates to:
  /// **'位'**
  String get youbikeUnitDocks;

  /// No description provided for @busFareETicketNote.
  ///
  /// In zh, this message translates to:
  /// **'4. 電子票證包含悠遊卡 (EASYCARD)、一卡通 (iPASS)、愛金卡 (icash2.0)。'**
  String get busFareETicketNote;

  /// No description provided for @busPlateDetailsTitle.
  ///
  /// In zh, this message translates to:
  /// **'車牌詳細資訊'**
  String get busPlateDetailsTitle;

  /// No description provided for @busPickDepartureStopTowards.
  ///
  /// In zh, this message translates to:
  /// **'選擇出發站（往 {destination} 方向）'**
  String busPickDepartureStopTowards(String destination);

  /// No description provided for @busStopOrderAsc.
  ///
  /// In zh, this message translates to:
  /// **'站序 1→10'**
  String get busStopOrderAsc;

  /// No description provided for @busStopOrderDesc.
  ///
  /// In zh, this message translates to:
  /// **'站序 10→1'**
  String get busStopOrderDesc;

  /// No description provided for @busTowards.
  ///
  /// In zh, this message translates to:
  /// **'往 {destination}'**
  String busTowards(String destination);

  /// No description provided for @busStopNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'站牌名稱：{name}'**
  String busStopNameLabel(String name);

  /// No description provided for @busSavedItems.
  ///
  /// In zh, this message translates to:
  /// **'{stop}已儲存項目'**
  String busSavedItems(String stop);

  /// No description provided for @busStopAlreadySaved.
  ///
  /// In zh, this message translates to:
  /// **'{stop}已存在於列表中，不會重複添加'**
  String busStopAlreadySaved(String stop);

  /// No description provided for @busGpsTimeMissing.
  ///
  /// In zh, this message translates to:
  /// **'GPS 時間未提供，顯示原始位置'**
  String get busGpsTimeMissing;

  /// No description provided for @busPositionEstimated.
  ///
  /// In zh, this message translates to:
  /// **'推估位置'**
  String get busPositionEstimated;

  /// No description provided for @busPositionGps.
  ///
  /// In zh, this message translates to:
  /// **'GPS 位置'**
  String get busPositionGps;

  /// No description provided for @busLiveBusTitle.
  ///
  /// In zh, this message translates to:
  /// **'即時公車'**
  String get busLiveBusTitle;

  /// No description provided for @busPlateTitle.
  ///
  /// In zh, this message translates to:
  /// **'公車 {plate}'**
  String busPlateTitle(String plate);

  /// No description provided for @busLiveRouteStatus.
  ///
  /// In zh, this message translates to:
  /// **'路線：{route} · {status}'**
  String busLiveRouteStatus(String route, String status);

  /// No description provided for @busEstimateMinutes.
  ///
  /// In zh, this message translates to:
  /// **'預估時間：{minutes} 分鐘'**
  String busEstimateMinutes(int minutes);

  /// No description provided for @busReminderStopIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'站牌資料不完整，無法建立提醒'**
  String get busReminderStopIncomplete;

  /// No description provided for @busReminderSet.
  ///
  /// In zh, this message translates to:
  /// **'已設定到站提醒：{stop}'**
  String busReminderSet(String stop);

  /// No description provided for @busReminderFailed.
  ///
  /// In zh, this message translates to:
  /// **'提醒設定失敗，請稍後再試'**
  String get busReminderFailed;

  /// No description provided for @busReminderChannelName.
  ///
  /// In zh, this message translates to:
  /// **'到站提醒通知'**
  String get busReminderChannelName;

  /// No description provided for @busReminderTitle.
  ///
  /// In zh, this message translates to:
  /// **'公車到站提醒'**
  String get busReminderTitle;

  /// No description provided for @busReminderBody.
  ///
  /// In zh, this message translates to:
  /// **'{route} 即將抵達 {stop}，請留意公車動態。'**
  String busReminderBody(String route, String stop);

  /// No description provided for @busReminderTestTitle.
  ///
  /// In zh, this message translates to:
  /// **'到站提醒測試'**
  String get busReminderTestTitle;

  /// No description provided for @busReminderTestBody.
  ///
  /// In zh, this message translates to:
  /// **'這是一則台灣通本機通知測試。'**
  String get busReminderTestBody;

  /// No description provided for @airportTransportWenhuLine.
  ///
  /// In zh, this message translates to:
  /// **'捷運文湖線'**
  String get airportTransportWenhuLine;

  /// No description provided for @airportTransportSongshanDirect.
  ///
  /// In zh, this message translates to:
  /// **'松山機場站，直達市區'**
  String get airportTransportSongshanDirect;

  /// No description provided for @airportTransportBus.
  ///
  /// In zh, this message translates to:
  /// **'公車'**
  String get airportTransportBus;

  /// No description provided for @airportTransportBusMultiple.
  ///
  /// In zh, this message translates to:
  /// **'多線公車可達'**
  String get airportTransportBusMultiple;

  /// No description provided for @airportTransportTaxiRank.
  ///
  /// In zh, this message translates to:
  /// **'排班服務'**
  String get airportTransportTaxiRank;

  /// No description provided for @airportTransportStopOutside.
  ///
  /// In zh, this message translates to:
  /// **'機場外有站點'**
  String get airportTransportStopOutside;

  /// No description provided for @airportTransportBusToCity.
  ///
  /// In zh, this message translates to:
  /// **'多線公車可達市區'**
  String get airportTransportBusToCity;

  /// No description provided for @airportTransportAvailableInAirport.
  ///
  /// In zh, this message translates to:
  /// **'機場內提供'**
  String get airportTransportAvailableInAirport;

  /// No description provided for @airportTransportKaohsiungRedLine.
  ///
  /// In zh, this message translates to:
  /// **'高雄捷運紅線'**
  String get airportTransportKaohsiungRedLine;

  /// No description provided for @airportTransportKaohsiungR4.
  ///
  /// In zh, this message translates to:
  /// **'直達機場站（R4）'**
  String get airportTransportKaohsiungR4;

  /// No description provided for @airportTransportBusOrTaxi.
  ///
  /// In zh, this message translates to:
  /// **'客運/計程車'**
  String get airportTransportBusOrTaxi;

  /// No description provided for @airportTransportMultipleToCity.
  ///
  /// In zh, this message translates to:
  /// **'多線可達市區'**
  String get airportTransportMultipleToCity;

  /// No description provided for @airportTransportAtTerminal.
  ///
  /// In zh, this message translates to:
  /// **'航站提供'**
  String get airportTransportAtTerminal;

  /// No description provided for @airportTransportToTainan.
  ///
  /// In zh, this message translates to:
  /// **'可達台南市區'**
  String get airportTransportToTainan;

  /// No description provided for @airportTransportOutsideTerminal.
  ///
  /// In zh, this message translates to:
  /// **'機場外可搭乘'**
  String get airportTransportOutsideTerminal;

  /// No description provided for @airportTransportToHualien.
  ///
  /// In zh, this message translates to:
  /// **'可達花蓮市'**
  String get airportTransportToHualien;

  /// No description provided for @airportTransportToTaitung.
  ///
  /// In zh, this message translates to:
  /// **'可達台東市'**
  String get airportTransportToTaitung;

  /// No description provided for @airportTransportServiceOutside.
  ///
  /// In zh, this message translates to:
  /// **'機場外服務'**
  String get airportTransportServiceOutside;

  /// No description provided for @airportTransportToChiayi.
  ///
  /// In zh, this message translates to:
  /// **'可達嘉義市區 / 火車站'**
  String get airportTransportToChiayi;

  /// No description provided for @airportTransportLocalRoutes.
  ///
  /// In zh, this message translates to:
  /// **'鄉內路線可達'**
  String get airportTransportLocalRoutes;

  /// No description provided for @airportTransportPenghu.
  ///
  /// In zh, this message translates to:
  /// **'連接澎湖本島各地'**
  String get airportTransportPenghu;

  /// No description provided for @airportTransportBoardOutside.
  ///
  /// In zh, this message translates to:
  /// **'機場外可搭'**
  String get airportTransportBoardOutside;

  /// No description provided for @airportFlightNumberFormatted.
  ///
  /// In zh, this message translates to:
  /// **'已自動格式化：{flightNumber}'**
  String airportFlightNumberFormatted(String flightNumber);

  /// No description provided for @airportFlightNumberExample.
  ///
  /// In zh, this message translates to:
  /// **'範例：CI123, BR196, JL809'**
  String get airportFlightNumberExample;

  /// No description provided for @airportStatusDeparted.
  ///
  /// In zh, this message translates to:
  /// **'出發'**
  String get airportStatusDeparted;

  /// No description provided for @airportStatusArrived.
  ///
  /// In zh, this message translates to:
  /// **'到達'**
  String get airportStatusArrived;

  /// No description provided for @airportStatusCancelled.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get airportStatusCancelled;

  /// No description provided for @airportStatusDelayed.
  ///
  /// In zh, this message translates to:
  /// **'延誤'**
  String get airportStatusDelayed;

  /// No description provided for @airportScheduledTime.
  ///
  /// In zh, this message translates to:
  /// **'預定時間：{time}'**
  String airportScheduledTime(String time);

  /// No description provided for @airportActualTime.
  ///
  /// In zh, this message translates to:
  /// **'實際時間：{time}'**
  String airportActualTime(String time);

  /// No description provided for @airportEstimatedTime.
  ///
  /// In zh, this message translates to:
  /// **'預估時間：'**
  String get airportEstimatedTime;

  /// No description provided for @airportRemark.
  ///
  /// In zh, this message translates to:
  /// **'備註：{remark}'**
  String airportRemark(String remark);

  /// No description provided for @airportTerminal.
  ///
  /// In zh, this message translates to:
  /// **'{airport} 第 {terminal} 航廈'**
  String airportTerminal(String airport, String terminal);

  /// No description provided for @airportEstimatedTimeValue.
  ///
  /// In zh, this message translates to:
  /// **'預估時間：{time}'**
  String airportEstimatedTimeValue(String time);

  /// No description provided for @parkingUnnamed.
  ///
  /// In zh, this message translates to:
  /// **'未命名停車場'**
  String get parkingUnnamed;

  /// No description provided for @parkingNoAddress.
  ///
  /// In zh, this message translates to:
  /// **'無地址資訊'**
  String get parkingNoAddress;

  /// No description provided for @parkingNoDescription.
  ///
  /// In zh, this message translates to:
  /// **'無營運描述'**
  String get parkingNoDescription;

  /// No description provided for @parkingNoFare.
  ///
  /// In zh, this message translates to:
  /// **'無費率資訊'**
  String get parkingNoFare;

  /// No description provided for @parkingCapacityPlenty.
  ///
  /// In zh, this message translates to:
  /// **'充足'**
  String get parkingCapacityPlenty;

  /// No description provided for @parkingCapacityModerate.
  ///
  /// In zh, this message translates to:
  /// **'普通'**
  String get parkingCapacityModerate;

  /// No description provided for @parkingCapacityLimited.
  ///
  /// In zh, this message translates to:
  /// **'緊張'**
  String get parkingCapacityLimited;

  /// No description provided for @parkingTypeSurface.
  ///
  /// In zh, this message translates to:
  /// **'平面'**
  String get parkingTypeSurface;

  /// No description provided for @parkingTypeMultiStorey.
  ///
  /// In zh, this message translates to:
  /// **'立體'**
  String get parkingTypeMultiStorey;

  /// No description provided for @parkingTypeUnderground.
  ///
  /// In zh, this message translates to:
  /// **'地下'**
  String get parkingTypeUnderground;

  /// No description provided for @parkingTypeTower.
  ///
  /// In zh, this message translates to:
  /// **'立體停車塔'**
  String get parkingTypeTower;

  /// No description provided for @parkingTypeMechanical.
  ///
  /// In zh, this message translates to:
  /// **'立體機械式'**
  String get parkingTypeMechanical;

  /// No description provided for @parkingTypeMixed.
  ///
  /// In zh, this message translates to:
  /// **'涵蓋2種以上'**
  String get parkingTypeMixed;

  /// No description provided for @parkingChargeHourly.
  ///
  /// In zh, this message translates to:
  /// **'計時'**
  String get parkingChargeHourly;

  /// No description provided for @parkingChargePerEntry.
  ///
  /// In zh, this message translates to:
  /// **'計次'**
  String get parkingChargePerEntry;

  /// No description provided for @parkingChargeMonthly.
  ///
  /// In zh, this message translates to:
  /// **'月租'**
  String get parkingChargeMonthly;

  /// No description provided for @parkingChargeFree.
  ///
  /// In zh, this message translates to:
  /// **'免費'**
  String get parkingChargeFree;

  /// No description provided for @parkingCoordinates.
  ///
  /// In zh, this message translates to:
  /// **'緯度：{lat}，經度：{lng}'**
  String parkingCoordinates(String lat, String lng);

  /// No description provided for @railEnterValidTrainNo.
  ///
  /// In zh, this message translates to:
  /// **'請輸入有效的車次編號'**
  String get railEnterValidTrainNo;

  /// No description provided for @railPastTimeNotAllowed.
  ///
  /// In zh, this message translates to:
  /// **'不能選擇過去的時間，請重新選擇。'**
  String get railPastTimeNotAllowed;

  /// No description provided for @railStationTitle.
  ///
  /// In zh, this message translates to:
  /// **'{station} 車站'**
  String railStationTitle(String station);

  /// No description provided for @railElevatorInfo.
  ///
  /// In zh, this message translates to:
  /// **'電梯資訊：{info}'**
  String railElevatorInfo(String info);

  /// No description provided for @railQueryTrainFailed.
  ///
  /// In zh, this message translates to:
  /// **'查詢車次 {trainNo} 失敗'**
  String railQueryTrainFailed(String trainNo);

  /// No description provided for @railTrainNumber.
  ///
  /// In zh, this message translates to:
  /// **'車次 {trainNo}'**
  String railTrainNumber(String trainNo);

  /// No description provided for @railTransferWait.
  ///
  /// In zh, this message translates to:
  /// **'轉乘 {minutes} 分'**
  String railTransferWait(int minutes);

  /// No description provided for @railTransferStation.
  ///
  /// In zh, this message translates to:
  /// **'轉乘站 {station}'**
  String railTransferStation(String station);

  /// No description provided for @railLiveStale.
  ///
  /// In zh, this message translates to:
  /// **'即時資料可能已過期（{minutes} 分鐘前更新）'**
  String railLiveStale(int minutes);

  /// No description provided for @railLiveUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'即時資料暫時無法取得'**
  String get railLiveUnavailable;

  /// No description provided for @railDelayMinutes.
  ///
  /// In zh, this message translates to:
  /// **'延誤 {minutes} 分鐘'**
  String railDelayMinutes(int minutes);

  /// No description provided for @railAddToTrips.
  ///
  /// In zh, this message translates to:
  /// **'加入行程'**
  String get railAddToTrips;

  /// No description provided for @railTripTagCommute.
  ///
  /// In zh, this message translates to:
  /// **'上班通勤'**
  String get railTripTagCommute;

  /// No description provided for @railTripTagTravel.
  ///
  /// In zh, this message translates to:
  /// **'旅行'**
  String get railTripTagTravel;

  /// No description provided for @railTrainInfo.
  ///
  /// In zh, this message translates to:
  /// **'列車資訊'**
  String get railTrainInfo;

  /// No description provided for @railCarFormation.
  ///
  /// In zh, this message translates to:
  /// **'{cars} 節車廂（{formation}）'**
  String railCarFormation(int cars, String formation);

  /// No description provided for @railSeat.
  ///
  /// In zh, this message translates to:
  /// **'座位：{seat}'**
  String railSeat(String seat);

  /// No description provided for @railSeatUpdatedAt.
  ///
  /// In zh, this message translates to:
  /// **'座位 {time}'**
  String railSeatUpdatedAt(String time);

  /// No description provided for @railTrainSeries.
  ///
  /// In zh, this message translates to:
  /// **'{series} 列車'**
  String railTrainSeries(String series);

  /// No description provided for @railSeatCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 席'**
  String railSeatCount(int count);

  /// No description provided for @railInvalidUrl.
  ///
  /// In zh, this message translates to:
  /// **'無效的 URL'**
  String get railInvalidUrl;

  /// No description provided for @railThsrBrand.
  ///
  /// In zh, this message translates to:
  /// **'台灣高鐵 THSR'**
  String get railThsrBrand;

  /// No description provided for @bikePredictionTitle.
  ///
  /// In zh, this message translates to:
  /// **'到站預測'**
  String get bikePredictionTitle;

  /// No description provided for @bikePredictionNoData.
  ///
  /// In zh, this message translates to:
  /// **'查無預測資料'**
  String get bikePredictionNoData;

  /// No description provided for @bikePredictionUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'預測暫時無法取得'**
  String get bikePredictionUnavailable;

  /// No description provided for @bikePredictionTimeLabel.
  ///
  /// In zh, this message translates to:
  /// **'{time}（{weekday}）'**
  String bikePredictionTimeLabel(String time, String weekday);

  /// No description provided for @bikePredictionTimeLabelTomorrow.
  ///
  /// In zh, this message translates to:
  /// **'{time}（明天 {weekday}）'**
  String bikePredictionTimeLabelTomorrow(String time, String weekday);

  /// No description provided for @bikePredictionRentable.
  ///
  /// In zh, this message translates to:
  /// **'可借（預測）'**
  String get bikePredictionRentable;

  /// No description provided for @bikePredictionReturnable.
  ///
  /// In zh, this message translates to:
  /// **'可還（預測）'**
  String get bikePredictionReturnable;

  /// No description provided for @bikePredictionGeneral.
  ///
  /// In zh, this message translates to:
  /// **'一般車 {count}'**
  String bikePredictionGeneral(int count);

  /// No description provided for @bikePredictionElectric.
  ///
  /// In zh, this message translates to:
  /// **'電動車 {count}'**
  String bikePredictionElectric(int count);

  /// No description provided for @bikePredictionBasis.
  ///
  /// In zh, this message translates to:
  /// **'依同{weekday} ±{window} 分鐘、共 {samples} 筆歷史樣本'**
  String bikePredictionBasis(String weekday, int window, int samples);

  /// No description provided for @bikePredictionConfidence.
  ///
  /// In zh, this message translates to:
  /// **'信心 {level}・{samples} 樣本'**
  String bikePredictionConfidence(String level, int samples);

  /// No description provided for @confidenceHigh.
  ///
  /// In zh, this message translates to:
  /// **'高'**
  String get confidenceHigh;

  /// No description provided for @confidenceMedium.
  ///
  /// In zh, this message translates to:
  /// **'中'**
  String get confidenceMedium;

  /// No description provided for @confidenceLow.
  ///
  /// In zh, this message translates to:
  /// **'低'**
  String get confidenceLow;

  /// No description provided for @youbikePickStation.
  ///
  /// In zh, this message translates to:
  /// **'請選擇站點'**
  String get youbikePickStation;

  /// No description provided for @youbikeNoMatch.
  ///
  /// In zh, this message translates to:
  /// **'找不到符合「{query}」的站點'**
  String youbikeNoMatch(String query);

  /// No description provided for @weatherNotConfigured.
  ///
  /// In zh, this message translates to:
  /// **'天氣服務尚未設定 API 金鑰（WEATHER_API_KEY）。'**
  String get weatherNotConfigured;

  /// No description provided for @weatherUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'目前無法取得天氣資訊，請稍後重試。'**
  String get weatherUnavailable;

  /// No description provided for @weatherLoading.
  ///
  /// In zh, this message translates to:
  /// **'載入天氣資訊中…'**
  String get weatherLoading;

  /// No description provided for @earthquakeReportTitle.
  ///
  /// In zh, this message translates to:
  /// **'顯著有感地震報告（規模 {magnitude}）'**
  String earthquakeReportTitle(String magnitude);

  /// No description provided for @earthquakeReportBody.
  ///
  /// In zh, this message translates to:
  /// **'發生時間：{time}\n位置：{location}\n\n{content}'**
  String earthquakeReportBody(String time, String location, String content);

  /// No description provided for @trafficGpsAccuracy.
  ///
  /// In zh, this message translates to:
  /// **'精度：約 {meters} 公尺'**
  String trafficGpsAccuracy(String meters);

  /// No description provided for @trafficHeading.
  ///
  /// In zh, this message translates to:
  /// **'行車方向：{direction}'**
  String trafficHeading(String direction);

  /// No description provided for @trafficLiveSpeed.
  ///
  /// In zh, this message translates to:
  /// **'即時速度（km/h）'**
  String get trafficLiveSpeed;

  /// No description provided for @trafficImpact.
  ///
  /// In zh, this message translates to:
  /// **'影響：{impact}'**
  String trafficImpact(String impact);

  /// No description provided for @trafficBlockedLanes.
  ///
  /// In zh, this message translates to:
  /// **'阻斷車道：{lanes}'**
  String trafficBlockedLanes(String lanes);

  /// No description provided for @trafficSource.
  ///
  /// In zh, this message translates to:
  /// **'來源：{source}'**
  String trafficSource(String source);

  /// No description provided for @trafficPublishedAt.
  ///
  /// In zh, this message translates to:
  /// **'發布時間：{time}'**
  String trafficPublishedAt(String time);

  /// No description provided for @trafficAheadWarning.
  ///
  /// In zh, this message translates to:
  /// **'⚠️ 前方 {event}'**
  String trafficAheadWarning(String event);

  /// No description provided for @notificationCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 則通知'**
  String notificationCount(int count);

  /// No description provided for @profileCheckInSuccess.
  ///
  /// In zh, this message translates to:
  /// **'成功在 {city} 打卡！📍'**
  String profileCheckInSuccess(String city);

  /// No description provided for @profileVersionInfo.
  ///
  /// In zh, this message translates to:
  /// **'版本號：{version}\n建構號：{build}'**
  String profileVersionInfo(String version, String build);

  /// No description provided for @profileCopyToken.
  ///
  /// In zh, this message translates to:
  /// **'複製 token'**
  String get profileCopyToken;

  /// No description provided for @profileInvalidToken.
  ///
  /// In zh, this message translates to:
  /// **'無效的 token'**
  String get profileInvalidToken;

  /// No description provided for @speedometerCalibrated.
  ///
  /// In zh, this message translates to:
  /// **'校準完成：{factor}x'**
  String speedometerCalibrated(String factor);

  /// No description provided for @speedometerDecimalPlaces.
  ///
  /// In zh, this message translates to:
  /// **'{places} 位'**
  String speedometerDecimalPlaces(int places);

  /// No description provided for @speedometerSpeedLimit.
  ///
  /// In zh, this message translates to:
  /// **'速度限制（{unit}）'**
  String speedometerSpeedLimit(String unit);

  /// No description provided for @speedometerHudWarning.
  ///
  /// In zh, this message translates to:
  /// **'HUD 警告'**
  String get speedometerHudWarning;

  /// No description provided for @speedometerCalibrationFactor.
  ///
  /// In zh, this message translates to:
  /// **'校準因子：{factor}'**
  String speedometerCalibrationFactor(String factor);

  /// No description provided for @speedometerReferenceSpeed.
  ///
  /// In zh, this message translates to:
  /// **'參考速度（{unit}）'**
  String speedometerReferenceSpeed(String unit);

  /// No description provided for @speedometerCurrentSpeed.
  ///
  /// In zh, this message translates to:
  /// **'當前速度：{speed}'**
  String speedometerCurrentSpeed(String speed);

  /// No description provided for @trafficPublishedUpdated.
  ///
  /// In zh, this message translates to:
  /// **'發布時間：{published} 更新：{updated}'**
  String trafficPublishedUpdated(String published, String updated);

  /// No description provided for @mileageTitle.
  ///
  /// In zh, this message translates to:
  /// **'鐵道與航空里程'**
  String get mileageTitle;

  /// No description provided for @mileageTotal.
  ///
  /// In zh, this message translates to:
  /// **'累積里程'**
  String get mileageTotal;

  /// No description provided for @mileageCloudSyncFailed.
  ///
  /// In zh, this message translates to:
  /// **'雲端同步失敗，仍保留本地紀錄'**
  String get mileageCloudSyncFailed;

  /// No description provided for @mileageQrRead.
  ///
  /// In zh, this message translates to:
  /// **'已讀取 QR，請補上起訖站後儲存'**
  String get mileageQrRead;

  /// No description provided for @mileageEnterStations.
  ///
  /// In zh, this message translates to:
  /// **'請輸入起站與迄站'**
  String get mileageEnterStations;

  /// No description provided for @mileageSameStations.
  ///
  /// In zh, this message translates to:
  /// **'起站與迄站不能相同'**
  String get mileageSameStations;

  /// No description provided for @mileageEnterTrainNo.
  ///
  /// In zh, this message translates to:
  /// **'請輸入車次'**
  String get mileageEnterTrainNo;

  /// No description provided for @mileageEnterTime.
  ///
  /// In zh, this message translates to:
  /// **'請輸入時間'**
  String get mileageEnterTime;

  /// No description provided for @mileageTimeFormatError.
  ///
  /// In zh, this message translates to:
  /// **'時間格式錯誤 (yyyy/MM/dd HH:mm)'**
  String get mileageTimeFormatError;

  /// No description provided for @mileageAdded.
  ///
  /// In zh, this message translates to:
  /// **'已新增 {distance}'**
  String mileageAdded(String distance);

  /// No description provided for @mileageCalcFailed.
  ///
  /// In zh, this message translates to:
  /// **'找不到站點或里程計算失敗'**
  String get mileageCalcFailed;

  /// No description provided for @mileageEnterFlight.
  ///
  /// In zh, this message translates to:
  /// **'請輸入航空公司與航班編號'**
  String get mileageEnterFlight;

  /// No description provided for @mileageEnterAirports.
  ///
  /// In zh, this message translates to:
  /// **'請輸入出發與抵達機場'**
  String get mileageEnterAirports;

  /// No description provided for @mileageEnterDistance.
  ///
  /// In zh, this message translates to:
  /// **'請輸入有效飛行里程'**
  String get mileageEnterDistance;

  /// No description provided for @mileageSignInRequired.
  ///
  /// In zh, this message translates to:
  /// **'請先登入後再儲存航空紀錄'**
  String get mileageSignInRequired;

  /// No description provided for @mileageFlightAdded.
  ///
  /// In zh, this message translates to:
  /// **'已新增航空紀錄'**
  String get mileageFlightAdded;

  /// No description provided for @mileageFlightSyncFailed.
  ///
  /// In zh, this message translates to:
  /// **'航空紀錄同步失敗，請稍後再試'**
  String get mileageFlightSyncFailed;

  /// No description provided for @mileageOrigin.
  ///
  /// In zh, this message translates to:
  /// **'起站'**
  String get mileageOrigin;

  /// No description provided for @mileageDestination.
  ///
  /// In zh, this message translates to:
  /// **'迄站'**
  String get mileageDestination;

  /// No description provided for @mileageTrainNo.
  ///
  /// In zh, this message translates to:
  /// **'車次'**
  String get mileageTrainNo;

  /// No description provided for @mileageTime.
  ///
  /// In zh, this message translates to:
  /// **'時間'**
  String get mileageTime;

  /// No description provided for @mileageScanQr.
  ///
  /// In zh, this message translates to:
  /// **'掃描 QR'**
  String get mileageScanQr;

  /// No description provided for @mileageAddRecord.
  ///
  /// In zh, this message translates to:
  /// **'新增紀錄'**
  String get mileageAddRecord;

  /// No description provided for @mileageAirline.
  ///
  /// In zh, this message translates to:
  /// **'航空公司'**
  String get mileageAirline;

  /// No description provided for @mileageFlightNo.
  ///
  /// In zh, this message translates to:
  /// **'航班編號'**
  String get mileageFlightNo;

  /// No description provided for @mileageDepartureAirport.
  ///
  /// In zh, this message translates to:
  /// **'出發機場'**
  String get mileageDepartureAirport;

  /// No description provided for @mileageArrivalAirport.
  ///
  /// In zh, this message translates to:
  /// **'抵達機場'**
  String get mileageArrivalAirport;

  /// No description provided for @mileageTravelDate.
  ///
  /// In zh, this message translates to:
  /// **'搭乘日期'**
  String get mileageTravelDate;

  /// No description provided for @mileageFlightDistance.
  ///
  /// In zh, this message translates to:
  /// **'飛行里程 (km)'**
  String get mileageFlightDistance;

  /// No description provided for @mileageNoteOptional.
  ///
  /// In zh, this message translates to:
  /// **'備註（可選）'**
  String get mileageNoteOptional;

  /// No description provided for @mileageAddFlight.
  ///
  /// In zh, this message translates to:
  /// **'新增航空紀錄'**
  String get mileageAddFlight;

  /// No description provided for @mileageNoRailRecords.
  ///
  /// In zh, this message translates to:
  /// **'還沒有里程紀錄'**
  String get mileageNoRailRecords;

  /// No description provided for @mileageRailRecords.
  ///
  /// In zh, this message translates to:
  /// **'搭乘紀錄'**
  String get mileageRailRecords;

  /// No description provided for @mileageNoFlightRecords.
  ///
  /// In zh, this message translates to:
  /// **'還沒有航空紀錄'**
  String get mileageNoFlightRecords;

  /// No description provided for @mileageFlightRecords.
  ///
  /// In zh, this message translates to:
  /// **'航班紀錄'**
  String get mileageFlightRecords;

  /// No description provided for @mileageScanTicketQr.
  ///
  /// In zh, this message translates to:
  /// **'掃描車票 QR'**
  String get mileageScanTicketQr;

  /// No description provided for @metroTitle.
  ///
  /// In zh, this message translates to:
  /// **'捷運'**
  String get metroTitle;

  /// No description provided for @metroTabMap.
  ///
  /// In zh, this message translates to:
  /// **'路線圖'**
  String get metroTabMap;

  /// No description provided for @metroTabPlan.
  ///
  /// In zh, this message translates to:
  /// **'路線規劃'**
  String get metroTabPlan;

  /// No description provided for @metroTabLines.
  ///
  /// In zh, this message translates to:
  /// **'路線資訊'**
  String get metroTabLines;

  /// No description provided for @metroTabPlanEmpty.
  ///
  /// In zh, this message translates to:
  /// **'選擇起訖'**
  String get metroTabPlanEmpty;

  /// No description provided for @metroPickRest.
  ///
  /// In zh, this message translates to:
  /// **'再選一站'**
  String get metroPickRest;

  /// No description provided for @metroRefresh.
  ///
  /// In zh, this message translates to:
  /// **'重新整理'**
  String get metroRefresh;

  /// No description provided for @metroSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜尋站名或站碼'**
  String get metroSearchHint;

  /// No description provided for @metroClear.
  ///
  /// In zh, this message translates to:
  /// **'清除'**
  String get metroClear;

  /// No description provided for @metroAllLines.
  ///
  /// In zh, this message translates to:
  /// **'全部路線'**
  String get metroAllLines;

  /// No description provided for @metroRetry.
  ///
  /// In zh, this message translates to:
  /// **'重試'**
  String get metroRetry;

  /// No description provided for @metroLoading.
  ///
  /// In zh, this message translates to:
  /// **'載入中…'**
  String get metroLoading;

  /// No description provided for @metroEmptyStations.
  ///
  /// In zh, this message translates to:
  /// **'找不到符合的車站'**
  String get metroEmptyStations;

  /// No description provided for @metroEmptySystem.
  ///
  /// In zh, this message translates to:
  /// **'此系統目前沒有資料'**
  String get metroEmptySystem;

  /// No description provided for @metroZoomIn.
  ///
  /// In zh, this message translates to:
  /// **'放大'**
  String get metroZoomIn;

  /// No description provided for @metroZoomOut.
  ///
  /// In zh, this message translates to:
  /// **'縮小'**
  String get metroZoomOut;

  /// No description provided for @metroResetView.
  ///
  /// In zh, this message translates to:
  /// **'重置視角'**
  String get metroResetView;

  /// No description provided for @metroStaleBanner.
  ///
  /// In zh, this message translates to:
  /// **'無法更新，目前顯示本機快取資料'**
  String get metroStaleBanner;

  /// No description provided for @metroGeometryLoading.
  ///
  /// In zh, this message translates to:
  /// **'路線圖幾何載入中…'**
  String get metroGeometryLoading;

  /// No description provided for @metroGeometryFallback.
  ///
  /// In zh, this message translates to:
  /// **'路線幾何載入失敗，改以車站連線顯示'**
  String get metroGeometryFallback;

  /// No description provided for @metroStationsNoPosition.
  ///
  /// In zh, this message translates to:
  /// **'此系統沒有車站座標，無法繪製路線圖'**
  String get metroStationsNoPosition;

  /// No description provided for @metroOpenPlanHint.
  ///
  /// In zh, this message translates to:
  /// **'點此查看路線規劃'**
  String get metroOpenPlanHint;

  /// No description provided for @metroSystem.
  ///
  /// In zh, this message translates to:
  /// **'營運系統'**
  String get metroSystem;

  /// No description provided for @metroCoverShape.
  ///
  /// In zh, this message translates to:
  /// **'有路線幾何資料（Shape）'**
  String get metroCoverShape;

  /// No description provided for @metroCoverNoShape.
  ///
  /// In zh, this message translates to:
  /// **'沒有路線幾何資料'**
  String get metroCoverNoShape;

  /// No description provided for @metroCoverNoFacility.
  ///
  /// In zh, this message translates to:
  /// **'此系統沒有車站設施資料'**
  String get metroCoverNoFacility;

  /// No description provided for @metroCoverNoTransfer.
  ///
  /// In zh, this message translates to:
  /// **'此系統沒有轉乘或接駁資料'**
  String get metroCoverNoTransfer;

  /// No description provided for @metroAddress.
  ///
  /// In zh, this message translates to:
  /// **'地址'**
  String get metroAddress;

  /// No description provided for @metroSetStart.
  ///
  /// In zh, this message translates to:
  /// **'設為起點'**
  String get metroSetStart;

  /// No description provided for @metroSetEnd.
  ///
  /// In zh, this message translates to:
  /// **'設為終點'**
  String get metroSetEnd;

  /// No description provided for @metroTransferStation.
  ///
  /// In zh, this message translates to:
  /// **'轉乘站'**
  String get metroTransferStation;

  /// No description provided for @metroDirections.
  ///
  /// In zh, this message translates to:
  /// **'行經路線與方向'**
  String get metroDirections;

  /// No description provided for @metroStartPoint.
  ///
  /// In zh, this message translates to:
  /// **'起點'**
  String get metroStartPoint;

  /// No description provided for @metroEndPoint.
  ///
  /// In zh, this message translates to:
  /// **'終點'**
  String get metroEndPoint;

  /// No description provided for @metroPickStart.
  ///
  /// In zh, this message translates to:
  /// **'選擇起點'**
  String get metroPickStart;

  /// No description provided for @metroPickEnd.
  ///
  /// In zh, this message translates to:
  /// **'選擇終點'**
  String get metroPickEnd;

  /// No description provided for @metroSwap.
  ///
  /// In zh, this message translates to:
  /// **'對調起訖點'**
  String get metroSwap;

  /// No description provided for @metroPlanHint.
  ///
  /// In zh, this message translates to:
  /// **'選擇起點與終點，即可查看搭乘路線'**
  String get metroPlanHint;

  /// No description provided for @metroNoRoute.
  ///
  /// In zh, this message translates to:
  /// **'資料中找不到相連的路徑'**
  String get metroNoRoute;

  /// No description provided for @metroQuickPickInterchange.
  ///
  /// In zh, this message translates to:
  /// **'目前系統的轉乘站'**
  String get metroQuickPickInterchange;

  /// No description provided for @metroCrossSystemNote.
  ///
  /// In zh, this message translates to:
  /// **'含跨系統轉乘'**
  String get metroCrossSystemNote;

  /// No description provided for @metroDerivedNote.
  ///
  /// In zh, this message translates to:
  /// **'部分轉乘為依座標推導'**
  String get metroDerivedNote;

  /// No description provided for @metroNoFareNote.
  ///
  /// In zh, this message translates to:
  /// **'資料庫沒有票價與行駛時間，故不顯示'**
  String get metroNoFareNote;

  /// No description provided for @metroShowOnMap.
  ///
  /// In zh, this message translates to:
  /// **'在地圖上查看'**
  String get metroShowOnMap;

  /// No description provided for @metroTransferSection.
  ///
  /// In zh, this message translates to:
  /// **'轉乘'**
  String get metroTransferSection;

  /// No description provided for @metroSameSystemTransfer.
  ///
  /// In zh, this message translates to:
  /// **'系統內轉乘'**
  String get metroSameSystemTransfer;

  /// No description provided for @metroCrossSystemTransfer.
  ///
  /// In zh, this message translates to:
  /// **'跨系統轉乘'**
  String get metroCrossSystemTransfer;

  /// No description provided for @metroCandidateLink.
  ///
  /// In zh, this message translates to:
  /// **'可能可轉乘（資料未明列）'**
  String get metroCandidateLink;

  /// No description provided for @metroDerivedLink.
  ///
  /// In zh, this message translates to:
  /// **'依座標推導'**
  String get metroDerivedLink;

  /// No description provided for @metroSqlLink.
  ///
  /// In zh, this message translates to:
  /// **'資料明列'**
  String get metroSqlLink;

  /// No description provided for @metroOnSite.
  ///
  /// In zh, this message translates to:
  /// **'站內轉乘'**
  String get metroOnSite;

  /// No description provided for @metroNoTransferLinks.
  ///
  /// In zh, this message translates to:
  /// **'資料中沒有此站的捷運轉乘'**
  String get metroNoTransferLinks;

  /// No description provided for @metroFacilities.
  ///
  /// In zh, this message translates to:
  /// **'車站設施'**
  String get metroFacilities;

  /// No description provided for @metroNoFacilityData.
  ///
  /// In zh, this message translates to:
  /// **'此站沒有設施資料'**
  String get metroNoFacilityData;

  /// No description provided for @metroNoneListed.
  ///
  /// In zh, this message translates to:
  /// **'資料中未列出'**
  String get metroNoneListed;

  /// No description provided for @metroElevators.
  ///
  /// In zh, this message translates to:
  /// **'電梯'**
  String get metroElevators;

  /// No description provided for @metroInfoSpots.
  ///
  /// In zh, this message translates to:
  /// **'詢問處'**
  String get metroInfoSpots;

  /// No description provided for @metroDrinkingFountains.
  ///
  /// In zh, this message translates to:
  /// **'飲水機'**
  String get metroDrinkingFountains;

  /// No description provided for @metroToilets.
  ///
  /// In zh, this message translates to:
  /// **'廁所'**
  String get metroToilets;

  /// No description provided for @metroStationMaps.
  ///
  /// In zh, this message translates to:
  /// **'車站圖'**
  String get metroStationMaps;

  /// No description provided for @metroInteriorMaps.
  ///
  /// In zh, this message translates to:
  /// **'站內圖'**
  String get metroInteriorMaps;

  /// No description provided for @metroOtherAccess.
  ///
  /// In zh, this message translates to:
  /// **'其他接駁'**
  String get metroOtherAccess;

  /// No description provided for @metroLineCountLabel.
  ///
  /// In zh, this message translates to:
  /// **'{n} 條路線'**
  String metroLineCountLabel(int n);

  /// No description provided for @metroStationCountLabel.
  ///
  /// In zh, this message translates to:
  /// **'{n} 站'**
  String metroStationCountLabel(int n);

  /// No description provided for @metroCoverFacility.
  ///
  /// In zh, this message translates to:
  /// **'{n} / {total} 站有設施資料'**
  String metroCoverFacility(int n, int total);

  /// No description provided for @metroCoverTransfer.
  ///
  /// In zh, this message translates to:
  /// **'{n} 站有接駁與轉乘說明'**
  String metroCoverTransfer(int n);

  /// No description provided for @metroCoverCandidates.
  ///
  /// In zh, this message translates to:
  /// **'另有 {n} 處可能的跨系統轉乘，資料未明列'**
  String metroCoverCandidates(int n);

  /// No description provided for @metroDataVersion.
  ///
  /// In zh, this message translates to:
  /// **'資料版本 {v}'**
  String metroDataVersion(String v);

  /// No description provided for @metroTowards.
  ///
  /// In zh, this message translates to:
  /// **'往 {terminal}'**
  String metroTowards(String terminal);

  /// No description provided for @metroRouteSummary.
  ///
  /// In zh, this message translates to:
  /// **'搭乘 {stops} 站 · 轉乘 {transfers} 次'**
  String metroRouteSummary(int stops, int transfers);

  /// No description provided for @metroRouteSummaryShort.
  ///
  /// In zh, this message translates to:
  /// **'{stops} 站 · 轉 {transfers}'**
  String metroRouteSummaryShort(int stops, int transfers);

  /// No description provided for @metroLegLabel.
  ///
  /// In zh, this message translates to:
  /// **'{stops} 站'**
  String metroLegLabel(int stops);

  /// No description provided for @metroIntermediateStops.
  ///
  /// In zh, this message translates to:
  /// **'途經 {n} 站'**
  String metroIntermediateStops(int n);

  /// No description provided for @metroTransferAt.
  ///
  /// In zh, this message translates to:
  /// **'在 {name} 站內轉乘'**
  String metroTransferAt(String name);

  /// No description provided for @metroDistanceM.
  ///
  /// In zh, this message translates to:
  /// **'相距約 {m} 公尺'**
  String metroDistanceM(int m);

  /// No description provided for @metroFloor.
  ///
  /// In zh, this message translates to:
  /// **'樓層 {f}'**
  String metroFloor(String f);

  /// No description provided for @metroErrorTimeout.
  ///
  /// In zh, this message translates to:
  /// **'連線逾時，請稍後再試'**
  String get metroErrorTimeout;

  /// No description provided for @metroErrorNetwork.
  ///
  /// In zh, this message translates to:
  /// **'無法連線到伺服器，請檢查網路'**
  String get metroErrorNetwork;

  /// No description provided for @metroErrorServer.
  ///
  /// In zh, this message translates to:
  /// **'伺服器發生問題，請稍後再試'**
  String get metroErrorServer;

  /// No description provided for @metroErrorFormat.
  ///
  /// In zh, this message translates to:
  /// **'資料格式錯誤'**
  String get metroErrorFormat;

  /// No description provided for @metroErrorUnknown.
  ///
  /// In zh, this message translates to:
  /// **'發生未知錯誤'**
  String get metroErrorUnknown;

  /// No description provided for @metroCoverageFacility.
  ///
  /// In zh, this message translates to:
  /// **'設施資料 {facility}/{total} 站'**
  String metroCoverageFacility(int facility, int total);

  /// No description provided for @metroCoverageTransfer.
  ///
  /// In zh, this message translates to:
  /// **'轉乘資料 {transfer} 站'**
  String metroCoverageTransfer(int transfer);

  /// No description provided for @metroCoverageHasMap.
  ///
  /// In zh, this message translates to:
  /// **'有路線圖'**
  String get metroCoverageHasMap;

  /// No description provided for @metroCoverageNoMap.
  ///
  /// In zh, this message translates to:
  /// **'無路線圖'**
  String get metroCoverageNoMap;

  /// No description provided for @metroMergedNote.
  ///
  /// In zh, this message translates to:
  /// **'同一個實體站，站碼 {codes} 已合併顯示'**
  String metroMergedNote(String codes);

  /// No description provided for @metroInterchangeLines.
  ///
  /// In zh, this message translates to:
  /// **'可在本站轉乘：{lines}'**
  String metroInterchangeLines(String lines);

  /// No description provided for @metroModeRail.
  ///
  /// In zh, this message translates to:
  /// **'鐵路'**
  String get metroModeRail;

  /// No description provided for @metroModeBus.
  ///
  /// In zh, this message translates to:
  /// **'公車'**
  String get metroModeBus;

  /// No description provided for @metroModeBike.
  ///
  /// In zh, this message translates to:
  /// **'單車'**
  String get metroModeBike;

  /// No description provided for @metroModeParking.
  ///
  /// In zh, this message translates to:
  /// **'停車'**
  String get metroModeParking;

  /// No description provided for @metroModeAirport.
  ///
  /// In zh, this message translates to:
  /// **'機場'**
  String get metroModeAirport;

  /// No description provided for @metroBoardTitle.
  ///
  /// In zh, this message translates to:
  /// **'列車資訊'**
  String get metroBoardTitle;

  /// No description provided for @metroBoardLive.
  ///
  /// In zh, this message translates to:
  /// **'即時到站'**
  String get metroBoardLive;

  /// No description provided for @metroBoardScheduled.
  ///
  /// In zh, this message translates to:
  /// **'預定時刻（非即時資料）'**
  String get metroBoardScheduled;

  /// No description provided for @metroBoardLiveNotProvided.
  ///
  /// In zh, this message translates to:
  /// **'此系統未提供即時到站資料'**
  String get metroBoardLiveNotProvided;

  /// No description provided for @metroBoardNoLiveNow.
  ///
  /// In zh, this message translates to:
  /// **'暫無即時資料'**
  String get metroBoardNoLiveNow;

  /// No description provided for @metroBoardNoData.
  ///
  /// In zh, this message translates to:
  /// **'暫無列車資訊'**
  String get metroBoardNoData;

  /// No description provided for @metroBoardLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法載入列車資訊'**
  String get metroBoardLoadFailed;

  /// LiveBoard UpdateTime（HH:mm）
  ///
  /// In zh, this message translates to:
  /// **'即時資訊更新於 {time}'**
  String metroBoardLiveUpdatedAt(String time);

  /// No description provided for @metroBoardFetchedAt.
  ///
  /// In zh, this message translates to:
  /// **'資料取得於 {time}'**
  String metroBoardFetchedAt(String time);

  /// No description provided for @metroBoardMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分鐘'**
  String metroBoardMinutes(int minutes);

  /// No description provided for @metroBoardArriving.
  ///
  /// In zh, this message translates to:
  /// **'即將進站'**
  String get metroBoardArriving;

  /// No description provided for @metroBoardTowards.
  ///
  /// In zh, this message translates to:
  /// **'往 {destination}'**
  String metroBoardTowards(String destination);

  /// No description provided for @metroBoardDepartsAt.
  ///
  /// In zh, this message translates to:
  /// **'{time} 發車'**
  String metroBoardDepartsAt(String time);

  /// No description provided for @metroStatusNotYetDeparted.
  ///
  /// In zh, this message translates to:
  /// **'尚未發車'**
  String get metroStatusNotYetDeparted;

  /// No description provided for @metroStatusNotStopping.
  ///
  /// In zh, this message translates to:
  /// **'交管不停靠'**
  String get metroStatusNotStopping;

  /// No description provided for @metroStatusLastTrainPassed.
  ///
  /// In zh, this message translates to:
  /// **'末班車已過'**
  String get metroStatusLastTrainPassed;

  /// No description provided for @metroStatusNotOperatingToday.
  ///
  /// In zh, this message translates to:
  /// **'今日未營運'**
  String get metroStatusNotOperatingToday;

  /// No description provided for @metroStatusNormal.
  ///
  /// In zh, this message translates to:
  /// **'正常營運'**
  String get metroStatusNormal;

  /// No description provided for @metroBoardFirstLast.
  ///
  /// In zh, this message translates to:
  /// **'首末班車'**
  String get metroBoardFirstLast;

  /// No description provided for @metroBoardHeadway.
  ///
  /// In zh, this message translates to:
  /// **'預估等候 {min}–{max} 分鐘（依預定班距）'**
  String metroBoardHeadway(int min, int max);

  /// No description provided for @metroBoardExits.
  ///
  /// In zh, this message translates to:
  /// **'出入口'**
  String get metroBoardExits;

  /// No description provided for @metroExitElevator.
  ///
  /// In zh, this message translates to:
  /// **'電梯'**
  String get metroExitElevator;

  /// No description provided for @metroExitEscalator.
  ///
  /// In zh, this message translates to:
  /// **'電扶梯'**
  String get metroExitEscalator;

  /// No description provided for @metroExitStairs.
  ///
  /// In zh, this message translates to:
  /// **'樓梯'**
  String get metroExitStairs;

  /// No description provided for @metroStationCoordinates.
  ///
  /// In zh, this message translates to:
  /// **'座標 {lat}, {lng}'**
  String metroStationCoordinates(String lat, String lng);

  /// No description provided for @metroDistanceFromYou.
  ///
  /// In zh, this message translates to:
  /// **'距離你 {distance}'**
  String metroDistanceFromYou(String distance);

  /// No description provided for @metroTabNearby.
  ///
  /// In zh, this message translates to:
  /// **'附近'**
  String get metroTabNearby;

  /// No description provided for @metroNearbyNearest.
  ///
  /// In zh, this message translates to:
  /// **'最近的捷運站'**
  String get metroNearbyNearest;

  /// No description provided for @metroNearbyOthers.
  ///
  /// In zh, this message translates to:
  /// **'附近其他車站'**
  String get metroNearbyOthers;

  /// No description provided for @metroNearbyRelocate.
  ///
  /// In zh, this message translates to:
  /// **'重新定位'**
  String get metroNearbyRelocate;

  /// No description provided for @metroNearbyNone.
  ///
  /// In zh, this message translates to:
  /// **'20 公里內沒有捷運站'**
  String get metroNearbyNone;

  /// No description provided for @metroNearbyPrompt.
  ///
  /// In zh, this message translates to:
  /// **'允許定位以找出最近的捷運站'**
  String get metroNearbyPrompt;

  /// No description provided for @distanceMeters.
  ///
  /// In zh, this message translates to:
  /// **'{value} 公尺'**
  String distanceMeters(String value);

  /// No description provided for @distanceKilometers.
  ///
  /// In zh, this message translates to:
  /// **'{value} 公里'**
  String distanceKilometers(String value);

  /// No description provided for @locationLocating.
  ///
  /// In zh, this message translates to:
  /// **'定位中…'**
  String get locationLocating;

  /// No description provided for @locationUpdated.
  ///
  /// In zh, this message translates to:
  /// **'已更新目前位置'**
  String get locationUpdated;

  /// No description provided for @locationTimeout.
  ///
  /// In zh, this message translates to:
  /// **'定位逾時，請稍後再試'**
  String get locationTimeout;

  /// No description provided for @locationLowAccuracy.
  ///
  /// In zh, this message translates to:
  /// **'定位精度不足（約 {meters} 公尺）'**
  String locationLowAccuracy(String meters);

  /// No description provided for @locationUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'目前無法取得位置'**
  String get locationUnavailable;

  /// No description provided for @locationOpenSettings.
  ///
  /// In zh, this message translates to:
  /// **'開啟設定'**
  String get locationOpenSettings;

  /// No description provided for @locationPermissionRationale.
  ///
  /// In zh, this message translates to:
  /// **'台灣通需要你的位置來顯示附近車站與判斷所在城市。'**
  String get locationPermissionRationale;

  /// No description provided for @mapLocateMe.
  ///
  /// In zh, this message translates to:
  /// **'定位到目前位置'**
  String get mapLocateMe;

  /// No description provided for @cityAutoSwitched.
  ///
  /// In zh, this message translates to:
  /// **'已依目前位置切換到{city}'**
  String cityAutoSwitched(String city);

  /// No description provided for @settingsCityAutoDetect.
  ///
  /// In zh, this message translates to:
  /// **'依位置自動切換城市'**
  String get settingsCityAutoDetect;

  /// No description provided for @settingsCityAutoDetectHint.
  ///
  /// In zh, this message translates to:
  /// **'到另一個縣市時自動更新；手動選擇的城市在本次使用期間優先'**
  String get settingsCityAutoDetectHint;

  /// No description provided for @startupLoadFailedTitle.
  ///
  /// In zh, this message translates to:
  /// **'無法讀取啟動設定'**
  String get startupLoadFailedTitle;

  /// No description provided for @startupLoadFailedBody.
  ///
  /// In zh, this message translates to:
  /// **'請確認儲存空間或網路已恢復後重試。'**
  String get startupLoadFailedBody;

  /// No description provided for @metroNoLiveInfo.
  ///
  /// In zh, this message translates to:
  /// **'暫無即時資訊'**
  String get metroNoLiveInfo;

  /// No description provided for @metroLiveTag.
  ///
  /// In zh, this message translates to:
  /// **'即時'**
  String get metroLiveTag;

  /// No description provided for @metroScheduledTag.
  ///
  /// In zh, this message translates to:
  /// **'預定'**
  String get metroScheduledTag;

  /// No description provided for @metroCatalogLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法載入捷運車站資料'**
  String get metroCatalogLoadFailed;

  /// 附近捷運卡片：方向與等候時間，例如「往南港展覽館　3 分鐘」
  ///
  /// In zh, this message translates to:
  /// **'{destination}　{wait}'**
  String nearbyMetroNextTrain(String destination, String wait);

  /// 捷運班距上下限相同時的預估等候時間
  ///
  /// In zh, this message translates to:
  /// **'預估等候 {minutes} 分鐘（依預定班距）'**
  String metroBoardHeadwayExact(int minutes);

  /// No description provided for @errorNetwork.
  ///
  /// In zh, this message translates to:
  /// **'無法連線，請檢查網路後重試。'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In zh, this message translates to:
  /// **'連線逾時，請稍後再試。'**
  String get errorTimeout;

  /// No description provided for @errorAuth.
  ///
  /// In zh, this message translates to:
  /// **'資料服務驗證失敗，請稍後再試。'**
  String get errorAuth;

  /// No description provided for @errorServer.
  ///
  /// In zh, this message translates to:
  /// **'伺服器暫時無法回應，請稍後再試。'**
  String get errorServer;

  /// No description provided for @errorNotFound.
  ///
  /// In zh, this message translates to:
  /// **'找不到相關資料。'**
  String get errorNotFound;

  /// No description provided for @errorRateLimited.
  ///
  /// In zh, this message translates to:
  /// **'查詢太頻繁，請稍候再試。'**
  String get errorRateLimited;

  /// No description provided for @errorParse.
  ///
  /// In zh, this message translates to:
  /// **'資料格式異常，請稍後再試。'**
  String get errorParse;

  /// No description provided for @errorCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消。'**
  String get errorCancelled;

  /// No description provided for @errorUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'此功能目前不支援這個地區或資料。'**
  String get errorUnsupported;

  /// No description provided for @errorUnknown.
  ///
  /// In zh, this message translates to:
  /// **'發生問題，請稍後再試。'**
  String get errorUnknown;

  /// No description provided for @trafficFreewayLiveEvents.
  ///
  /// In zh, this message translates to:
  /// **'國道即時事件'**
  String get trafficFreewayLiveEvents;

  /// 查看全部項目，附總數
  ///
  /// In zh, this message translates to:
  /// **'查看全部（{count}）'**
  String commonViewAllCount(int count);

  /// No description provided for @commonOpenLinkFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法開啟連結，請稍後再試。'**
  String get commonOpenLinkFailed;

  /// No description provided for @codePushReadyMessage.
  ///
  /// In zh, this message translates to:
  /// **'已下載新的更新，重新啟動 App 即可套用'**
  String get codePushReadyMessage;

  /// No description provided for @codePushRestartNow.
  ///
  /// In zh, this message translates to:
  /// **'重新啟動'**
  String get codePushRestartNow;

  /// No description provided for @codePushRestartFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法自動重新啟動，請手動關閉 App 後再開啟'**
  String get codePushRestartFailed;

  /// 設定頁顯示目前的 Shorebird 修補編號
  ///
  /// In zh, this message translates to:
  /// **'熱更新修補：#{patch}'**
  String codePushPatchNumber(int patch);

  /// No description provided for @codePushDownloading.
  ///
  /// In zh, this message translates to:
  /// **'正在下載熱更新…'**
  String get codePushDownloading;

  /// No description provided for @nearbyFastestTab.
  ///
  /// In zh, this message translates to:
  /// **'最快'**
  String get nearbyFastestTab;

  /// No description provided for @nearbyFastestTitle.
  ///
  /// In zh, this message translates to:
  /// **'最快能搭上'**
  String get nearbyFastestTitle;

  /// No description provided for @nearbyFastestModeBus.
  ///
  /// In zh, this message translates to:
  /// **'公車'**
  String get nearbyFastestModeBus;

  /// No description provided for @nearbyFastestModeMetro.
  ///
  /// In zh, this message translates to:
  /// **'捷運'**
  String get nearbyFastestModeMetro;

  /// No description provided for @nearbyFastestModeTra.
  ///
  /// In zh, this message translates to:
  /// **'臺鐵'**
  String get nearbyFastestModeTra;

  /// No description provided for @nearbyFastestModeThsr.
  ///
  /// In zh, this message translates to:
  /// **'高鐵'**
  String get nearbyFastestModeThsr;

  /// No description provided for @nearbyFastestDue.
  ///
  /// In zh, this message translates to:
  /// **'進站中'**
  String get nearbyFastestDue;

  /// 距離車子到站還有幾分鐘
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分'**
  String nearbyFastestMinutes(int minutes);

  /// No description provided for @nearbyFastestLeaveNow.
  ///
  /// In zh, this message translates to:
  /// **'現在出發'**
  String get nearbyFastestLeaveNow;

  /// 最晚幾分鐘內要出門才搭得上
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分鐘內出發'**
  String nearbyFastestLeaveWithin(int minutes);

  /// 走到車站的估計時間
  ///
  /// In zh, this message translates to:
  /// **'步行約 {minutes} 分'**
  String nearbyFastestWalk(int minutes);

  /// 班車的終點站
  ///
  /// In zh, this message translates to:
  /// **'往 {destination}'**
  String nearbyFastestToward(String destination);

  /// No description provided for @nearbyFastestLive.
  ///
  /// In zh, this message translates to:
  /// **'即時'**
  String get nearbyFastestLive;

  /// No description provided for @nearbyFastestScheduled.
  ///
  /// In zh, this message translates to:
  /// **'時刻表'**
  String get nearbyFastestScheduled;

  /// 臺鐵誤點分鐘數
  ///
  /// In zh, this message translates to:
  /// **'誤點 {minutes} 分'**
  String nearbyFastestDelay(int minutes);

  /// No description provided for @nearbyFastestEmpty.
  ///
  /// In zh, this message translates to:
  /// **'步行 1.5 公里內，90 分鐘內沒有能搭上的班次'**
  String get nearbyFastestEmpty;

  /// 列出取得失敗的交通工具
  ///
  /// In zh, this message translates to:
  /// **'部分資料暫時無法取得：{modes}'**
  String nearbyFastestPartial(String modes);

  /// No description provided for @nearbyFastestNoLocation.
  ///
  /// In zh, this message translates to:
  /// **'需要定位才能找出最快能搭上的車'**
  String get nearbyFastestNoLocation;

  /// 資料更新時間（HH:mm）
  ///
  /// In zh, this message translates to:
  /// **'更新於 {time}'**
  String nearbyFastestUpdated(String time);

  /// No description provided for @nearbyFastestHint.
  ///
  /// In zh, this message translates to:
  /// **'已扣除步行時間；只列出走過去還來得及的班次'**
  String get nearbyFastestHint;

  /// No description provided for @homeWidgetTitle.
  ///
  /// In zh, this message translates to:
  /// **'收藏站牌'**
  String get homeWidgetTitle;

  /// 小工具資料更新時間（HH:mm）
  ///
  /// In zh, this message translates to:
  /// **'更新 {time}'**
  String homeWidgetUpdated(String time);

  /// No description provided for @homeWidgetEmpty.
  ///
  /// In zh, this message translates to:
  /// **'在 App 中收藏公車站牌後，這裡會顯示到站時間'**
  String get homeWidgetEmpty;

  /// No description provided for @homeWidgetStale.
  ///
  /// In zh, this message translates to:
  /// **'暫時無法更新，顯示上次資料'**
  String get homeWidgetStale;

  /// No description provided for @homeWidgetFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法取得到站資料，請點更新重試'**
  String get homeWidgetFailed;

  /// No description provided for @homeWidgetNoDeparture.
  ///
  /// In zh, this message translates to:
  /// **'目前沒有班次'**
  String get homeWidgetNoDeparture;

  /// No description provided for @homeWidgetStopFailed.
  ///
  /// In zh, this message translates to:
  /// **'這站暫時無法取得'**
  String get homeWidgetStopFailed;

  /// No description provided for @busReminderLeadTitle.
  ///
  /// In zh, this message translates to:
  /// **'要在到站前幾分鐘提醒？'**
  String get busReminderLeadTitle;

  /// 上車提醒的提前時間選項
  ///
  /// In zh, this message translates to:
  /// **'到站前 {minutes} 分鐘'**
  String busReminderLeadOption(int minutes);

  /// 上車提醒設定成功
  ///
  /// In zh, this message translates to:
  /// **'已設定：{stop}，到站前 {minutes} 分鐘提醒'**
  String busReminderSetLead(String stop, int minutes);

  /// No description provided for @alightingOptionTitle.
  ///
  /// In zh, this message translates to:
  /// **'下車提醒'**
  String get alightingOptionTitle;

  /// No description provided for @alightingOptionSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'坐車時用定位，接近這站時提醒你下車'**
  String get alightingOptionSubtitle;

  /// No description provided for @alightingCancelOptionTitle.
  ///
  /// In zh, this message translates to:
  /// **'取消下車提醒'**
  String get alightingCancelOptionTitle;

  /// 進行中的下車提醒目的地
  ///
  /// In zh, this message translates to:
  /// **'目前提醒：{stop}'**
  String alightingCancelOptionSubtitle(String stop);

  /// 下車提醒開始
  ///
  /// In zh, this message translates to:
  /// **'已開始下車提醒：{stop}'**
  String alightingStarted(String stop);

  /// No description provided for @alightingCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get alightingCancel;

  /// No description provided for @alightingCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消下車提醒'**
  String get alightingCancelled;

  /// No description provided for @alightingPermissionDenied.
  ///
  /// In zh, this message translates to:
  /// **'需要定位權限才能使用下車提醒'**
  String get alightingPermissionDenied;

  /// No description provided for @alightingNoPosition.
  ///
  /// In zh, this message translates to:
  /// **'這個站牌沒有座標，無法使用下車提醒'**
  String get alightingNoPosition;

  /// No description provided for @alightingFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法開始下車提醒，請稍後再試'**
  String get alightingFailed;

  /// No description provided for @alightingServiceTitle.
  ///
  /// In zh, this message translates to:
  /// **'下車提醒進行中'**
  String get alightingServiceTitle;

  /// 下車提醒前景服務通知內容
  ///
  /// In zh, this message translates to:
  /// **'目的地：{stop}（接近時會提醒你）'**
  String alightingServiceText(String stop);

  /// No description provided for @alightingChannelName.
  ///
  /// In zh, this message translates to:
  /// **'下車提醒'**
  String get alightingChannelName;

  /// No description provided for @alightingTitle.
  ///
  /// In zh, this message translates to:
  /// **'準備下車'**
  String get alightingTitle;

  /// 下車提醒通知內容
  ///
  /// In zh, this message translates to:
  /// **'快到 {stop} 了，請準備下車。'**
  String alightingBody(String stop);

  /// No description provided for @homeWidgetApprox.
  ///
  /// In zh, this message translates to:
  /// **'約'**
  String get homeWidgetApprox;

  /// No description provided for @homeWidgetNearbyTitle.
  ///
  /// In zh, this message translates to:
  /// **'附近最快'**
  String get homeWidgetNearbyTitle;

  /// 小工具使用的位置取得時間（{time} 由原生端填入）
  ///
  /// In zh, this message translates to:
  /// **'位置 {time}'**
  String homeWidgetNearbyLocation(String time);

  /// No description provided for @homeWidgetNearbyNoLocation.
  ///
  /// In zh, this message translates to:
  /// **'打開 App 取得位置後，這裡會顯示附近最快能搭上的車'**
  String get homeWidgetNearbyNoLocation;

  /// No description provided for @homeWidgetNearbyEmpty.
  ///
  /// In zh, this message translates to:
  /// **'步行可到的範圍內，90 分鐘內沒有能搭上的班次'**
  String get homeWidgetNearbyEmpty;

  /// No description provided for @favoriteStationAdd.
  ///
  /// In zh, this message translates to:
  /// **'加入收藏'**
  String get favoriteStationAdd;

  /// No description provided for @favoriteStationRemove.
  ///
  /// In zh, this message translates to:
  /// **'取消收藏'**
  String get favoriteStationRemove;

  /// 收藏車站成功
  ///
  /// In zh, this message translates to:
  /// **'已加入收藏：{name}（桌面小工具「收藏站牌」會顯示）'**
  String favoriteStationAdded(String name);

  /// 取消收藏車站
  ///
  /// In zh, this message translates to:
  /// **'已取消收藏：{name}'**
  String favoriteStationRemoved(String name);

  /// No description provided for @favoriteStationFailed.
  ///
  /// In zh, this message translates to:
  /// **'收藏失敗，請稍後再試'**
  String get favoriteStationFailed;

  /// No description provided for @hsrStationTitle.
  ///
  /// In zh, this message translates to:
  /// **'高鐵{station}站'**
  String hsrStationTitle(String station);

  /// No description provided for @hsrStationEmpty.
  ///
  /// In zh, this message translates to:
  /// **'今天這一站已經沒有班次了'**
  String get hsrStationEmpty;

  /// No description provided for @hsrStationFootnote.
  ///
  /// In zh, this message translates to:
  /// **'依高鐵當日時刻表，實際以車站公告為準'**
  String get hsrStationFootnote;

  /// No description provided for @hsrStationTrainNo.
  ///
  /// In zh, this message translates to:
  /// **'車次 {trainNo}'**
  String hsrStationTrainNo(String trainNo);

  /// 距離發車的分鐘數
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分'**
  String hsrStationMinutes(int minutes);

  /// No description provided for @hsrDirectionSouth.
  ///
  /// In zh, this message translates to:
  /// **'南下'**
  String get hsrDirectionSouth;

  /// No description provided for @hsrDirectionNorth.
  ///
  /// In zh, this message translates to:
  /// **'北上'**
  String get hsrDirectionNorth;

  /// No description provided for @hsrStationOpen.
  ///
  /// In zh, this message translates to:
  /// **'查看本站時刻'**
  String get hsrStationOpen;

  /// No description provided for @nearbyHsrEmpty.
  ///
  /// In zh, this message translates to:
  /// **'附近 60 公里內沒有高鐵站'**
  String get nearbyHsrEmpty;

  /// No description provided for @parkingLiveUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'即時剩餘車位暫時無法取得，先顯示停車場資料'**
  String get parkingLiveUnavailable;

  /// 充電站目前空閒的充電槍數／有即時資料的總槍數
  ///
  /// In zh, this message translates to:
  /// **'空槍 {available}／{total}'**
  String evAvailableCount(int available, int total);

  /// No description provided for @evAllBusy.
  ///
  /// In zh, this message translates to:
  /// **'全部使用中'**
  String get evAllBusy;

  /// No description provided for @evAllOffline.
  ///
  /// In zh, this message translates to:
  /// **'暫停服務'**
  String get evAllOffline;

  /// No description provided for @evNoLive.
  ///
  /// In zh, this message translates to:
  /// **'無即時資訊'**
  String get evNoLive;

  /// No description provided for @evOnlyAvailable.
  ///
  /// In zh, this message translates to:
  /// **'只看有空槍'**
  String get evOnlyAvailable;

  /// No description provided for @evAvailabilityUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'即時空槍資訊暫時無法取得，先顯示充電站資料'**
  String get evAvailabilityUnavailable;

  /// AppFavoriteButton：尚未收藏時的按鈕說明
  ///
  /// In zh, this message translates to:
  /// **'加入收藏'**
  String get dsFavoriteAdd;

  /// AppFavoriteButton：已收藏時的按鈕說明
  ///
  /// In zh, this message translates to:
  /// **'取消收藏'**
  String get dsFavoriteRemove;

  /// AppQuantityStepper：加一
  ///
  /// In zh, this message translates to:
  /// **'增加'**
  String get dsStepperIncrease;

  /// AppQuantityStepper：減一
  ///
  /// In zh, this message translates to:
  /// **'減少'**
  String get dsStepperDecrease;

  /// AppProgressSteps：目前步驟（螢幕閱讀器）
  ///
  /// In zh, this message translates to:
  /// **'第 {current} 步，共 {total} 步'**
  String dsStepProgress(int current, int total);

  /// AppProgressSteps：已完成步驟（螢幕閱讀器）
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get dsStepDone;

  /// 行程時間（分鐘）
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分鐘'**
  String dsDurationMinutes(int minutes);

  /// 行程時間（小時＋分鐘）
  ///
  /// In zh, this message translates to:
  /// **'{hours} 小時 {minutes} 分'**
  String dsDurationHoursMinutes(int hours, int minutes);

  /// AppTripSummary：轉乘次數
  ///
  /// In zh, this message translates to:
  /// **'{count, plural, =0{直達} other{轉乘 {count} 次}}'**
  String dsTransferCount(int count);

  /// AppDepartureRow：準點
  ///
  /// In zh, this message translates to:
  /// **'準點'**
  String get dsOnTime;

  /// AppDepartureRow：誤點分鐘
  ///
  /// In zh, this message translates to:
  /// **'晚 {minutes} 分'**
  String dsDelayMinutes(int minutes);

  /// AppDepartureRow：班次取消
  ///
  /// In zh, this message translates to:
  /// **'停駛'**
  String get dsCancelled;

  /// AppDepartureRow／AppTicketCard：月台
  ///
  /// In zh, this message translates to:
  /// **'{platform} 月台'**
  String dsPlatform(String platform);

  /// AppTicketCard：車廂
  ///
  /// In zh, this message translates to:
  /// **'{car} 車'**
  String dsTicketCar(String car);

  /// AppTicketCard：座位
  ///
  /// In zh, this message translates to:
  /// **'{seat} 座位'**
  String dsTicketSeat(String seat);

  /// AppDateTimeBar：以出發時間查詢
  ///
  /// In zh, this message translates to:
  /// **'出發'**
  String get dsDepartAt;

  /// AppDateTimeBar：以抵達時間查詢
  ///
  /// In zh, this message translates to:
  /// **'抵達'**
  String get dsArriveBy;

  /// AppDateTimeBar：回到現在
  ///
  /// In zh, this message translates to:
  /// **'現在'**
  String get dsNow;

  /// AppDateTimeBar：前一天
  ///
  /// In zh, this message translates to:
  /// **'前一天'**
  String get dsPreviousDay;

  /// AppDateTimeBar：後一天
  ///
  /// In zh, this message translates to:
  /// **'後一天'**
  String get dsNextDay;

  /// AppTextField：顯示密碼
  ///
  /// In zh, this message translates to:
  /// **'顯示密碼'**
  String get dsShowPassword;

  /// AppTextField：隱藏密碼
  ///
  /// In zh, this message translates to:
  /// **'隱藏密碼'**
  String get dsHidePassword;

  /// AppYouBikeStationCard：螢幕閱讀器摘要
  ///
  /// In zh, this message translates to:
  /// **'可借 {bikes}，可還 {docks}'**
  String dsYouBikeRentReturn(int bikes, int docks);

  /// AppYouBikeStationCard：YouBike 2.0E 電輔車數量
  ///
  /// In zh, this message translates to:
  /// **'電輔車 {count}'**
  String dsElectricBikes(int count);

  /// 設定頁資料來源說明：地圖（取代已移除的 Google Maps API）
  ///
  /// In zh, this message translates to:
  /// **'• 地圖：台灣通地圖（© OpenStreetMap 貢獻者）'**
  String get settingsDataSourceMap;

  /// AppBadge 朗讀用：項目名稱＋狀態（例如「標準座艙：有座」）
  ///
  /// In zh, this message translates to:
  /// **'{label}：{status}'**
  String dsLabeledStatus(String label, String status);

  /// 車輛清單的預估到站時間（time 已含單位，滿 60 分顯示小時）
  ///
  /// In zh, this message translates to:
  /// **'預估時間：{time}'**
  String busEstimateText(String time);

  /// No description provided for @busFareSelectCity.
  ///
  /// In zh, this message translates to:
  /// **'請先選擇縣市，即可查看該縣市的公車計費方式。'**
  String get busFareSelectCity;

  /// No description provided for @busFarePricingTitle.
  ///
  /// In zh, this message translates to:
  /// **'計費方式'**
  String get busFarePricingTitle;

  /// No description provided for @busFarePricingSection.
  ///
  /// In zh, this message translates to:
  /// **'段次計費：依路線分段收費，跨越分段點需再付一段票。上車或下車收費請依車上標示。'**
  String get busFarePricingSection;

  /// No description provided for @busFarePricingMileage.
  ///
  /// In zh, this message translates to:
  /// **'里程計費：上車先扣基本里程票價，下車再依實際搭乘距離補扣。使用電子票證時上下車都要刷卡。'**
  String get busFarePricingMileage;

  /// No description provided for @busFarePricingStage.
  ///
  /// In zh, this message translates to:
  /// **'區間計費：依上、下車站所在的票價區間收費。使用電子票證時上下車都要刷卡。'**
  String get busFarePricingStage;

  /// No description provided for @busFarePricingOther.
  ///
  /// In zh, this message translates to:
  /// **'本縣市路線的計費方式不一，請以各路線公告為準。'**
  String get busFarePricingOther;

  /// No description provided for @busFarePricingNameSection.
  ///
  /// In zh, this message translates to:
  /// **'段次'**
  String get busFarePricingNameSection;

  /// No description provided for @busFarePricingNameMileage.
  ///
  /// In zh, this message translates to:
  /// **'里程'**
  String get busFarePricingNameMileage;

  /// No description provided for @busFarePricingNameStage.
  ///
  /// In zh, this message translates to:
  /// **'區間'**
  String get busFarePricingNameStage;

  /// 計費方式路線數
  ///
  /// In zh, this message translates to:
  /// **'{name} {count} 條'**
  String busFarePricingCount(String name, int count);

  /// No description provided for @busFarePricingMixed.
  ///
  /// In zh, this message translates to:
  /// **'各計費方式路線數：{list}'**
  String busFarePricingMixed(String list);

  /// No description provided for @busFareListSeparator.
  ///
  /// In zh, this message translates to:
  /// **'、'**
  String get busFareListSeparator;

  /// No description provided for @busFareSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'一段票票價'**
  String get busFareSectionTitle;

  /// No description provided for @busFareCashAdult.
  ///
  /// In zh, this message translates to:
  /// **'全票（現金）'**
  String get busFareCashAdult;

  /// No description provided for @busFareETicketAdult.
  ///
  /// In zh, this message translates to:
  /// **'全票（電子票證）'**
  String get busFareETicketAdult;

  /// No description provided for @busFareETicketStudent.
  ///
  /// In zh, this message translates to:
  /// **'學生（電子票證）'**
  String get busFareETicketStudent;

  /// No description provided for @busFareETicketSenior.
  ///
  /// In zh, this message translates to:
  /// **'敬老（電子票證）'**
  String get busFareETicketSenior;

  /// 票價金額
  ///
  /// In zh, this message translates to:
  /// **'{price} 元'**
  String busFareYuan(int price);

  /// No description provided for @busFareFreeTitle.
  ///
  /// In zh, this message translates to:
  /// **'免費路線'**
  String get busFareFreeTitle;

  /// 免費路線數
  ///
  /// In zh, this message translates to:
  /// **'本縣市有 {count} 條免費公車路線。'**
  String busFareFreeRoutes(int count);

  /// No description provided for @busFareLocalTitle.
  ///
  /// In zh, this message translates to:
  /// **'{city}市民優惠'**
  String busFareLocalTitle(String city);

  /// No description provided for @busFareETicketTitle.
  ///
  /// In zh, this message translates to:
  /// **'電子票證'**
  String get busFareETicketTitle;

  /// No description provided for @busFareETicketBody.
  ///
  /// In zh, this message translates to:
  /// **'可使用悠遊卡（EasyCard）、一卡通（iPASS）、愛金卡（icash 2.0）等電子票證；部分縣市刷卡有轉乘或票價優惠，實際以各縣市公告為準。'**
  String get busFareETicketBody;

  /// No description provided for @busFareNoData.
  ///
  /// In zh, this message translates to:
  /// **'交通部 TDX 目前沒有提供{city}的公車票價資料，請以業者或站牌公告為準。'**
  String busFareNoData(String city);

  /// No description provided for @busFareInterCityBody.
  ///
  /// In zh, this message translates to:
  /// **'公路客運多依搭乘里程或起訖站計價，不同業者與路線票價不同。請在路線頁查看該路線的票價說明，或以業者公告為準。'**
  String get busFareInterCityBody;

  /// 票價資料來源
  ///
  /// In zh, this message translates to:
  /// **'資料來源：交通部 TDX 運輸資料流通服務（{count} 條路線彙整）。'**
  String busFareSource(int count);

  /// No description provided for @busFareDisclaimer.
  ///
  /// In zh, this message translates to:
  /// **'票價可能調整，實際票價以業者與站牌公告為準。'**
  String get busFareDisclaimer;

  /// No description provided for @transferNearbyTitle.
  ///
  /// In zh, this message translates to:
  /// **'附近轉乘'**
  String get transferNearbyTitle;

  /// 附近沒有 YouBike
  ///
  /// In zh, this message translates to:
  /// **'{meters} 公尺內沒有 YouBike 站。'**
  String transferNoBikeNearby(int meters);

  /// No description provided for @transferBikeNoLiveData.
  ///
  /// In zh, this message translates to:
  /// **'暫無即時車位'**
  String get transferBikeNoLiveData;

  /// No description provided for @transferRefresh.
  ///
  /// In zh, this message translates to:
  /// **'重新整理'**
  String get transferRefresh;

  /// No description provided for @transferWalkHere.
  ///
  /// In zh, this message translates to:
  /// **'步行導航到這裡'**
  String get transferWalkHere;

  /// No description provided for @transferNearbyBusTitle.
  ///
  /// In zh, this message translates to:
  /// **'附近公車站'**
  String get transferNearbyBusTitle;

  /// No description provided for @transferNoBusNearby.
  ///
  /// In zh, this message translates to:
  /// **'附近 400 公尺內沒有公車站。'**
  String get transferNoBusNearby;

  /// No description provided for @transferBusRoutes.
  ///
  /// In zh, this message translates to:
  /// **'路線 {routes}'**
  String transferBusRoutes(String routes);

  /// 附近 YouBike 可借數
  ///
  /// In zh, this message translates to:
  /// **'可借 {count}'**
  String transferBikesAvailable(int count);

  /// No description provided for @transferTapToRetry.
  ///
  /// In zh, this message translates to:
  /// **'點此查看'**
  String get transferTapToRetry;

  /// No description provided for @transferLoading.
  ///
  /// In zh, this message translates to:
  /// **'查詢中…'**
  String get transferLoading;

  /// No description provided for @taiwanTripTitle.
  ///
  /// In zh, this message translates to:
  /// **'台灣好行'**
  String get taiwanTripTitle;

  /// No description provided for @taiwanTripSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜尋路線、景點或業者'**
  String get taiwanTripSearchHint;

  /// No description provided for @taiwanTripHighwayGroup.
  ///
  /// In zh, this message translates to:
  /// **'跨縣市（公路局）'**
  String get taiwanTripHighwayGroup;

  /// 台灣好行縣市分組標題
  ///
  /// In zh, this message translates to:
  /// **'{group}（{count} 條）'**
  String taiwanTripGroupCount(String group, int count);

  /// No description provided for @taiwanTripEmpty.
  ///
  /// In zh, this message translates to:
  /// **'目前沒有台灣好行路線資料。'**
  String get taiwanTripEmpty;

  /// No description provided for @taiwanTripNoMatch.
  ///
  /// In zh, this message translates to:
  /// **'找不到符合「{query}」的路線。'**
  String taiwanTripNoMatch(String query);

  /// No description provided for @taiwanTripSource.
  ///
  /// In zh, this message translates to:
  /// **'資料來源：交通部 TDX 觀光公車（台灣好行）。班次與票價以台灣好行官網及業者公告為準。'**
  String get taiwanTripSource;

  /// No description provided for @taiwanTripNoStops.
  ///
  /// In zh, this message translates to:
  /// **'這條路線目前沒有站序資料。'**
  String get taiwanTripNoStops;

  /// No description provided for @taiwanTripRouteMap.
  ///
  /// In zh, this message translates to:
  /// **'官方路線圖'**
  String get taiwanTripRouteMap;

  /// No description provided for @taiwanTripToward.
  ///
  /// In zh, this message translates to:
  /// **'往 {stop}'**
  String taiwanTripToward(String stop);

  /// No description provided for @taiwanTripUpdatedAt.
  ///
  /// In zh, this message translates to:
  /// **'{time} 更新'**
  String taiwanTripUpdatedAt(String time);

  /// No description provided for @intercitySearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜尋路線編號或起訖站'**
  String get intercitySearchHint;

  /// No description provided for @footprintTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的足跡'**
  String get footprintTitle;

  /// No description provided for @footprintEntry.
  ///
  /// In zh, this message translates to:
  /// **'我的足跡'**
  String get footprintEntry;

  /// No description provided for @footprintTabCities.
  ///
  /// In zh, this message translates to:
  /// **'縣市'**
  String get footprintTabCities;

  /// No description provided for @footprintTabCheckIns.
  ///
  /// In zh, this message translates to:
  /// **'打卡'**
  String get footprintTabCheckIns;

  /// No description provided for @footprintTabAchievements.
  ///
  /// In zh, this message translates to:
  /// **'成就'**
  String get footprintTabAchievements;

  /// No description provided for @footprintStatDistricts.
  ///
  /// In zh, this message translates to:
  /// **'行政區'**
  String get footprintStatDistricts;

  /// No description provided for @footprintStatCities.
  ///
  /// In zh, this message translates to:
  /// **'縣市'**
  String get footprintStatCities;

  /// No description provided for @footprintStatAchievements.
  ///
  /// In zh, this message translates to:
  /// **'成就'**
  String get footprintStatAchievements;

  /// 縣市打卡進度：已打卡區數／總區數・百分比
  ///
  /// In zh, this message translates to:
  /// **'{visited}/{total} 區・{percent}%'**
  String footprintCityProgress(int visited, int total, int percent);

  /// No description provided for @footprintEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'還沒有足跡'**
  String get footprintEmptyTitle;

  /// No description provided for @footprintEmptyMessage.
  ///
  /// In zh, this message translates to:
  /// **'允許定位並開啟 App 時，每到一個新的鄉鎮市區就會自動打卡。'**
  String get footprintEmptyMessage;

  /// 打卡清單副標：縣市、首次到達日期、到達次數
  ///
  /// In zh, this message translates to:
  /// **'{city}・首次 {date}・{count} 次'**
  String footprintCheckInSubtitle(String city, String date, int count);

  /// No description provided for @footprintVisitedTowns.
  ///
  /// In zh, this message translates to:
  /// **'已打卡'**
  String get footprintVisitedTowns;

  /// No description provided for @footprintUnvisitedTowns.
  ///
  /// In zh, this message translates to:
  /// **'尚未到訪'**
  String get footprintUnvisitedTowns;

  /// No description provided for @footprintCityComplete.
  ///
  /// In zh, this message translates to:
  /// **'已走遍'**
  String get footprintCityComplete;

  /// No description provided for @footprintSettings.
  ///
  /// In zh, this message translates to:
  /// **'足跡設定'**
  String get footprintSettings;

  /// No description provided for @footprintAutoCheckIn.
  ///
  /// In zh, this message translates to:
  /// **'自動打卡'**
  String get footprintAutoCheckIn;

  /// No description provided for @footprintAutoCheckInHint.
  ///
  /// In zh, this message translates to:
  /// **'只在 App 開啟且允許定位時記錄行政區，不使用背景定位、不保存座標'**
  String get footprintAutoCheckInHint;

  /// No description provided for @footprintCloudSync.
  ///
  /// In zh, this message translates to:
  /// **'同步到雲端'**
  String get footprintCloudSync;

  /// No description provided for @footprintCloudSyncHint.
  ///
  /// In zh, this message translates to:
  /// **'把足跡備份到你的帳號，換手機也看得到'**
  String get footprintCloudSyncHint;

  /// No description provided for @footprintCloudSyncLoginHint.
  ///
  /// In zh, this message translates to:
  /// **'登入後才能同步'**
  String get footprintCloudSyncLoginHint;

  /// No description provided for @footprintSyncNow.
  ///
  /// In zh, this message translates to:
  /// **'立即同步'**
  String get footprintSyncNow;

  /// No description provided for @footprintSyncing.
  ///
  /// In zh, this message translates to:
  /// **'同步中…'**
  String get footprintSyncing;

  /// No description provided for @footprintSyncFailed.
  ///
  /// In zh, this message translates to:
  /// **'足跡同步失敗'**
  String get footprintSyncFailed;

  /// 足跡上次雲端同步時間
  ///
  /// In zh, this message translates to:
  /// **'上次同步：{time}'**
  String footprintLastSynced(String time);

  /// No description provided for @footprintClear.
  ///
  /// In zh, this message translates to:
  /// **'清除足跡'**
  String get footprintClear;

  /// No description provided for @footprintClearConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'清除所有足跡？'**
  String get footprintClearConfirmTitle;

  /// No description provided for @footprintClearConfirmMessage.
  ///
  /// In zh, this message translates to:
  /// **'會刪除這台裝置上的打卡紀錄與成就；已開啟雲端同步時，雲端副本也會一併刪除。刪除後無法復原。'**
  String get footprintClearConfirmMessage;

  /// No description provided for @footprintCleared.
  ///
  /// In zh, this message translates to:
  /// **'已清除足跡'**
  String get footprintCleared;

  /// No description provided for @footprintClearFailed.
  ///
  /// In zh, this message translates to:
  /// **'本機足跡已清除，但雲端副本刪除失敗，請稍後再試'**
  String get footprintClearFailed;

  /// 到達新行政區的提示
  ///
  /// In zh, this message translates to:
  /// **'打卡成功：{city}{town}'**
  String footprintNewDistrict(String city, String town);

  /// 成就解鎖提示
  ///
  /// In zh, this message translates to:
  /// **'解鎖成就：{title}'**
  String footprintAchievementUnlocked(String title);

  /// No description provided for @footprintView.
  ///
  /// In zh, this message translates to:
  /// **'查看'**
  String get footprintView;

  /// 成就解鎖日期
  ///
  /// In zh, this message translates to:
  /// **'{date} 解鎖'**
  String footprintAchievementUnlockedOn(String date);

  /// No description provided for @footprintAchievementsUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'已解鎖'**
  String get footprintAchievementsUnlocked;

  /// No description provided for @footprintAchievementsInProgress.
  ///
  /// In zh, this message translates to:
  /// **'進行中'**
  String get footprintAchievementsInProgress;

  /// 「走遍縣市」成就目前進度最高的縣市
  ///
  /// In zh, this message translates to:
  /// **'最接近：{city}'**
  String footprintAchievementClosestCity(String city);

  /// No description provided for @footprintAchievementProgressLabel.
  ///
  /// In zh, this message translates to:
  /// **'進度'**
  String get footprintAchievementProgressLabel;

  /// No description provided for @achievementFirstCheckInTitle.
  ///
  /// In zh, this message translates to:
  /// **'初來乍到'**
  String get achievementFirstCheckInTitle;

  /// No description provided for @achievementFirstCheckInDesc.
  ///
  /// In zh, this message translates to:
  /// **'完成第一次打卡'**
  String get achievementFirstCheckInDesc;

  /// No description provided for @achievementDistricts10Title.
  ///
  /// In zh, this message translates to:
  /// **'小小旅人'**
  String get achievementDistricts10Title;

  /// No description provided for @achievementDistricts10Desc.
  ///
  /// In zh, this message translates to:
  /// **'累計打卡 10 個鄉鎮市區'**
  String get achievementDistricts10Desc;

  /// No description provided for @achievementDistricts50Title.
  ///
  /// In zh, this message translates to:
  /// **'走透透'**
  String get achievementDistricts50Title;

  /// No description provided for @achievementDistricts50Desc.
  ///
  /// In zh, this message translates to:
  /// **'累計打卡 50 個鄉鎮市區'**
  String get achievementDistricts50Desc;

  /// No description provided for @achievementDistricts100Title.
  ///
  /// In zh, this message translates to:
  /// **'百區達人'**
  String get achievementDistricts100Title;

  /// No description provided for @achievementDistricts100Desc.
  ///
  /// In zh, this message translates to:
  /// **'累計打卡 100 個鄉鎮市區'**
  String get achievementDistricts100Desc;

  /// No description provided for @achievementCityDistricts5Title.
  ///
  /// In zh, this message translates to:
  /// **'在地深耕'**
  String get achievementCityDistricts5Title;

  /// No description provided for @achievementCityDistricts5Desc.
  ///
  /// In zh, this message translates to:
  /// **'在同一個縣市打卡 5 個鄉鎮市區'**
  String get achievementCityDistricts5Desc;

  /// No description provided for @achievementCityCompleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'縣市制霸'**
  String get achievementCityCompleteTitle;

  /// No description provided for @achievementCityCompleteDesc.
  ///
  /// In zh, this message translates to:
  /// **'走遍任一縣市的所有鄉鎮市區'**
  String get achievementCityCompleteDesc;

  /// No description provided for @achievementCities5Title.
  ///
  /// In zh, this message translates to:
  /// **'跨縣市旅人'**
  String get achievementCities5Title;

  /// No description provided for @achievementCities5Desc.
  ///
  /// In zh, this message translates to:
  /// **'到訪 5 個縣市'**
  String get achievementCities5Desc;

  /// No description provided for @achievementCities11Title.
  ///
  /// In zh, this message translates to:
  /// **'半個臺灣'**
  String get achievementCities11Title;

  /// No description provided for @achievementCities11Desc.
  ///
  /// In zh, this message translates to:
  /// **'到訪 11 個縣市'**
  String get achievementCities11Desc;

  /// No description provided for @achievementAllCitiesTitle.
  ///
  /// In zh, this message translates to:
  /// **'全臺制霸'**
  String get achievementAllCitiesTitle;

  /// No description provided for @achievementAllCitiesDesc.
  ///
  /// In zh, this message translates to:
  /// **'到訪全部 22 個縣市'**
  String get achievementAllCitiesDesc;

  /// No description provided for @achievementIslandFirstTitle.
  ///
  /// In zh, this message translates to:
  /// **'跳島啟程'**
  String get achievementIslandFirstTitle;

  /// No description provided for @achievementIslandFirstDesc.
  ///
  /// In zh, this message translates to:
  /// **'到訪澎湖、金門或連江任一離島縣'**
  String get achievementIslandFirstDesc;

  /// No description provided for @achievementIslandAllTitle.
  ///
  /// In zh, this message translates to:
  /// **'離島三冠'**
  String get achievementIslandAllTitle;

  /// No description provided for @achievementIslandAllDesc.
  ///
  /// In zh, this message translates to:
  /// **'到訪澎湖、金門、連江三個離島縣'**
  String get achievementIslandAllDesc;

  /// No description provided for @achievementStreak3Title.
  ///
  /// In zh, this message translates to:
  /// **'三天打卡'**
  String get achievementStreak3Title;

  /// No description provided for @achievementStreak3Desc.
  ///
  /// In zh, this message translates to:
  /// **'連續 3 天打卡'**
  String get achievementStreak3Desc;

  /// No description provided for @achievementStreak7Title.
  ///
  /// In zh, this message translates to:
  /// **'一週不間斷'**
  String get achievementStreak7Title;

  /// No description provided for @achievementStreak7Desc.
  ///
  /// In zh, this message translates to:
  /// **'連續 7 天打卡'**
  String get achievementStreak7Desc;

  /// No description provided for @achievementStreak30Title.
  ///
  /// In zh, this message translates to:
  /// **'月月在路上'**
  String get achievementStreak30Title;

  /// No description provided for @achievementStreak30Desc.
  ///
  /// In zh, this message translates to:
  /// **'連續 30 天打卡'**
  String get achievementStreak30Desc;

  /// No description provided for @legalPrivacyFootprintTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的足跡（城市打卡）'**
  String get legalPrivacyFootprintTitle;

  /// No description provided for @legalPrivacyFootprintBody.
  ///
  /// In zh, this message translates to:
  /// **'開啟「自動打卡」（預設開啟，可在「我的足跡」設定關閉）時，App 只在前景且你已允許「使用 App 時」定位的情況下，把目前座標送到台灣通伺服器查詢所在鄉鎮市區；結果只保存行政區名稱、首次與最近到達時間、到達次數、有打卡的日期與成就，不保存座標或移動軌跡，也不使用背景定位。未登入時，這些資料只存在你的裝置上；登入後，「同步到雲端」預設開啟，足跡會備份到你帳號下的 Firebase Cloud Firestore（新的打卡會即時上傳），只有你本人可以讀取。你可以在「我的足跡」設定關閉同步，關閉後只保存在裝置上。你可以隨時在「我的足跡」清除全部足跡（含雲端副本）；刪除帳號時，雲端足跡也會一併刪除。'**
  String get legalPrivacyFootprintBody;

  /// No description provided for @mapOsmAttribution.
  ///
  /// In zh, this message translates to:
  /// **'© OpenStreetMap contributors'**
  String get mapOsmAttribution;

  /// No description provided for @legalPrivacyIntroTitle.
  ///
  /// In zh, this message translates to:
  /// **'適用範圍'**
  String get legalPrivacyIntroTitle;

  /// No description provided for @legalPrivacyIntroBody.
  ///
  /// In zh, this message translates to:
  /// **'本政策說明「台灣通」App（以下稱本 App）如何蒐集、使用、分享與保存你的資料。本 App 由個人開發者維護，提供公車、捷運、鐵路、航空、YouBike、停車、路況與天氣等交通資訊。使用本 App 即表示你已閱讀並了解本政策。'**
  String get legalPrivacyIntroBody;

  /// No description provided for @legalPrivacyLocationTitle.
  ///
  /// In zh, this message translates to:
  /// **'位置資料'**
  String get legalPrivacyLocationTitle;

  /// No description provided for @legalPrivacyLocationBody.
  ///
  /// In zh, this message translates to:
  /// **'• 用途：顯示附近站點與 YouBike、地圖上的目前位置、路線規劃與下車提醒。\n• 只在你授予「使用 App 時」的定位權限後使用；本 App 不要求背景定位權限。\n• 開啟下車提醒時，會以前景服務持續定位並在通知列顯示，提醒結束或你關閉後立即停止。\n• 查詢附近站點時，座標會送到台灣通伺服器，再轉送交通部 TDX 取得資料。這些請求不帶有你的帳號資訊；伺服器日誌可能短暫記錄請求內容以供維運與除錯。'**
  String get legalPrivacyLocationBody;

  /// No description provided for @legalPrivacyThirdPartyTitle.
  ///
  /// In zh, this message translates to:
  /// **'第三方服務'**
  String get legalPrivacyThirdPartyTitle;

  /// No description provided for @legalPrivacyThirdPartyBody.
  ///
  /// In zh, this message translates to:
  /// **'本 App 使用下列服務，各服務依其隱私政策處理資料：\n• Google Firebase（Authentication、Cloud Firestore、Cloud Storage、Analytics、Crashlytics、Performance Monitoring、Cloud Messaging、Remote Config、App Check）：帳號、雲端同步、診斷、推播與服務安全。\n• 台灣通伺服器：代理交通部 TDX 運輸資料流通服務，並提供站點資料與地圖服務。\n• OpenStreetMap：地圖圖資（© OpenStreetMap contributors，經台灣通地圖服務提供）。\n• 交通部中央氣象署開放資料：天氣資訊。\n• Shorebird：檢查與下載 App 更新修補。\n• 你點選導航或外部連結時，會開啟 Google 地圖或瀏覽器，之後由該服務處理。\nFirebase 套件可能取得 Android 廣告 ID 以統計使用情形；本 App 不使用它投放廣告。'**
  String get legalPrivacyThirdPartyBody;

  /// No description provided for @legalPrivacyRightsTitle.
  ///
  /// In zh, this message translates to:
  /// **'你的權利'**
  String get legalPrivacyRightsTitle;

  /// No description provided for @legalPrivacyRightsBody.
  ///
  /// In zh, this message translates to:
  /// **'依個人資料保護法，你可以查詢、閱覽、更正或刪除你的個人資料，或要求停止蒐集、處理及利用。大多數操作可以直接在 App 內完成（編輯個人檔案、刪除紀錄、刪除帳號）；其他請求請透過下方聯絡方式提出。'**
  String get legalPrivacyRightsBody;

  /// No description provided for @legalPrivacyChildrenTitle.
  ///
  /// In zh, this message translates to:
  /// **'兒童隱私'**
  String get legalPrivacyChildrenTitle;

  /// No description provided for @legalPrivacyChildrenBody.
  ///
  /// In zh, this message translates to:
  /// **'本 App 並非專為 13 歲以下兒童設計，也不會在知情的情況下蒐集兒童的個人資料。若你發現兒童提供了個人資料，請與我們聯絡以便刪除。'**
  String get legalPrivacyChildrenBody;

  /// No description provided for @legalPrivacySecurityTitle.
  ///
  /// In zh, this message translates to:
  /// **'資料安全'**
  String get legalPrivacySecurityTitle;

  /// No description provided for @legalPrivacySecurityBody.
  ///
  /// In zh, this message translates to:
  /// **'App 與伺服器、Firebase 之間的連線一律以 HTTPS 加密；雲端資料以 Firebase 安全規則限制只有你本人能讀寫。即使如此，任何系統都無法保證絕對安全。'**
  String get legalPrivacySecurityBody;

  /// No description provided for @legalPrivacyChangesTitle.
  ///
  /// In zh, this message translates to:
  /// **'政策更新'**
  String get legalPrivacyChangesTitle;

  /// No description provided for @legalPrivacyChangesBody.
  ///
  /// In zh, this message translates to:
  /// **'本政策更新時，會在 App 內與政策網頁公布新版本並更新「最後更新」日期；重大變更會另以 App 內通知說明。'**
  String get legalPrivacyChangesBody;

  /// No description provided for @mileageHistoryTitle.
  ///
  /// In zh, this message translates to:
  /// **'歷史查詢'**
  String get mileageHistoryTitle;

  /// No description provided for @mileageHistoryOpen.
  ///
  /// In zh, this message translates to:
  /// **'查詢歷史紀錄'**
  String get mileageHistoryOpen;

  /// No description provided for @mileageHistoryRecent.
  ///
  /// In zh, this message translates to:
  /// **'最近紀錄'**
  String get mileageHistoryRecent;

  /// 里程頁最近紀錄下方的連結：開啟歷史查詢
  ///
  /// In zh, this message translates to:
  /// **'查看全部 {count} 筆'**
  String mileageHistoryViewAll(int count);

  /// No description provided for @mileageHistoryRangeLast30Days.
  ///
  /// In zh, this message translates to:
  /// **'近 30 天'**
  String get mileageHistoryRangeLast30Days;

  /// No description provided for @mileageHistoryRangeThisYear.
  ///
  /// In zh, this message translates to:
  /// **'今年'**
  String get mileageHistoryRangeThisYear;

  /// No description provided for @mileageHistoryRangeAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get mileageHistoryRangeAll;

  /// No description provided for @mileageHistoryRangeCustom.
  ///
  /// In zh, this message translates to:
  /// **'自訂日期'**
  String get mileageHistoryRangeCustom;

  /// No description provided for @mileageHistoryKindAll.
  ///
  /// In zh, this message translates to:
  /// **'全部類型'**
  String get mileageHistoryKindAll;

  /// 自訂查詢日期範圍
  ///
  /// In zh, this message translates to:
  /// **'{start} – {end}'**
  String mileageHistoryDateRange(String start, String end);

  /// 歷史查詢結果統計：筆數與總里程
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 筆・{distance}'**
  String mileageHistorySummary(int count, String distance);

  /// No description provided for @mileageHistoryEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'這段期間沒有紀錄'**
  String get mileageHistoryEmptyTitle;

  /// No description provided for @mileageHistoryEmptyMessage.
  ///
  /// In zh, this message translates to:
  /// **'換個日期範圍或交通類型再查詢看看。'**
  String get mileageHistoryEmptyMessage;

  /// No description provided for @mileageHistoryClear.
  ///
  /// In zh, this message translates to:
  /// **'清除查詢結果'**
  String get mileageHistoryClear;

  /// 清除歷史紀錄確認對話框標題
  ///
  /// In zh, this message translates to:
  /// **'清除 {count} 筆紀錄？'**
  String mileageHistoryClearTitle(int count);

  /// No description provided for @mileageHistoryClearMessage.
  ///
  /// In zh, this message translates to:
  /// **'會刪除目前查詢條件下的所有紀錄，刪除後無法復原。'**
  String get mileageHistoryClearMessage;

  /// No description provided for @mileageHistoryClearCloudNote.
  ///
  /// In zh, this message translates to:
  /// **'你已登入，雲端上的這些紀錄也會一併刪除。'**
  String get mileageHistoryClearCloudNote;

  /// 清除歷史紀錄完成提示
  ///
  /// In zh, this message translates to:
  /// **'已清除 {count} 筆紀錄'**
  String mileageHistoryCleared(int count);

  /// No description provided for @mileageHistoryDelete.
  ///
  /// In zh, this message translates to:
  /// **'刪除這筆紀錄'**
  String get mileageHistoryDelete;

  /// No description provided for @mileageHistoryDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'刪除這筆紀錄？'**
  String get mileageHistoryDeleteTitle;

  /// No description provided for @mileageHistoryDeleteMessage.
  ///
  /// In zh, this message translates to:
  /// **'刪除後無法復原。'**
  String get mileageHistoryDeleteMessage;

  /// No description provided for @mileageHistoryDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已刪除紀錄'**
  String get mileageHistoryDeleted;

  /// No description provided for @mileageHistoryDeleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'刪除失敗，請稍後再試'**
  String get mileageHistoryDeleteFailed;

  /// No description provided for @mileageHistoryCloudDeleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'已從裝置刪除，但雲端同步失敗'**
  String get mileageHistoryCloudDeleteFailed;

  /// No description provided for @mileageHistoryCloudPullFailed.
  ///
  /// In zh, this message translates to:
  /// **'無法取得雲端紀錄，先顯示裝置上的紀錄'**
  String get mileageHistoryCloudPullFailed;

  /// No description provided for @mileageHistoryKind.
  ///
  /// In zh, this message translates to:
  /// **'類型'**
  String get mileageHistoryKind;

  /// No description provided for @mileageHistoryRoute.
  ///
  /// In zh, this message translates to:
  /// **'路線'**
  String get mileageHistoryRoute;

  /// No description provided for @mileageHistoryDistance.
  ///
  /// In zh, this message translates to:
  /// **'里程'**
  String get mileageHistoryDistance;

  /// No description provided for @mileageHistoryNote.
  ///
  /// In zh, this message translates to:
  /// **'備註'**
  String get mileageHistoryNote;

  /// No description provided for @mileageSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'紀錄儲存失敗，請稍後再試'**
  String get mileageSaveFailed;

  /// 公車站牌資訊對話框：站牌所在城市（取代寫死的中文字串）
  ///
  /// In zh, this message translates to:
  /// **'所在城市：{city}'**
  String busStopCityLabel(String city);

  /// 通勤頁「新增行程」選擇來源的底部面板標題
  ///
  /// In zh, this message translates to:
  /// **'從哪裡加入行程'**
  String get commuteAddTripSheetTitle;

  /// 通勤頁「新增行程」面板說明
  ///
  /// In zh, this message translates to:
  /// **'查詢班次後，在車次上按「加入行程」即可加到這裡。'**
  String get commuteAddTripSheetHint;

  /// 通勤頁新增行程：前往臺鐵查詢
  ///
  /// In zh, this message translates to:
  /// **'臺鐵時刻查詢'**
  String get commuteAddTripFromTra;

  /// 通勤頁新增行程：前往高鐵查詢
  ///
  /// In zh, this message translates to:
  /// **'高鐵時刻查詢'**
  String get commuteAddTripFromThsr;

  /// 計程車頁說明（取代開發中的車資預估文字）
  ///
  /// In zh, this message translates to:
  /// **'設定上車地點與目的地後，會開啟 Uber App，車資與叫車都在 Uber 中確認。'**
  String get taxiIntro;

  /// No description provided for @trafficTabOverview.
  ///
  /// In zh, this message translates to:
  /// **'總覽'**
  String get trafficTabOverview;

  /// No description provided for @trafficTabSpeed.
  ///
  /// In zh, this message translates to:
  /// **'路段車速'**
  String get trafficTabSpeed;

  /// No description provided for @trafficTabEventMap.
  ///
  /// In zh, this message translates to:
  /// **'事件地圖'**
  String get trafficTabEventMap;

  /// No description provided for @trafficTabCms.
  ///
  /// In zh, this message translates to:
  /// **'資訊看板'**
  String get trafficTabCms;

  /// No description provided for @trafficDirectionNorth.
  ///
  /// In zh, this message translates to:
  /// **'北向'**
  String get trafficDirectionNorth;

  /// No description provided for @trafficDirectionSouth.
  ///
  /// In zh, this message translates to:
  /// **'南向'**
  String get trafficDirectionSouth;

  /// No description provided for @trafficDirectionEast.
  ///
  /// In zh, this message translates to:
  /// **'東向'**
  String get trafficDirectionEast;

  /// No description provided for @trafficDirectionWest.
  ///
  /// In zh, this message translates to:
  /// **'西向'**
  String get trafficDirectionWest;

  /// No description provided for @trafficSelectRoad.
  ///
  /// In zh, this message translates to:
  /// **'道路'**
  String get trafficSelectRoad;

  /// 路段起訖
  ///
  /// In zh, this message translates to:
  /// **'{start} → {end}'**
  String trafficSectionRange(String start, String end);

  /// No description provided for @trafficSpeedKmh.
  ///
  /// In zh, this message translates to:
  /// **'{speed} km/h'**
  String trafficSpeedKmh(int speed);

  /// 路段行駛時間
  ///
  /// In zh, this message translates to:
  /// **'行駛約 {duration}'**
  String trafficTravelTime(String duration);

  /// No description provided for @trafficSpeedLimit.
  ///
  /// In zh, this message translates to:
  /// **'速限 {limit}'**
  String trafficSpeedLimit(int limit);

  /// No description provided for @trafficCongestionSmooth.
  ///
  /// In zh, this message translates to:
  /// **'順暢'**
  String get trafficCongestionSmooth;

  /// No description provided for @trafficCongestionHeavy.
  ///
  /// In zh, this message translates to:
  /// **'車多'**
  String get trafficCongestionHeavy;

  /// No description provided for @trafficCongestionCongested.
  ///
  /// In zh, this message translates to:
  /// **'壅塞'**
  String get trafficCongestionCongested;

  /// No description provided for @trafficCongestionUnknown.
  ///
  /// In zh, this message translates to:
  /// **'無資料'**
  String get trafficCongestionUnknown;

  /// No description provided for @trafficCongestionLegend.
  ///
  /// In zh, this message translates to:
  /// **'依車速分級：70 以上順暢、40–69 車多、未滿 40 壅塞'**
  String get trafficCongestionLegend;

  /// No description provided for @trafficDataTime.
  ///
  /// In zh, this message translates to:
  /// **'資料時間 {time}'**
  String trafficDataTime(String time);

  /// No description provided for @trafficNoSections.
  ///
  /// In zh, this message translates to:
  /// **'這個方向沒有路段資料'**
  String get trafficNoSections;

  /// No description provided for @trafficNearbyEvents.
  ///
  /// In zh, this message translates to:
  /// **'離我最近的事件'**
  String get trafficNearbyEvents;

  /// No description provided for @trafficEventDistance.
  ///
  /// In zh, this message translates to:
  /// **'距離 {distance}'**
  String trafficEventDistance(String distance);

  /// No description provided for @trafficNearbyNeedsLocation.
  ///
  /// In zh, this message translates to:
  /// **'開啟定位後可依距離排序事件'**
  String get trafficNearbyNeedsLocation;

  /// No description provided for @trafficNoEventsWithLocation.
  ///
  /// In zh, this message translates to:
  /// **'目前沒有可在地圖上顯示的事件'**
  String get trafficNoEventsWithLocation;

  /// No description provided for @trafficEventsWithoutLocation.
  ///
  /// In zh, this message translates to:
  /// **'另有 {count} 則事件沒有座標，未顯示在地圖上'**
  String trafficEventsWithoutLocation(int count);

  /// No description provided for @trafficCmsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'這個方向目前沒有看板訊息'**
  String get trafficCmsEmpty;

  /// No description provided for @trafficCmsMile.
  ///
  /// In zh, this message translates to:
  /// **'{mile} 公里處'**
  String trafficCmsMile(String mile);

  /// No description provided for @trafficCmsNearestFirst.
  ///
  /// In zh, this message translates to:
  /// **'離我最近'**
  String get trafficCmsNearestFirst;

  /// 行車資訊頁標題（取代含「(範例)」的 text_636）
  ///
  /// In zh, this message translates to:
  /// **'高速公路行車資訊'**
  String get trafficPageTitle;

  /// No description provided for @railFareTitle.
  ///
  /// In zh, this message translates to:
  /// **'單程票價'**
  String get railFareTitle;

  /// No description provided for @railFareStandard.
  ///
  /// In zh, this message translates to:
  /// **'標準車廂'**
  String get railFareStandard;

  /// No description provided for @railFareBusiness.
  ///
  /// In zh, this message translates to:
  /// **'商務車廂'**
  String get railFareBusiness;

  /// No description provided for @railFareNonReserved.
  ///
  /// In zh, this message translates to:
  /// **'自由座'**
  String get railFareNonReserved;

  /// No description provided for @railFareTzeChiang.
  ///
  /// In zh, this message translates to:
  /// **'自強'**
  String get railFareTzeChiang;

  /// No description provided for @railFareChuKuang.
  ///
  /// In zh, this message translates to:
  /// **'莒光'**
  String get railFareChuKuang;

  /// No description provided for @railFareLocal.
  ///
  /// In zh, this message translates to:
  /// **'區間／復興'**
  String get railFareLocal;

  /// 票價金額
  ///
  /// In zh, this message translates to:
  /// **'{price} 元'**
  String railFarePrice(int price);

  /// 優待票（孩童、敬老、愛心）金額
  ///
  /// In zh, this message translates to:
  /// **'（優待 {price} 元）'**
  String railFareConcession(int price);

  /// No description provided for @railFareConcessionNote.
  ///
  /// In zh, this message translates to:
  /// **'優待票：孩童、敬老、愛心'**
  String get railFareConcessionNote;

  /// No description provided for @railFareEmpty.
  ///
  /// In zh, this message translates to:
  /// **'查無這段行程的票價'**
  String get railFareEmpty;

  /// No description provided for @parkingOnStreetTitle.
  ///
  /// In zh, this message translates to:
  /// **'路邊停車'**
  String get parkingOnStreetTitle;

  /// No description provided for @parkingOnStreetEntry.
  ///
  /// In zh, this message translates to:
  /// **'路邊停車格與即時空位'**
  String get parkingOnStreetEntry;

  /// No description provided for @parkingOnStreetVacancyOnly.
  ///
  /// In zh, this message translates to:
  /// **'只看有空位'**
  String get parkingOnStreetVacancyOnly;

  /// 路段即時空位／總格數
  ///
  /// In zh, this message translates to:
  /// **'空位 {available}／{total}'**
  String parkingOnStreetVacancy(int available, int total);

  /// No description provided for @parkingOnStreetFull.
  ///
  /// In zh, this message translates to:
  /// **'已滿'**
  String get parkingOnStreetFull;

  /// No description provided for @parkingOnStreetNoLive.
  ///
  /// In zh, this message translates to:
  /// **'無即時空位資料'**
  String get parkingOnStreetNoLive;

  /// 縣市沒有路邊停車路段資料
  ///
  /// In zh, this message translates to:
  /// **'{city}沒有提供路邊停車資料'**
  String parkingOnStreetUnsupported(String city);

  /// No description provided for @parkingOnStreetNoLiveCity.
  ///
  /// In zh, this message translates to:
  /// **'這個縣市只有路段與費率，沒有即時空位'**
  String get parkingOnStreetNoLiveCity;

  /// No description provided for @parkingOnStreetNoVacancy.
  ///
  /// In zh, this message translates to:
  /// **'目前沒有顯示空位的路段'**
  String get parkingOnStreetNoVacancy;

  /// 即時空位的資料時間
  ///
  /// In zh, this message translates to:
  /// **'空位資料時間 {time}'**
  String parkingOnStreetUpdated(String time);

  /// No description provided for @parkingOnStreetNearest.
  ///
  /// In zh, this message translates to:
  /// **'依距離排序'**
  String get parkingOnStreetNearest;

  /// No description provided for @ferryTitle.
  ///
  /// In zh, this message translates to:
  /// **'船運'**
  String get ferryTitle;

  /// No description provided for @ferryTabRoutes.
  ///
  /// In zh, this message translates to:
  /// **'航線'**
  String get ferryTabRoutes;

  /// No description provided for @ferryTabPorts.
  ///
  /// In zh, this message translates to:
  /// **'港口地圖'**
  String get ferryTabPorts;

  /// No description provided for @ferryTabNews.
  ///
  /// In zh, this message translates to:
  /// **'航運公告'**
  String get ferryTabNews;

  /// No description provided for @ferrySuspended.
  ///
  /// In zh, this message translates to:
  /// **'暫停營運'**
  String get ferrySuspended;

  /// No description provided for @ferryNoTimetable.
  ///
  /// In zh, this message translates to:
  /// **'開放資料沒有船班時刻，出發前請向業者確認班次'**
  String get ferryNoTimetable;

  /// No description provided for @ferryOperators.
  ///
  /// In zh, this message translates to:
  /// **'營運業者'**
  String get ferryOperators;

  /// 撥打業者電話按鈕
  ///
  /// In zh, this message translates to:
  /// **'電話 {phone}'**
  String ferryPhone(String phone);

  /// No description provided for @ferryReservation.
  ///
  /// In zh, this message translates to:
  /// **'訂位'**
  String get ferryReservation;

  /// No description provided for @ferryWebsite.
  ///
  /// In zh, this message translates to:
  /// **'官網'**
  String get ferryWebsite;

  /// No description provided for @ferryFare.
  ///
  /// In zh, this message translates to:
  /// **'票價'**
  String get ferryFare;

  /// No description provided for @ferryRouteMap.
  ///
  /// In zh, this message translates to:
  /// **'航線與海象'**
  String get ferryRouteMap;

  /// No description provided for @ferryVessels.
  ///
  /// In zh, this message translates to:
  /// **'船舶'**
  String get ferryVessels;

  /// 航線距離
  ///
  /// In zh, this message translates to:
  /// **'航程 {km} 公里'**
  String ferryDistance(String km);

  /// No description provided for @ferryNoNews.
  ///
  /// In zh, this message translates to:
  /// **'目前沒有航運公告'**
  String get ferryNoNews;

  /// No description provided for @ferrySearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜尋航線或港口'**
  String get ferrySearchHint;

  /// No description provided for @ferryNoMatch.
  ///
  /// In zh, this message translates to:
  /// **'找不到符合的航線'**
  String get ferryNoMatch;

  /// 港口的航線數
  ///
  /// In zh, this message translates to:
  /// **'{count} 條航線'**
  String ferryPortRoutes(int count);

  /// No description provided for @ferryOpenNews.
  ///
  /// In zh, this message translates to:
  /// **'查看公告'**
  String get ferryOpenNews;

  /// No description provided for @cyclingTitle.
  ///
  /// In zh, this message translates to:
  /// **'自行車道'**
  String get cyclingTitle;

  /// No description provided for @cyclingEntry.
  ///
  /// In zh, this message translates to:
  /// **'自行車道地圖'**
  String get cyclingEntry;

  /// 縣市沒有自行車道資料
  ///
  /// In zh, this message translates to:
  /// **'{city}沒有提供自行車道資料'**
  String cyclingUnsupported(String city);

  /// 自行車道長度
  ///
  /// In zh, this message translates to:
  /// **'{km} 公里'**
  String cyclingLength(String km);

  /// 自行車道條數
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 條'**
  String cyclingRouteCount(int count);

  /// No description provided for @cyclingShowAll.
  ///
  /// In zh, this message translates to:
  /// **'顯示全部'**
  String get cyclingShowAll;

  /// No description provided for @transferTitle.
  ///
  /// In zh, this message translates to:
  /// **'轉乘建議'**
  String get transferTitle;

  /// No description provided for @transferMetro.
  ///
  /// In zh, this message translates to:
  /// **'捷運'**
  String get transferMetro;

  /// No description provided for @transferBus.
  ///
  /// In zh, this message translates to:
  /// **'公車'**
  String get transferBus;

  /// 附近沒有捷運站
  ///
  /// In zh, this message translates to:
  /// **'{meters} 公尺內沒有捷運站'**
  String transferNoMetro(int meters);

  /// 附近沒有公車站牌
  ///
  /// In zh, this message translates to:
  /// **'{meters} 公尺內沒有公車站牌'**
  String transferNoBus(int meters);

  /// No description provided for @transferNoPosition.
  ///
  /// In zh, this message translates to:
  /// **'找不到這個車站的位置'**
  String get transferNoPosition;

  /// No description provided for @transferSorted.
  ///
  /// In zh, this message translates to:
  /// **'依直線距離排序'**
  String get transferSorted;

  /// 公車站牌還有更多路線
  ///
  /// In zh, this message translates to:
  /// **'等 {count} 條路線'**
  String transferMoreRoutes(int count);

  /// 目前縣市沒有 YouBike 站點時的空狀態（AUD-05）
  ///
  /// In zh, this message translates to:
  /// **'{city}沒有 YouBike 站點'**
  String youbikeNoStationsInCity(String city);

  /// No description provided for @settingsAnalyticsTitle.
  ///
  /// In zh, this message translates to:
  /// **'傳送使用統計'**
  String get settingsAnalyticsTitle;

  /// No description provided for @settingsAnalyticsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'以匿名功能代碼協助改善 App（Firebase Analytics）；關閉後不再傳送'**
  String get settingsAnalyticsSubtitle;

  /// No description provided for @onboardingLegalPrefix.
  ///
  /// In zh, this message translates to:
  /// **'繼續使用即表示你同意台灣通的'**
  String get onboardingLegalPrefix;

  /// No description provided for @onboardingLegalAnd.
  ///
  /// In zh, this message translates to:
  /// **'與'**
  String get onboardingLegalAnd;

  /// No description provided for @onboardingDemoStopCityHall.
  ///
  /// In zh, this message translates to:
  /// **'市政府'**
  String get onboardingDemoStopCityHall;

  /// No description provided for @onboardingDemoToBanqiao.
  ///
  /// In zh, this message translates to:
  /// **'往 板橋'**
  String get onboardingDemoToBanqiao;

  /// No description provided for @onboardingDemoToSongshanAirport.
  ///
  /// In zh, this message translates to:
  /// **'往 松山機場'**
  String get onboardingDemoToSongshanAirport;

  /// No description provided for @onboardingDemoYoubikeStation.
  ///
  /// In zh, this message translates to:
  /// **'捷運市政府站（3 號出口）'**
  String get onboardingDemoYoubikeStation;

  /// No description provided for @onboardingDemoTaipeiMain.
  ///
  /// In zh, this message translates to:
  /// **'台北車站'**
  String get onboardingDemoTaipeiMain;

  /// No description provided for @onboardingDemoThsrTaichung.
  ///
  /// In zh, this message translates to:
  /// **'高鐵台中站'**
  String get onboardingDemoThsrTaichung;

  /// No description provided for @onboardingDemoFengChia.
  ///
  /// In zh, this message translates to:
  /// **'逢甲大學'**
  String get onboardingDemoFengChia;

  /// No description provided for @onboardingDemoKaohsiung.
  ///
  /// In zh, this message translates to:
  /// **'高雄'**
  String get onboardingDemoKaohsiung;

  /// No description provided for @onboardingDemoZuoying.
  ///
  /// In zh, this message translates to:
  /// **'左營'**
  String get onboardingDemoZuoying;

  /// No description provided for @onboardingDemoTzeChiang.
  ///
  /// In zh, this message translates to:
  /// **'自強'**
  String get onboardingDemoTzeChiang;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
