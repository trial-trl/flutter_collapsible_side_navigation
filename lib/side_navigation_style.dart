import 'package:flutter/widgets.dart';

/// The spacing and sizes of the items of the menu. The defaults are the ones
/// the menu has always had: with them and 24 px icons, the closed menu needs
/// 68 px; with a horizontal [itemMargin] of 6, as in the menu of 2021, it fits
/// in 56.
@immutable
class SideNavigationStyle {
  /// Space around each item.
  final EdgeInsets itemMargin;

  /// Space between the edges of an item and its icon and label.
  final EdgeInsets itemPadding;

  /// Corners of the background of a selected item.
  final BorderRadius itemBorderRadius;

  /// Space between the icon and the label while the menu is open; it closes
  /// with the menu.
  final double iconLabelGap;

  /// The size the menu passes to the icon builders. When null, half of the
  /// closed width plus the horizontal [itemPadding], as before.
  final double? iconSize;

  const SideNavigationStyle({
    this.itemMargin = const EdgeInsets.symmetric(
      horizontal: 12.0,
      vertical: 4.0,
    ),
    this.itemPadding = const EdgeInsets.symmetric(
      horizontal: 10.0,
      vertical: 6.0,
    ),
    this.itemBorderRadius = const BorderRadius.all(Radius.circular(10.0)),
    this.iconLabelGap = 10.0,
    this.iconSize,
  });
}
