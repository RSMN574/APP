/// 台灣通設計系統（docs/design/design_system.md）。
///
/// 功能頁只需要這一個 import：
/// ```dart
/// import 'package:com.rsmn574.app/design_system/design_system.dart';
/// ```
///
/// 分層：foundations（Token、語意色調）→ theme（`AppThemes`）→ components。
/// 元件只讀語意 Token（`context.appColors`、`ColorScheme`、`AppSpacing`…），
/// 不寫死顏色、圓角、字級與動畫時間。
library;

// Foundations
export 'foundations/app_colors.dart';
export 'foundations/app_design_tokens.dart';
export 'foundations/app_tone.dart';
export 'foundations/arrival_status_colors.dart';
export 'foundations/surface_decoration.dart';
export 'foundations/transit_brand_colors.dart';
export 'foundations/transit_operator.dart';

// Theme
export '../const/regular_const.dart' show AppThemes;

// Components — 既有
export 'components/app_components.dart';
export 'components/app_custom_bar.dart';
export 'components/arrival_chip.dart';
export '../core/widgets/app_loading.dart';
export '../core/widgets/app_error_view.dart';

// Components — 新增
export 'components/app_badge.dart';
export 'components/app_banner.dart';
export 'components/app_data_display.dart';
export 'components/app_feedback.dart';
export 'components/app_list_tile.dart';
export 'components/app_segmented_control.dart';

// Components — 提案部件 v3（第三十批）
export 'components/app_buttons.dart';
export 'components/app_form_controls.dart';
export 'components/app_navigation.dart';
export 'components/app_transit_cards.dart';
export 'components/app_transit_controls.dart';
export 'components/app_utility_components.dart';
