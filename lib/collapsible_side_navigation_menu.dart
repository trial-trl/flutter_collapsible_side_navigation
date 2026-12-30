import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_expansible_panel_list.dart';
import 'collapsible_side_navigation.dart';
import 'collapsible_tile.dart';
import 'side_navigation_item.dart';
import 'side_navigation_style.dart';
import 'side_navigation_tile.dart';

/// How a menu shows the subitems of an item.
enum SideNavigationMenuMode {
  /// Below the item, which stays in its level: the default.
  nested,

  /// In place of the items of its level, with the way back on top and the
  /// item as the current area, as in the menu of 2021 of the TRIAL Admin.
  layered,
}

class CollapsibleSideNavigationMenuContext with ChangeNotifier {
  late List<int> _selected;
  List<int> get selected => _selected;
  set selected(List<int> v) {
    _selected = v;
    notifyListeners();
  }

  late List<SideNavigationItem> _navigationItems;
  List<SideNavigationItem> get navigationItems => _navigationItems;
  set navigationItems(List<SideNavigationItem> v) {
    _navigationItems = v;
    notifyListeners();
  }

  late List<int> _layer;

  /// In the layered mode, the index path of the item whose subitems are
  /// shown, the current area; empty at the top level.
  List<int> get layer => _layer;
  set layer(List<int> v) {
    _layer = v;
    notifyListeners();
  }

  CollapsibleSideNavigationMenuContext({
    List<int> selected = const [],
    List<SideNavigationItem> navigationItems = const [],
    List<int> layer = const [],
  }) {
    _selected = selected;
    _navigationItems = navigationItems;
    _layer = layer;
  }
}

class CollapsibleSideNavigationMenu extends StatefulWidget {
  final List<SideNavigationItem> menu;
  final bool onTapNestedMenuSelectFirst;

  /// The `id` of the item of the open page, at any level of the menu, such as
  /// the current route: the menu selects it, with its parents. A new value
  /// moves the selection, and null leaves the selection to the taps.
  final Object? selectedId;

  /// Spacing and sizes of the items, such as the margins that fit the closed
  /// menu in 56 px.
  final SideNavigationStyle style;

  /// Builds the title of a section (an item with `isHeader`), in place of the
  /// default one. The menu fades it in and out as it opens and closes.
  final Widget Function(BuildContext context, SideNavigationItem section)?
      sectionTitleBuilder;

  /// How the subitems of an item are shown: below it, or in place of its
  /// level.
  final SideNavigationMenuMode mode;

  /// In the layered mode, the label of the way back to the level before.
  final String backLabel;

  /// In the layered mode, the icon of the way back to the level before: by
  /// default, the arrow back at the size of the icon theme.
  final Widget Function(Color? color, double? size) backIcon;

  /// In the layered mode, called after a tap on the way back, with the path of
  /// the item whose subitems are now shown (empty at the top level).
  final void Function(List<SideNavigationItem> path)? onBack;

  /// In the layered mode, how long a level takes to slide in place of another:
  /// from the right to go deeper, from the left to go back.
  final Duration layerTransitionDuration;

  /// Draws the tiles of the menu (its items, the way back and the current
  /// area) in place of a `CollapsibleTile`, for a look of the app's own.
  final Widget Function(BuildContext context, SideNavigationTile tile)?
      tileBuilder;

  const CollapsibleSideNavigationMenu({
    super.key,
    required this.menu,
    this.onTapNestedMenuSelectFirst = false,
    this.selectedId,
    this.style = const SideNavigationStyle(),
    this.sectionTitleBuilder,
    this.mode = SideNavigationMenuMode.nested,
    this.backLabel = 'Voltar',
    this.backIcon = _backIcon,
    this.onBack,
    this.layerTransitionDuration = const Duration(milliseconds: 250),
    this.tileBuilder,
  });

  @override
  State<CollapsibleSideNavigationMenu> createState() =>
      _CollapsibleSideNavigationMenuState();
}

