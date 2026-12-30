import 'package:collapsible_side_navigation/collapsible_side_navigation_menu.dart';
import 'package:collapsible_side_navigation/side_navigation_item.dart';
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

  group('selectedId', () {
    List<SideNavigationItem> menu() => [
          leaf('Home', id: '/'),
          parent('Users', id: '/users', [
            leaf('All users', id: '/users/all'),
            leaf('New user', id: '/users/new'),
          ]),
        ];

    testWidgets('selects the item with the id, and its parents, at any level',
        (tester) async {
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: menu(),
        selectedId: '/users/new',
      )));
      await tester.pumpAndSettle();

      expect(tileOf(tester, 'New user').isSelected, isTrue);
      expect(tileOf(tester, 'Users').isSelected, isTrue);
      expect(tileOf(tester, 'All users').isSelected, isFalse);
      expect(tileOf(tester, 'Home').isSelected, isFalse);
    });

    testWidgets('moves the selection when the id changes', (tester) async {
      final items = menu();
      await tester.pumpWidget(app(
        CollapsibleSideNavigationMenu(menu: items, selectedId: '/'),
      ));
      await tester.pumpAndSettle();
      expect(tileOf(tester, 'Home').isSelected, isTrue);

      await tester.pumpWidget(app(
        CollapsibleSideNavigationMenu(menu: items, selectedId: '/users/all'),
      ));
      await tester.pumpAndSettle();

      expect(tileOf(tester, 'Home').isSelected, isFalse);
      expect(tileOf(tester, 'All users').isSelected, isTrue);
    });

    testWidgets('selects nothing for an id that no item has', (tester) async {
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: menu(),
        selectedId: '/projects',
      )));
      await tester.pumpAndSettle();

      expect(tileOf(tester, 'Home').isSelected, isFalse);
      expect(tileOf(tester, 'Users').isSelected, isFalse);
    });
  });
}
