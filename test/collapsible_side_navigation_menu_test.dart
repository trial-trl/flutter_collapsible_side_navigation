import 'package:collapsible_side_navigation/collapsible_side_navigation.dart';
import 'package:collapsible_side_navigation/collapsible_side_navigation_menu.dart';
import 'package:collapsible_side_navigation/collapsible_side_navigation_toggle.dart';
import 'package:collapsible_side_navigation/side_navigation_item.dart';
import 'package:collapsible_side_navigation/side_navigation_style.dart';
import 'package:flutter/material.dart';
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

  group('new menu', () {
    testWidgets('shows a new menu without recreating the widget',
        (tester) async {
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [leaf('Home'), leaf('Users')],
      )));
      await tester.pumpAndSettle();
      final state = tester.state(find.byType(CollapsibleSideNavigationMenu));

      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [leaf('Projects'), leaf('Finances')],
      )));
      await tester.pumpAndSettle();

      expect(find.text('Projects'), findsOneWidget);
      expect(find.text('Finances'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
      expect(
        tester.state(find.byType(CollapsibleSideNavigationMenu)),
        same(state),
      );
    });

    testWidgets('keeps the selected item by its id', (tester) async {
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [leaf('Home', id: '/'), leaf('Users', id: '/users')],
      )));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Users'));
      await tester.pumpAndSettle();

      // new items, in another order
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [
          leaf('Users', id: '/users'),
          leaf('Projects', id: '/projects'),
          leaf('Home', id: '/'),
        ],
      )));
      await tester.pumpAndSettle();

      expect(tileOf(tester, 'Users').isSelected, isTrue);
      expect(tileOf(tester, 'Projects').isSelected, isFalse);
    });

    testWidgets(
        'keeps the position of an item without id while it exists, '
        'and clears it when it does not', (tester) async {
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [leaf('Home'), leaf('Users')],
      )));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Users'));
      await tester.pumpAndSettle();

      // rebuilt with new objects, as an app does on every build
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [leaf('Home'), leaf('Users')],
      )));
      await tester.pumpAndSettle();
      expect(tileOf(tester, 'Users').isSelected, isTrue);

      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [leaf('Home')],
      )));
      await tester.pumpAndSettle();
      expect(tileOf(tester, 'Home').isSelected, isFalse);
    });

    testWidgets('follows selectedId in the new menu', (tester) async {
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [leaf('Home', id: '/')],
        selectedId: '/users',
      )));
      await tester.pumpAndSettle();

      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [leaf('Home', id: '/'), leaf('Users', id: '/users')],
        selectedId: '/users',
      )));
      await tester.pumpAndSettle();

      expect(tileOf(tester, 'Users').isSelected, isTrue);
    });
  });

  group('style', () {
    testWidgets('keeps the margins of before by default', (tester) async {
      await tester.pumpWidget(app(
        CollapsibleSideNavigationMenu(menu: [leaf('Home')]),
        collapsed: true,
        minWidth: 68,
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // 12 of margin, 10 of padding and half of the 24 px icon
      expect(tester.getCenter(find.byIcon(Icons.circle)).dx, 34);
    });

    testWidgets('fits the closed menu in 56 px with a margin of 6',
        (tester) async {
      await tester.pumpWidget(app(
        CollapsibleSideNavigationMenu(
          menu: [
            leaf('Home'),
            parent('Users', [leaf('All users')])
          ],
          style: const SideNavigationStyle(
            itemMargin: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          ),
        ),
        collapsed: true,
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(tester.getCenter(find.byIcon(Icons.circle).first).dx, 28);
      expect(tester.getCenter(find.byIcon(Icons.folder)).dx, 28);
    });

    testWidgets('passes iconSize to the icon builders', (tester) async {
      double? asked;
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [
          SideNavigationItem(
            label: 'Home',
            icon: (color, size) {
              asked = size;
              return Icon(Icons.home, color: color, size: size);
            },
          ),
        ],
        style: const SideNavigationStyle(iconSize: 24),
      )));
      await tester.pumpAndSettle();

      expect(asked, 24);
    });
  });

  group('sections', () {
    Widget sectionApp(Widget menu) => MaterialApp(
          // the default title is 40 px high, for titles of 14 px
          theme: ThemeData(
            textTheme: const TextTheme(headlineMedium: TextStyle(fontSize: 14)),
          ),
          home: Scaffold(
            body: Row(
              children: [
                CollapsibleSideNavigation(
                  collapseMode: CollapseSideNavigationMode.MANUAL,
                  // the default margins need 68 px for 24 px icons
                  minWidth: 68,
                  child: Column(
                    children: [
                      Expanded(child: menu),
                      const CollapsibleSideNavigationMaterialToggle(),
                    ],
                  ),
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
        );

    double opacityOf(WidgetTester tester, String label) => tester
        .widget<Opacity>(
          find.ancestor(of: find.text(label), matching: find.byType(Opacity)),
        )
        .opacity;

    testWidgets('fade the section titles in as the menu opens', (tester) async {
      await tester.pumpWidget(sectionApp(CollapsibleSideNavigationMenu(
        menu: [section('Agency'), leaf('Agents')],
      )));
      await tester.pumpAndSettle();
      expect(opacityOf(tester, 'Agency'), 0);

      await tester.tap(find.byType(CollapsibleSideNavigationMaterialToggle));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(opacityOf(tester, 'Agency'), inExclusiveRange(0, 1));

      await tester.pumpAndSettle();
      expect(opacityOf(tester, 'Agency'), 1);
    });

    testWidgets('build the section titles with sectionTitleBuilder',
        (tester) async {
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [section('Agency'), leaf('Agents')],
        sectionTitleBuilder: (context, section) =>
            Text('Section ${section.label}'),
      )));
      await tester.pumpAndSettle();

      expect(find.text('Section Agency'), findsOneWidget);
      expect(find.text('Agency'), findsNothing);
    });
  });
}
