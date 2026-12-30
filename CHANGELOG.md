## 0.1.0

* `CollapsibleSideNavigationMenu.mode`: `SideNavigationMenuMode.layered` shows
  the subitems of an item in place of its level, with the way back on top
  (`backLabel`, `backIcon` and `onBack`) and the item as the current area,
  highlighted and not tapped, as in the menu of 2021 of the TRIAL Admin. It
  goes through any number of levels, opens at the level of `selectedId` and
  follows it, keeps the level on screen when the menu is rebuilt and marks the
  parents of the selected item on the levels above. The default, `nested`,
  keeps the subitems below their parent, as before.
* The levels slide in, from the right to go deeper and from the left back, in
  `layerTransitionDuration`.
* `CollapsibleTile.isCurrentArea`: the colors of a selected item, without its
  background, and no tap.
* `CollapsibleSideNavigationMenu.tileBuilder` and `SideNavigationTile`: the
  app draws the items, the way back and the current area.
* A README with the usage.

## 0.0.3

* `CollapsibleSideNavigation.headerBuilder`: the top of the menu for its
  state, such as the whole logo while the menu is open and only its T while it
  is closed. The header is laid out at the closed width while the menu is
  closed or closing, and at the open width, clipped, while it opens; the two
  states cross-fade. `header`, which was never drawn, now is, above `child`.
* Fix: the section titles fade in and out frame by frame with the menu; they
  used to keep the opacity of the last rebuild, and stay hidden after the
  menu opened.
* `CollapsibleSideNavigationMenu.sectionTitleBuilder`: the app builds the
  section titles, which the menu still fades.

## 0.0.2

* Fix: the menu calls the `onTap` of an item once, and not at all when
  `onTapMenuItem` refuses the tap. A `CollapsibleTile` given its own `onTap`
  no longer calls the item's `onTap` too.
* `SideNavigationItem.id` and `CollapsibleSideNavigationMenu.selectedId`: the
  menu selects the item of the open page, such as the current route, at any
  level.
* `CollapsibleSideNavigationMenu` takes a new `menu` without being recreated,
  and keeps the selected item by its `id`, or by its position while it exists.
* `SideNavigationStyle`, in `CollapsibleSideNavigationMenu.style`: the
  margins, padding, corners, gap between icon and label and icon size of the
  items. The defaults draw the menu as before; with a horizontal margin of 6,
  the closed menu fits in 56 px.
* Keys and `const` constructors in the public widgets, and a CI that checks
  the format, the analysis and the tests.

## 0.0.1

* TODO: Describe initial release.
