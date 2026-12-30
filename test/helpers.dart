import 'package:collapsible_side_navigation/collapsible_side_navigation.dart';
import 'package:collapsible_side_navigation/collapsible_tile.dart';
import 'package:collapsible_side_navigation/side_navigation_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A leaf of the menu, with a 24 px icon.
SideNavigationItem leaf(String label, {Object? id, void Function()? onTap}) =>
    SideNavigationItem(
      id: id,
      label: label,
      icon: (color, size) => Icon(Icons.circle, color: color, size: 24),
      onTap: onTap,
    );

/// An item with subitems.
SideNavigationItem parent(
  String label,
  List<SideNavigationItem> children, {
  Object? id,
}) =>
    SideNavigationItem(
      id: id,
      label: label,
      icon: (color, size) => Icon(Icons.folder, color: color, size: 24),
      children: children,
    );

/// The title of a section.
SideNavigationItem section(String label) => SideNavigationItem(
      label: label,
      isHeader: true,
      icon: (color, size) => const SizedBox.shrink(),
    );

/// The menu at the left of an empty page, open unless [collapsed].
Widget app(
  Widget menu, {
  bool collapsed = false,
  double minWidth = 56.0,
  bool Function(List<SideNavigationItem> path)? onTapMenuItem,
}) =>
    MaterialApp(
      home: Scaffold(
        body: Row(
          children: [
            CollapsibleSideNavigation(
              collapseMode: CollapseSideNavigationMode.MANUAL,
              startCollapsed: collapsed,
              minWidth: minWidth,
              onTapMenuItem: onTapMenuItem,
              child: menu,
            ),
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );

/// The tile that shows [label].
CollapsibleTile tileOf(WidgetTester tester, String label) =>
    tester.widget<CollapsibleTile>(
      find.ancestor(
          of: find.text(label), matching: find.byType(CollapsibleTile)),
    );
