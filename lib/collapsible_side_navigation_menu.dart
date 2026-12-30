import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_expansible_panel_list.dart';
import 'collapsible_side_navigation.dart';
import 'collapsible_tile.dart';
import 'side_navigation_item.dart';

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

  CollapsibleSideNavigationMenuContext({
    List<int> selected = const [],
    List<SideNavigationItem> navigationItems = const [],
  }) {
    _selected = selected;
    _navigationItems = navigationItems;
  }
}

class CollapsibleSideNavigationMenu extends StatefulWidget {
  final List<SideNavigationItem> menu;
  final bool onTapNestedMenuSelectFirst;

  /// The `id` of the item of the open page, at any level of the menu, such as
  /// the current route: the menu selects it, with its parents. A new value
  /// moves the selection, and null leaves the selection to the taps.
  final Object? selectedId;

  const CollapsibleSideNavigationMenu({
    super.key,
    required this.menu,
    this.onTapNestedMenuSelectFirst = false,
    this.selectedId,
  });

  @override
  State<CollapsibleSideNavigationMenu> createState() =>
      _CollapsibleSideNavigationMenuState();
}

class _CollapsibleSideNavigationMenuState
    extends State<CollapsibleSideNavigationMenu> {
  late final CollapsibleSideNavigationMenuContext _menuState;

  @override
  void initState() {
    super.initState();
    _menuState = CollapsibleSideNavigationMenuContext(
      navigationItems: widget.menu,
      selected: _pathOfId(widget.menu, widget.selectedId) ?? const [],
    );
  }

  @override
  void didUpdateWidget(covariant CollapsibleSideNavigationMenu oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selectedId != oldWidget.selectedId) {
      _menuState.selected =
          _pathOfId(_menuState.navigationItems, widget.selectedId) ?? const [];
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
          return ListView.builder(
            itemBuilder: (context, counter) {
              final item = menuState.navigationItems[counter];

              if (item.isHeader) {
                return Opacity(
                  opacity: (navState.widthAnimation.value - navState.minWidth) /
                      (navState.maxWidth - navState.minWidth),
                  child: SizedBox(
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
                  ),
                );
              }

              return renderItemMenu(item);
            },
            itemCount: menuState.navigationItems.length,
          );
        },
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
                  headerBuilder: (context, isExpanded) => CollapsibleTile(
                    isSelected: isSelected,
                    navigationItem: item,
                    disableInteraction: true,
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
          child: CollapsibleTile(
            onTap: () => tapItem(
              menuState,
              item,
              currentPath,
              currentIndexPath,
            ),
            isSelected: isSelected,
            navigationItem: item,
          ),
        );
      },
    );
  }

  void tapItem(
    CollapsibleSideNavigationMenuContext menuState,
    SideNavigationItem item,
    List<SideNavigationItem> currentPath,
    List<int> currentIndexPath,
  ) {
    final navState = Provider.of<CollapsibleSideNavigationContext>(
      context,
      listen: false,
    );

    if (navState.onTapMenuItem != null) {
      final canSelect = navState.onTapMenuItem!(currentPath);

      if (!canSelect) return;
    }

    menuState.selected = currentIndexPath;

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
