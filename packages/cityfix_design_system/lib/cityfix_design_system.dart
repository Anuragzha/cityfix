/// Shared design system for CityFix applications.
///
/// Exports tokens, typography, Material 3 themes, brand art & icons,
/// domain models, offline Indian location lookup, UI components,
/// and interactive India geographical map primitives.
library;

// Components
export 'src/components/cityfix_badges.dart';
export 'src/components/cityfix_button.dart';
export 'src/components/cityfix_card.dart';
export 'src/components/cityfix_category_tile.dart';
export 'src/components/cityfix_charts.dart';
export 'src/components/cityfix_empty_state.dart';
export 'src/components/cityfix_inputs.dart';
export 'src/components/cityfix_issue_card.dart';
export 'src/components/cityfix_kpi_card.dart';
export 'src/components/cityfix_timeline_stepper.dart';

// Icons & Brand
export 'src/icons/cityfix_brand.dart';
export 'src/icons/cityfix_icons.dart';

// Maps
export 'src/maps/cityfix_map_controller.dart';
export 'src/maps/cityfix_map_view.dart';
export 'src/maps/india_geo_data.dart';

// Models & India Location Service
export 'src/models/filter_models.dart';
export 'src/models/india_location.dart';
export 'src/models/issue_models.dart';
export 'src/models/user_models.dart';

// Themes
export 'src/themes/cityfix_theme.dart';

// Tokens
export 'src/tokens/cityfix_colors.dart';
export 'src/tokens/cityfix_spacing.dart';

// Typography
export 'src/typography/cityfix_typography.dart';

/// Package metadata constants for [cityfix_design_system].
abstract final class CityFixDesignSystemPackage {
  /// Package identifier used when resolving bundled assets such as fonts.
  static const String packageName = 'cityfix_design_system';

  /// Bundled typography family declared in `pubspec.yaml`.
  static const String fontFamily = 'Inter';
}
