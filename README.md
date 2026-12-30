# collapsible_side_navigation

The collapsible side menu of the TRIAL, born from the menu of the TRIAL Admin:
it opens on hover or with a toggle, and closes down to its icons.

## Usage

```dart
CollapsibleSideNavigation(
  minWidth: 56,
  // the whole logo with the menu open, only its T with it closed
  headerBuilder: (context, isCollapsed) =>
      isCollapsed ? const LogoT() : const Logo(),
  child: Column(
    children: [
      Expanded(
        child: CollapsibleSideNavigationMenu(
          mode: SideNavigationMenuMode.layered,
          // the item of the open page, such as the current route
          selectedId: currentRoute,
          // fits the closed menu in 56 px with 24 px icons
          style: const SideNavigationStyle(
            itemMargin: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          ),
          menu: [
            SideNavigationItem(
              label: 'TRIAL',
              isHeader: true,
              icon: (color, size) => const SizedBox.shrink(),
            ),
            SideNavigationItem(
              id: '/users',
              label: 'Users',
              icon: (color, size) => Icon(Icons.group, color: color),
              onTap: () => open('/users'),
              children: [
                SideNavigationItem(
                  id: '/users/new',
                  label: 'New user',
                  icon: (color, size) => Icon(Icons.person_add, color: color),
                  onTap: () => open('/users/new'),
                ),
              ],
            ),
          ],
        ),
      ),
      const CollapsibleSideNavigationMaterialToggle(),
    ],
  ),
)
```

## Features

- **Collapse modes** (`collapseMode`): `AUTO` opens on hover, `MANUAL` with
  `CollapsibleSideNavigationMaterialToggle` or the context
  (`CollapsibleSideNavigationContext.expand`, `collapse`, `toggle`), and `NONE`
  stays open.
- **Subitems** (`mode`): `nested`, the default, opens them below their parent;
  `layered` shows them in place of their level, with the way back on top
  (`backLabel`, `backIcon`, `onBack`) and the parent as the current area, at
  any depth, sliding between the levels (`layerTransitionDuration`).
- **Selection** (`selectedId`): the item whose `id` is the open page, at any
  level, with its parents; a layered menu opens at its level. A new `menu`
  keeps the selection and the level on screen without recreating the widget.
- **Header** (`headerBuilder`): the top of the menu for its closed state.
- **Look**: `SideNavigationStyle` sets the margins, padding, corners and icon
  size of the default tiles; `tileBuilder` draws the items, the way back and
  the current area, and `sectionTitleBuilder` the section titles.
- **Taps** (`onTapMenuItem`): return false to refuse a tap, which then neither
  selects the item nor calls its `onTap`.

## Development

Flutter comes from `.fvmrc` (`fvm flutter ...`). Before a pull request:
`dart format lib test`, `flutter analyze` and `flutter test`, as in the CI.
