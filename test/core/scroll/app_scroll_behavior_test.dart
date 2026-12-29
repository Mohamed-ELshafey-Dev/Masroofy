import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroofy/core/scroll/app_scroll_behavior.dart';

Future<ScrollPhysics> _physicsFor(
  WidgetTester tester,
  TargetPlatform platform,
) async {
  late ScrollPhysics physics;
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(platform: platform),
      home: Builder(
        builder: (context) {
          physics = const AppScrollBehavior().getScrollPhysics(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return physics;
}

void main() {
  testWidgets('iOS scrolls with bouncing physics', (tester) async {
    final physics = await _physicsFor(tester, TargetPlatform.iOS);

    expect(physics, isA<BouncingScrollPhysics>());
    expect(physics.parent, isA<RangeMaintainingScrollPhysics>());
  });

  testWidgets('Android scrolls with clamping physics', (tester) async {
    final physics = await _physicsFor(tester, TargetPlatform.android);

    expect(physics, isA<ClampingScrollPhysics>());
    expect(physics.parent, isA<RangeMaintainingScrollPhysics>());
  });

  testWidgets('other platforms keep MaterialScrollBehavior defaults', (
    tester,
  ) async {
    late ScrollPhysics appPhysics;
    late ScrollPhysics materialPhysics;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.macOS),
        home: Builder(
          builder: (context) {
            appPhysics = const AppScrollBehavior().getScrollPhysics(context);
            materialPhysics = const MaterialScrollBehavior().getScrollPhysics(
              context,
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(appPhysics.runtimeType, materialPhysics.runtimeType);
    expect(
      (appPhysics as BouncingScrollPhysics).decelerationRate,
      (materialPhysics as BouncingScrollPhysics).decelerationRate,
    );
    expect(appPhysics.parent.runtimeType, materialPhysics.parent.runtimeType);
  });
}
