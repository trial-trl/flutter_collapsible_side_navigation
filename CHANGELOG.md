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
