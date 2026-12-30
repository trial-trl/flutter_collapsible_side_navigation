import 'package:collapsible_side_navigation/collapsible_side_navigation_menu.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('tap', () {
    testWidgets('calls the onTap of an item once and selects it',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [leaf('Home'), leaf('Users', onTap: () => taps++)],
      )));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Users'));
      await tester.pumpAndSettle();

      expect(taps, 1);
      expect(tileOf(tester, 'Users').isSelected, isTrue);
      expect(tileOf(tester, 'Home').isSelected, isFalse);
    });

    testWidgets('neither selects nor calls onTap when onTapMenuItem refuses',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(app(
        CollapsibleSideNavigationMenu(
          menu: [leaf('Users', onTap: () => taps++)],
        ),
        onTapMenuItem: (path) => false,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Users'));
      await tester.pumpAndSettle();

      expect(taps, 0);
      expect(tileOf(tester, 'Users').isSelected, isFalse);
    });

    testWidgets('calls the onTap of a subitem once', (tester) async {
      var taps = 0;
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [
          parent('Users', [leaf('All users', onTap: () => taps++)]),
        ],
      )));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Users'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All users'));
      await tester.pumpAndSettle();

      expect(taps, 1);
      expect(tileOf(tester, 'All users').isSelected, isTrue);
    });
  });
}
