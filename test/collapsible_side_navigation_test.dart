import 'package:collapsible_side_navigation/collapsible_side_navigation.dart';
import 'package:collapsible_side_navigation/collapsible_side_navigation_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The menu, with the toggle at the bottom, at the left of an empty page.
Widget app({
  required bool collapsed,
  Widget? header,
  CollapsibleSideNavigationHeaderBuilder? headerBuilder,
}) =>
    MaterialApp(
      home: Scaffold(
        body: Row(
          children: [
            CollapsibleSideNavigation(
              collapseMode: CollapseSideNavigationMode.MANUAL,
              startCollapsed: collapsed,
              header: header,
              headerBuilder: headerBuilder,
              child: const Column(
                children: [Spacer(), CollapsibleSideNavigationMaterialToggle()],
              ),
            ),
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );

/// The whole logo while the menu is open, only the T while it is closed.
Widget logo(BuildContext context, bool isCollapsed) => isCollapsed
    ? const SizedBox(key: Key('t'), height: 48, child: Text('T'))
    : const SizedBox(key: Key('logo'), height: 48, child: Text('TRIAL'));

Future<void> toggle(WidgetTester tester) async {
  await tester.tap(find.byType(CollapsibleSideNavigationMaterialToggle));
  await tester.pumpAndSettle();
}

void main() {
  group('header', () {
    testWidgets('draws the whole logo while the menu is open', (tester) async {
      await tester.pumpWidget(app(collapsed: false, headerBuilder: logo));
      await tester.pumpAndSettle();

      expect(find.text('TRIAL'), findsOneWidget);
      expect(find.text('T'), findsNothing);
      expect(tester.getSize(find.byKey(const Key('logo'))).width, 250);
    });

    testWidgets('draws only the T, at the closed width, while it is closed',
        (tester) async {
      await tester.pumpWidget(app(collapsed: true, headerBuilder: logo));
      await tester.pumpAndSettle();

      expect(find.text('T'), findsOneWidget);
      expect(find.text('TRIAL'), findsNothing);
      expect(tester.getSize(find.byKey(const Key('t'))).width, 56);
      expect(tester.getTopLeft(find.byKey(const Key('t'))).dx, 0);
    });

    testWidgets('swaps the header as the menu closes and opens',
        (tester) async {
      await tester.pumpWidget(app(collapsed: false, headerBuilder: logo));
      await tester.pumpAndSettle();

      await toggle(tester);
      expect(find.text('T'), findsOneWidget);
      expect(find.text('TRIAL'), findsNothing);

      await toggle(tester);
      expect(find.text('TRIAL'), findsOneWidget);
      expect(find.text('T'), findsNothing);
    });

    testWidgets('clips the whole logo while the menu opens', (tester) async {
      await tester.pumpWidget(app(collapsed: true, headerBuilder: logo));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(CollapsibleSideNavigationMaterialToggle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(CollapsibleSideNavigation)).width,
        inExclusiveRange(56, 250),
      );
      expect(tester.getSize(find.byKey(const Key('logo'))).width, 250);
      await tester.pumpAndSettle();
    });

    testWidgets('draws a fixed header above the child', (tester) async {
      await tester.pumpWidget(app(collapsed: false, header: const Text('Top')));
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('Top')).dy,
        lessThan(
          tester
              .getTopLeft(find.byType(CollapsibleSideNavigationMaterialToggle))
              .dy,
        ),
      );
    });
  });
}
