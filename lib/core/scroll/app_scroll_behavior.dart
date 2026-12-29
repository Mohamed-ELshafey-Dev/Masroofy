import 'package:material_ui/material_ui.dart';

/// App-wide scroll behavior using each target platform's native physics.
///
/// iOS bounces past the scroll edges; Android clamps and shows the Material
/// overscroll indicator. Other platforms keep [MaterialScrollBehavior]'s
/// defaults.
class AppScrollBehavior extends MaterialScrollBehavior {
  /// Creates the app's platform-adaptive scroll behavior.
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    switch (getPlatform(context)) {
      case TargetPlatform.iOS:
        return const BouncingScrollPhysics(
          parent: RangeMaintainingScrollPhysics(),
        );
      case TargetPlatform.android:
        return const ClampingScrollPhysics(
          parent: RangeMaintainingScrollPhysics(),
        );
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return super.getScrollPhysics(context);
    }
  }
}
