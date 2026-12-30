import 'package:flutter/widgets.dart';

import 'side_navigation_item.dart';

/// The kind of a tile of the menu.
enum SideNavigationTileKind {
  /// An item of the menu.
  item,

  /// The way back to the level before, in the layered mode.
  back,

  /// The item whose subitems a layered menu shows, on top of them.
  currentArea,
}

/// What the menu passes to `CollapsibleSideNavigationMenu.tileBuilder` to
/// draw a tile in place of a `CollapsibleTile`.
@immutable
class SideNavigationTile {
  /// The item of the tile; for the way back, one with the label and icon of
  /// the way back.
  final SideNavigationItem item;

  final SideNavigationTileKind kind;

  /// Whether the item, or one of its subitems, is selected.
  final bool isSelected;

  /// What a tap does. Null for the current area, which is not tapped, and for
  /// an item with subitems in the nested mode, whose panel takes the tap.
  final VoidCallback? onTap;

  const SideNavigationTile({
    required this.item,
    required this.kind,
    this.isSelected = false,
    this.onTap,
  });
}
