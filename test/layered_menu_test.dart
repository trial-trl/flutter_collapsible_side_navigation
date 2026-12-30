import 'package:collapsible_side_navigation/collapsible_side_navigation_menu.dart';
import 'package:collapsible_side_navigation/side_navigation_item.dart';
import 'package:collapsible_side_navigation/side_navigation_style.dart';
import 'package:collapsible_side_navigation/side_navigation_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

List<SideNavigationItem> menu({void Function()? onTapUsers}) => [
      leaf('Home', id: '/'),
      section('Agency'),
      parent('Agents', id: '/agents', [
        parent('Taina', id: '/agents/taina', [
          leaf('Routines', id: '/agents/taina/routines'),
          leaf('Tools', id: '/agents/taina/tools'),
        ]),
        leaf('Talia', id: '/agents/talia'),
      ]),
      SideNavigationItem(
        id: '/users',
        label: 'Users',
        icon: (color, size) => Icon(Icons.group, color: color, size: 24),
        onTap: onTapUsers,
        children: [
          leaf('All users', id: '/users/all'),
          leaf('New user', id: '/users/new'),
        ],
      ),
    ];

Widget layered({
  List<SideNavigationItem>? items,
  Object? selectedId,
  bool selectFirst = false,
  void Function(List<SideNavigationItem> path)? onBack,
  bool Function(List<SideNavigationItem> path)? onTapMenuItem,
  Duration duration = const Duration(milliseconds: 250),
}) =>
    app(
      CollapsibleSideNavigationMenu(
        menu: items ?? menu(),
        mode: SideNavigationMenuMode.layered,
        selectedId: selectedId,
        onTapNestedMenuSelectFirst: selectFirst,
        onBack: onBack,
        layerTransitionDuration: duration,
        sectionTitleBuilder: (context, section) => Text(section.label!),
      ),
      onTapMenuItem: onTapMenuItem,
    );

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the top level without the subitems', (tester) async {
    await tester.pumpWidget(layered());
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Agency'), findsOneWidget);
    expect(find.text('Users'), findsOneWidget);
    expect(find.text('All users'), findsNothing);
    expect(find.text('Voltar'), findsNothing);
  });

  testWidgets(
      'opens the subitems in place of the level, '
      'below the way back and the current area', (tester) async {
    await tester.pumpWidget(layered());
    await tester.pumpAndSettle();

    await tapText(tester, 'Users');

    expect(find.text('Home'), findsNothing);
    expect(find.text('All users'), findsOneWidget);
    expect(find.text('New user'), findsOneWidget);
    final back = tester.getTopLeft(find.text('Voltar')).dy;
    final area = tester.getTopLeft(find.text('Users')).dy;
    expect(back, lessThan(area));
    expect(area, lessThan(tester.getTopLeft(find.text('All users')).dy));
    expect(tileOf(tester, 'Users').isCurrentArea, isTrue);
  });

  testWidgets('goes back to the level before', (tester) async {
    List<SideNavigationItem>? backTo;
    await tester.pumpWidget(layered(onBack: (path) => backTo = path));
    await tester.pumpAndSettle();
    await tapText(tester, 'Users');

    await tapText(tester, 'Voltar');

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('All users'), findsNothing);
    expect(backTo, isEmpty);
  });

  testWidgets('goes through several levels and back', (tester) async {
    final backs = <String>[];
    await tester.pumpWidget(layered(
      onBack: (path) => backs.add(path.map((e) => e.label).join('/')),
    ));
    await tester.pumpAndSettle();

    await tapText(tester, 'Agents');
    await tapText(tester, 'Taina');
    expect(tileOf(tester, 'Taina').isCurrentArea, isTrue);
    expect(find.text('Routines'), findsOneWidget);
    expect(find.text('Talia'), findsNothing);

    await tapText(tester, 'Voltar');
    expect(tileOf(tester, 'Agents').isCurrentArea, isTrue);
    expect(find.text('Talia'), findsOneWidget);

    await tapText(tester, 'Voltar');
    expect(find.text('Home'), findsOneWidget);
    expect(backs, ['Agents', '']);
  });

  testWidgets('does not tap the current area', (tester) async {
    var taps = 0;
    await tester.pumpWidget(layered(items: menu(onTapUsers: () => taps++)));
    await tester.pumpAndSettle();
    await tapText(tester, 'Users');
    expect(taps, 1);

    await tapText(tester, 'Users');

    expect(taps, 1);
    expect(tileOf(tester, 'Users').isCurrentArea, isTrue);
  });

  testWidgets('selects the first subitem with onTapNestedMenuSelectFirst',
      (tester) async {
    await tester.pumpWidget(layered(selectFirst: true));
    await tester.pumpAndSettle();

    await tapText(tester, 'Users');

    expect(tileOf(tester, 'All users').isSelected, isTrue);
    expect(tileOf(tester, 'Users').isCurrentArea, isTrue);
  });

  testWidgets('stays when onTapMenuItem refuses the tap', (tester) async {
    await tester.pumpWidget(layered(onTapMenuItem: (path) => false));
    await tester.pumpAndSettle();

    await tapText(tester, 'Users');

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('All users'), findsNothing);
  });

  testWidgets('opens at the level of selectedId', (tester) async {
    await tester.pumpWidget(layered(selectedId: '/agents/taina/routines'));
    await tester.pumpAndSettle();

    expect(tileOf(tester, 'Taina').isCurrentArea, isTrue);
    expect(tileOf(tester, 'Routines').isSelected, isTrue);
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('opens the level of an item with subitems as its own',
      (tester) async {
    await tester.pumpWidget(layered(selectedId: '/agents'));
    await tester.pumpAndSettle();

    expect(tileOf(tester, 'Agents').isCurrentArea, isTrue);
    expect(find.text('Taina'), findsOneWidget);
  });

  testWidgets('follows a new selectedId to its level', (tester) async {
    final items = menu();
    await tester.pumpWidget(layered(items: items, selectedId: '/'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);

    await tester.pumpWidget(layered(items: items, selectedId: '/users/new'));
    await tester.pumpAndSettle();

    expect(tileOf(tester, 'Users').isCurrentArea, isTrue);
    expect(tileOf(tester, 'New user').isSelected, isTrue);
  });

  testWidgets('marks the parent of the selected item on the level above',
      (tester) async {
    await tester.pumpWidget(layered(selectedId: '/users/new'));
    await tester.pumpAndSettle();

    await tapText(tester, 'Voltar');

    expect(tileOf(tester, 'Users').isSelected, isTrue);
    expect(tileOf(tester, 'Home').isSelected, isFalse);
  });

  testWidgets('keeps the level on screen when the menu is rebuilt',
      (tester) async {
    await tester.pumpWidget(layered());
    await tester.pumpAndSettle();
    await tapText(tester, 'Agents');

    // new items, as an app builds them on every build
    await tester.pumpWidget(layered(items: menu()));
    await tester.pumpAndSettle();
    expect(tileOf(tester, 'Agents').isCurrentArea, isTrue);

    await tapText(tester, 'Voltar');
    await tester.pumpWidget(layered(items: menu()));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('fits the levels in the closed menu', (tester) async {
    await tester.pumpWidget(app(
      CollapsibleSideNavigationMenu(
        menu: menu(),
        mode: SideNavigationMenuMode.layered,
        selectedId: '/users/new',
        style: const SideNavigationStyle(
          itemMargin: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        ),
      ),
      collapsed: true,
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(tester.getCenter(find.byIcon(Icons.arrow_back)).dx, 28);
  });

  testWidgets('slides the deeper level in from the right', (tester) async {
    await tester.pumpWidget(layered());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Users'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // both levels on screen, the new one at the right of the old one
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('All users'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('All users')).dx,
      greaterThan(tester.getTopLeft(find.text('Home')).dx),
    );

    await tester.pumpAndSettle();
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('slides the level before in from the left', (tester) async {
    await tester.pumpWidget(layered());
    await tester.pumpAndSettle();
    await tapText(tester, 'Users');

    await tester.tap(find.text('Voltar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      tester.getTopLeft(find.text('Home')).dx,
      lessThan(tester.getTopLeft(find.text('All users')).dx),
    );

    await tester.pumpAndSettle();
    expect(find.text('All users'), findsNothing);
  });

  testWidgets('switches at once with no transition time', (tester) async {
    await tester.pumpWidget(layered(duration: Duration.zero));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Users'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Home'), findsNothing);
    expect(find.text('All users'), findsOneWidget);
  });

  group('tileBuilder', () {
    Widget tile(BuildContext context, SideNavigationTile tile) => TextButton(
          onPressed: tile.onTap,
          child:
              Text('${tile.kind.name} ${tile.item.label} ${tile.isSelected}'),
        );

    testWidgets('draws the items, the way back and the current area',
        (tester) async {
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: menu(),
        mode: SideNavigationMenuMode.layered,
        sectionTitleBuilder: (context, section) => Text(section.label!),
        tileBuilder: tile,
      )));
      await tester.pumpAndSettle();
      expect(find.text('item Home false'), findsOneWidget);

      await tapText(tester, 'item Users false');

      expect(find.text('back Voltar false'), findsOneWidget);
      expect(find.text('currentArea Users true'), findsOneWidget);
      expect(find.text('item All users false'), findsOneWidget);

      await tapText(tester, 'back Voltar false');
      expect(find.text('item Users true'), findsOneWidget);
    });

    testWidgets('draws the items of the nested menu', (tester) async {
      await tester.pumpWidget(app(CollapsibleSideNavigationMenu(
        menu: [
          leaf('Home'),
          parent('Users', [leaf('All users')])
        ],
        tileBuilder: tile,
      )));
      await tester.pumpAndSettle();

      await tapText(tester, 'item Home false');

      expect(find.text('item Home true'), findsOneWidget);
      expect(find.text('item Users false'), findsOneWidget);
    });
  });
}
