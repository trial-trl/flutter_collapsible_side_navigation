import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'collapsible_side_navigation.dart';
import 'side_navigation_item.dart';

class CollapsibleTile extends StatelessWidget {
  final SideNavigationItem navigationItem;

  /// Called on a tap in place of the item's own `onTap`: the menu passes one
  /// that calls the item's `onTap` once `onTapMenuItem` allows the tap.
  final Function? onTap;
  final bool isSelected;
  final bool disableInteraction;
  final AnimationController? animationController;

  const CollapsibleTile({
    super.key,
    required this.navigationItem,
    this.isSelected = false,
    this.disableInteraction = false,
    this.onTap,
    this.animationController,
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
      end: 10,
    ).animate(navState.animationController);

    const horizontalPadding = 10.0;

    return InkWell(
      onTap: !disableInteraction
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
          borderRadius: const BorderRadius.all(Radius.circular(10.0)),
          color: isSelected
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.transparent,
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: 12.0,
          vertical: 4.0,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 6.0,
        ),
        child: AnimatedBuilder(
          animation: navState.animationController,
          builder: (context, child) => Row(
            children: [
              navigationItem.icon(
                getForegroundColor(context),
                (navState.minWidth + (horizontalPadding * 2)) / 2,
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
    if (isSelected) return Theme.of(context).colorScheme.onPrimaryContainer;

    // `onBackground` and not `onSurface`, so that themes that still set
    // `onBackground` keep the color of the items
    // ignore: deprecated_member_use
    return Theme.of(context).colorScheme.onBackground;
  }
}
