import 'package:flutter/material.dart';

class SideNavigationItem {
  /// Identifies the item, at any level of the menu, such as the route of its
  /// page: `CollapsibleSideNavigationMenu.selectedId` selects by it.
  Object? id;
  bool isHeader;
  bool isBackButton;
  String? label;
  Widget Function(Color? color, double? size) icon;
  Widget? right;
  void Function()? onTap;
  List<SideNavigationItem>? children;

  SideNavigationItem({
    required this.icon,
    this.id,
    this.label,
    this.right,
    this.onTap,
    this.isHeader = false,
    this.isBackButton = false,
    this.children,
  });
}
