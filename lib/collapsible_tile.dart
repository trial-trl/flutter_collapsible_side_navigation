import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'collapsible_side_navigation.dart';
import 'side_navigation_item.dart';
import 'side_navigation_style.dart';

class CollapsibleTile extends StatelessWidget {
  final SideNavigationItem navigationItem;

  /// Called on a tap in place of the item's own `onTap`: the menu passes one
  /// that calls the item's `onTap` once `onTapMenuItem` allows the tap.
  final Function? onTap;
  final bool isSelected;

  /// The item whose subitems a layered menu shows: in the colors of a
  /// selected item, without its background, and not tapped.
  final bool isCurrentArea;
  final bool disableInteraction;
  final AnimationController? animationController;
  final SideNavigationStyle style;

  const CollapsibleTile({
    super.key,
    required this.navigationItem,
    this.isSelected = false,
    this.isCurrentArea = false,
    this.disableInteraction = false,
    this.onTap,
    this.animationController,
    this.style = const SideNavigationStyle(),
  });

  @override
  Widget build(BuildContext context) {
    final navState = context.watch<CollapsibleSideNavigationContext>();
    final widthAnimation = Tween<double>(
      begin: navState.minWidth,
      end: navState.maxWidth,
    ).animate(navState.animationController);
    final sizedBoxAnimation = Tween<double>(
      begin: 0,
      end: style.iconLabelGap,
    ).animate(navState.animationController);

    return InkWell(
      onTap: !disableInteraction && !isCurrentArea
          ? () {
              if (onTap != null) {
                onTap!();
              } else {
                navigationItem.onTap?.call();
              }
            }
          : null,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: style.itemBorderRadius,
          color: isSelected && !isCurrentArea
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.transparent,
        ),
        margin: style.itemMargin,
        padding: style.itemPadding,
        child: AnimatedBuilder(
          animation: navState.animationController,
          builder: (context, child) => Row(
            children: [
              navigationItem.icon(
                getForegroundColor(context),
                style.iconSize ??
                    (navState.minWidth + style.itemPadding.horizontal) / 2,
              ),
              SizedBox.square(dimension: sizedBoxAnimation.value),
              Expanded(
                child: Opacity(
                  opacity: (widthAnimation.value - navState.minWidth) /
                      (navState.maxWidth - navState.minWidth),
                  child: navigationItem.right ??
                      Text(
                        navigationItem.label!,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style:
                            Theme.of(context).textTheme.labelMedium!.copyWith(
                                  color: getForegroundColor(context),
                                ),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color getForegroundColor(BuildContext context) {
    if (isSelected || isCurrentArea) {
      return Theme.of(context).colorScheme.onPrimaryContainer;
    }

    // `onBackground` and not `onSurface`, so that themes that still set
    // `onBackground` keep the color of the items
    // ignore: deprecated_member_use
    return Theme.of(context).colorScheme.onBackground;
  }
}
