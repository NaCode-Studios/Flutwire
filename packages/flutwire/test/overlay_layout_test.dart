import 'dart:ui' show DisplayFeature, DisplayFeatureType, DisplayFeatureState;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutwire/flutwire.dart';

void main() {
  testWidgets(
    'widget inspector keeps flutwire overlay and sheets laid out',
    (tester) async {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1
        ..displayFeatures = const [
          DisplayFeature(
            bounds: Rect.fromLTRB(350, 0, 450, 40),
            type: DisplayFeatureType.cutout,
            state: DisplayFeatureState.unknown,
          ),
        ];
      addTearDown(tester.view.reset);
      addTearDown(
        () => WidgetsBinding.instance.debugShowWidgetInspectorOverride = false,
      );

      await tester.pumpWidget(
        MaterialApp(
          builder: Flutwire.builder,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => const Text('SheetContent'),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('SheetContent'), findsOneWidget);

      WidgetsBinding.instance.debugShowWidgetInspectorOverride = true;
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('SheetContent'), findsOneWidget);
      expect(tester.getSize(find.byType(Scaffold).first), isNot(Size.zero));
      expect(
        MediaQuery.sizeOf(tester.element(find.text('SheetContent'))),
        const Size(800, 600),
      );
    },
    variant: TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