class _CollapsibleSideNavigationMenuState
    extends State<CollapsibleSideNavigationMenu> {
  late final CollapsibleSideNavigationMenuContext _menuState;

  /// Whether the last change of level went deeper, which sets the side the
  /// new level slides in from.
  bool _forward = true;

  @override
  void initState() {
    super.initState();
    final selected = _pathOfId(widget.menu, widget.selectedId) ?? const <int>[];
    _menuState = CollapsibleSideNavigationMenuContext(
      navigationItems: widget.menu,
      selected: selected,
      layer: _layerOf(widget.menu, selected),
    );
  }

  @override
  void didUpdateWidget(covariant CollapsibleSideNavigationMenu oldWidget) {
    super.didUpdateWidget(oldWidget);

    final menuChanged = widget.menu != oldWidget.menu;
    final selectedIdChanged = widget.selectedId != oldWidget.selectedId;
    if (!menuChanged && !selectedIdChanged) return;

    final selected = widget.selectedId != null || selectedIdChanged
        ? _pathOfId(widget.menu, widget.selectedId) ?? const <int>[]
        : _keepSelection(oldWidget.menu, widget.menu, _menuState.selected);
    // a new page opens its level; a new menu keeps the level on screen
    final layer = selectedIdChanged
        ? _layerOf(widget.menu, selected)
        : _keepLayer(oldWidget.menu, widget.menu, _menuState.layer, selected);
    if (menuChanged) {
      _menuState.navigationItems = widget.menu;
    }
    _menuState.selected = selected;
    if (!_samePath(layer, _menuState.layer)) {
      _forward = layer.length >= _menuState.layer.length;
      _menuState.layer = layer;
    }
  }

  @override
  void dispose() {
    _menuState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navState = Provider.of<CollapsibleSideNavigationContext>(context);

    return ChangeNotifierProvider.value(
      value: _menuState,
      child: Consumer<CollapsibleSideNavigationMenuContext>(
        builder: (context, menuState, child) {
          if (widget.mode == SideNavigationMenuMode.layered) {
            return renderLayer(context, menuState, navState);
          }

          return ListView.builder(
            itemBuilder: (context, counter) {
              final item = menuState.navigationItems[counter];

              if (item.isHeader) return renderSection(context, item, navState);

              return renderItemMenu(item);
            },
            itemCount: menuState.navigationItems.length,
          );
        },
      ),
    );
  }

  Widget renderSection(
    BuildContext context,
    SideNavigationItem item,
    CollapsibleSideNavigationContext navState,
  ) {
    // follows the width of the menu, frame by frame
    return AnimatedBuilder(
      animation: navState.animationController,
      builder: (context, child) => Opacity(
        opacity: (navState.widthAnimation.value - navState.minWidth) /
            (navState.maxWidth - navState.minWidth),
        child: child,
      ),
      child: widget.sectionTitleBuilder?.call(context, item) ??
          sectionTitle(context, item),
    );
  }

  /// A level of the layered menu: the way back, the current area and its
  /// subitems, or the items of the top level.
  Widget renderLayer(
    BuildContext context,
    CollapsibleSideNavigationMenuContext menuState,
    CollapsibleSideNavigationContext navState,
  ) {
    final path = _itemsOfPath(menuState.navigationItems, menuState.layer) ??
        const <SideNavigationItem>[];
    final area = path.isEmpty ? null : path.last;
    final layer = area == null ? const <int>[] : menuState.layer;
    final items = area?.children ?? menuState.navigationItems;

    final key = ValueKey('layer ${layer.join('/')}');
    final direction = _forward ? 1.0 : -1.0;

    return ClipRect(
      child: AnimatedSwitcher(
        duration: widget.layerTransitionDuration,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        layoutBuilder: (currentChild, previousChildren) => Stack(
          fit: StackFit.expand,
          children: [
            ...previousChildren,
            if (currentChild != null) currentChild
          ],
        ),
        // the new level comes from one side and the old one leaves by the other
        transitionBuilder: (child, animation) => SlideTransition(
          position: Tween<Offset>(
            begin: Offset(child.key == key ? direction : -direction, 0),
            end: Offset.zero,
          ).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: ListView(
          key: key,
          children: [
            if (area != null) ...[
              renderTile(
                context,
                SideNavigationTile(
                  item: SideNavigationItem(
                    label: widget.backLabel,
                    icon: widget.backIcon,
                  ),
                  kind: SideNavigationTileKind.back,
                  onTap: () => goBack(menuState),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                child: renderTile(
                  context,
                  SideNavigationTile(
                    item: area,
                    kind: SideNavigationTileKind.currentArea,
                    isSelected: _startsWith(menuState.selected, layer),
                  ),
                ),
              ),
            ],
            for (final (index, item) in items.indexed)
              item.isHeader
                  ? renderSection(context, item, navState)
                  : renderLayerItem(
                      context,
                      menuState,
                      item,
                      path,
                      [...layer, index],
                    ),
          ],
        ),
      ),
    );
  }

  Widget renderLayerItem(
    BuildContext context,
    CollapsibleSideNavigationMenuContext menuState,
    SideNavigationItem item,
    List<SideNavigationItem> parent,
    List<int> indexPath,
  ) {
    final currentPath = [...parent, item];
    final children = item.children;

    return Container(
      margin: item.isBackButton ? const EdgeInsets.only(bottom: 20) : null,
      child: renderTile(
        context,
        SideNavigationTile(
          item: item,
          kind: SideNavigationTileKind.item,
          isSelected: _startsWith(menuState.selected, indexPath),
          onTap: () {
            if (children == null || children.isEmpty) {
              return tapItem(menuState, item, currentPath, indexPath);
            }

            if (widget.onTapNestedMenuSelectFirst) {
              return tapItem(
                menuState,
                children.first,
                [...currentPath, children.first],
                [...indexPath, 0],
                openLayer: indexPath,
              );
            }

            tapItem(
              menuState,
              item,
              currentPath,
              indexPath,
              openLayer: indexPath,
            );
          },
        ),
      ),
    );
  }

  /// A tile drawn by `tileBuilder`, or a `CollapsibleTile`.
  Widget renderTile(BuildContext context, SideNavigationTile tile) {
    final tileBuilder = widget.tileBuilder;
    if (tileBuilder != null) return tileBuilder(context, tile);

    return CollapsibleTile(
      navigationItem: tile.item,
      isSelected: tile.isSelected,
      isCurrentArea: tile.kind == SideNavigationTileKind.currentArea,
      disableInteraction: tile.onTap == null,
      onTap: tile.onTap,
      style: widget.style,
    );
  }

  /// Back to the level before, in the layered mode.
  void goBack(CollapsibleSideNavigationMenuContext menuState) {
    final layer = menuState.layer;
    if (layer.isEmpty) return;

    _forward = false;
    menuState.layer = layer.sublist(0, layer.length - 1);
    widget.onBack?.call(
      _itemsOfPath(menuState.navigationItems, menuState.layer) ?? const [],
    );
  }

  Widget sectionTitle(BuildContext context, SideNavigationItem item) {
    return SizedBox(
      height: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Text(
              item.label!,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const Divider(height: 1.0)
        ],
      ),
    );
  }

  Widget renderItemMenu(
    SideNavigationItem item, [
    List<SideNavigationItem> parent = const [],
  ]) {
    return Consumer<CollapsibleSideNavigationMenuContext>(
      builder: (context, menuState, child) {
        final currentPath = [...parent, item];
        final currentIndexPath = convertItemsToPath(
          currentPath,
          menuState.navigationItems,
        );
        final isSelected = menuState.selected.isNotEmpty &&
            currentIndexPath.indexed.every(
              (e) => menuState.selected.elementAtOrNull(e.$1) == e.$2,
            );

        if (item.children != null && item.children!.isNotEmpty) {
          return Container(
            margin:
                item.isBackButton ? const EdgeInsets.only(bottom: 20) : null,
            child: AppExpansionPanelList(
              elevation: 0,
              expansionCallback: (panelIndex, isExpanded) {
                if (widget.onTapNestedMenuSelectFirst) {
                  tapItem(
                    menuState,
                    item.children!.first,
                    currentPath,
                    [...currentIndexPath, 0],
                  );
                  return;
                }

                tapItem(
                  menuState,
                  item,
                  currentPath,
                  currentIndexPath,
                );
              },
              children: [
                ExpansionPanel(
                  canTapOnHeader: true,
                  backgroundColor: Colors.transparent,
                  // the panel takes the tap
                  headerBuilder: (context, isExpanded) => renderTile(
                    context,
                    SideNavigationTile(
                      item: item,
                      kind: SideNavigationTileKind.item,
                      isSelected: isSelected,
                    ),
                  ),
                  body: Container(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withAlpha(60),
                    child: Column(
                      children: item.children!
                          .map(
                            (nestedItem) => renderItemMenu(
                              nestedItem,
                              currentPath,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  isExpanded: isSelected,
                ),
              ],
            ),
          );
        }

        return Container(
          margin: item.isBackButton ? const EdgeInsets.only(bottom: 20) : null,
          child: renderTile(
            context,
            SideNavigationTile(
              item: item,
              kind: SideNavigationTileKind.item,
              isSelected: isSelected,
              onTap: () => tapItem(
                menuState,
                item,
                currentPath,
                currentIndexPath,
              ),
            ),
          ),
        );
      },
    );
  }

  void tapItem(
    CollapsibleSideNavigationMenuContext menuState,
    SideNavigationItem item,
    List<SideNavigationItem> currentPath,
    List<int> currentIndexPath, {
    List<int>? openLayer,
  }) {
    final navState = Provider.of<CollapsibleSideNavigationContext>(
      context,
      listen: false,
    );

    if (navState.onTapMenuItem != null) {
      final canSelect = navState.onTapMenuItem!(currentPath);

      if (!canSelect) return;
    }

    menuState.selected = currentIndexPath;
    if (openLayer != null) {
      _forward = true;
      menuState.layer = openLayer;
    }

    if (item.onTap != null) {
      item.onTap!();
    }
  }

  List<int> convertItemsToPath(
    List<SideNavigationItem> items,
    List<SideNavigationItem> startReference,
  ) {
    final List<int> path = [];
    List<SideNavigationItem> reference = startReference;

    for (final item in items) {
      final foundIndex = convertItemToPath(item, reference);

      if (foundIndex >= 0) {
        if (item.children != null && item.children!.isNotEmpty) {
          reference = item.children!;
        }
        path.add(foundIndex);
      }
    }

    return path;
  }

  convertItemToPath(
    SideNavigationItem item,
    List<SideNavigationItem> reference,
  ) {
    final foundIndex = reference.indexOf(item);

    if (foundIndex >= 0) {
      return foundIndex;
    }

    return -1;
  }
}

/// The index path of the item whose `id` is [id], at any level of [items], or
/// null when no item has it.
List<int>? _pathOfId(List<SideNavigationItem> items, Object? id) {
  if (id == null) return null;

  for (final (index, item) in items.indexed) {
    if (item.id == id) return [index];

    final children = item.children;
    if (children != null && children.isNotEmpty) {
      final path = _pathOfId(children, id);
      if (path != null) return [index, ...path];
    }
  }

  return null;
}

/// The items of [items] along the index [path], or null when the path no
/// longer exists.
List<SideNavigationItem>? _itemsOfPath(
  List<SideNavigationItem> items,
  List<int> path,
) {
  final result = <SideNavigationItem>[];
  var level = items;

  for (final index in path) {
    if (index < 0 || index >= level.length) return null;

    result.add(level[index]);
    level = level[index].children ?? const [];
  }

  return result;
}

/// The selection of [oldMenu] in [newMenu]: the same item when it has an
/// `id`; otherwise the same position, while it still exists.
List<int> _keepSelection(
  List<SideNavigationItem> oldMenu,
  List<SideNavigationItem> newMenu,
  List<int> selected,
) {
  if (selected.isEmpty) return selected;

  final id = _itemsOfPath(oldMenu, selected)?.last.id;
  if (id != null) return _pathOfId(newMenu, id) ?? const [];

  return _itemsOfPath(newMenu, selected) != null ? selected : const [];
}

/// The level that shows the selected item: the item itself when it has
/// subitems, otherwise the closest parent; empty at the top level.
List<int> _layerOf(List<SideNavigationItem> menu, List<int> selected) {
  final items = _itemsOfPath(menu, selected) ?? const <SideNavigationItem>[];

  for (var depth = items.length; depth > 0; depth--) {
    final children = items[depth - 1].children;
    if (children != null && children.isNotEmpty) {
      return selected.sublist(0, depth);
    }
  }

  return const [];
}

/// The level of [oldMenu] in [newMenu], found like a selection, while it
/// still has subitems; otherwise the level of [selected].
List<int> _keepLayer(
  List<SideNavigationItem> oldMenu,
  List<SideNavigationItem> newMenu,
  List<int> layer,
  List<int> selected,
) {
  if (layer.isEmpty) return layer;

  final kept = _keepSelection(oldMenu, newMenu, layer);
  final children = _itemsOfPath(newMenu, kept)?.lastOrNull?.children;
  if (children != null && children.isNotEmpty) return kept;

  return _layerOf(newMenu, selected);
}

/// Whether [path] starts with [prefix], which is not empty: an item is
/// selected when its path starts the path of the selection.
bool _startsWith(List<int> path, List<int> prefix) =>
    prefix.isNotEmpty &&
    prefix.length <= path.length &&
    prefix.indexed.every((e) => path[e.$1] == e.$2);

bool _samePath(List<int> a, List<int> b) =>
    a.length == b.length && a.indexed.every((e) => b[e.$1] == e.$2);

/// The arrow back, at the size of the icon theme: the size the menu suggests
/// is too big for its default margins.
Widget _backIcon(Color? color, double? size) =>
    Icon(Icons.arrow_back, color: color);
