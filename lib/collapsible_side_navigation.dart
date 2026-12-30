library collapsible_side_navigation;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import 'side_navigation_item.dart';

// the names are part of the public API, so they keep their case
enum CollapseSideNavigationMode {
  // ignore: constant_identifier_names
  AUTO,
  // ignore: constant_identifier_names
  MANUAL,
  // ignore: constant_identifier_names
  NONE,
}

/// Builds the top of the menu for its state, such as the whole logo while the
/// menu is open and only its first letter while it is closed. [isCollapsed]
/// changes as soon as the menu starts to close or to open.
typedef CollapsibleSideNavigationHeaderBuilder = Widget Function(
  BuildContext context,
  bool isCollapsed,
);

class CollapsibleSideNavigation extends StatefulWidget {
  /// Drawn at the top of the menu, above [child].
  final Widget? header;

  /// Builds the top of the menu, in place of [header]: at the closed width
  /// while the menu is closed or closing, and at the open width while it is
  /// open or opening, clipped until the menu is wide enough. The two states
  /// cross-fade.
  final CollapsibleSideNavigationHeaderBuilder? headerBuilder;
  final double maxWidth;
  final double minWidth;
  final double elevation;
  final Widget? child;
  final CollapseSideNavigationMode collapseMode;
  final bool startCollapsed;
  final bool Function(List<SideNavigationItem> path)? onTapMenuItem;

  const CollapsibleSideNavigation({
    super.key,
    this.header,
    this.headerBuilder,
    this.maxWidth = 250.0,
    this.minWidth = 56.0,
    this.elevation = 12.0,
    this.collapseMode = CollapseSideNavigationMode.AUTO,
    this.startCollapsed = true,
    this.onTapMenuItem,
    this.child,
  });

  @override
  createState() => _CollapsibleSideNavigationController();
}

class CollapsibleSideNavigationContextConsumer extends StatelessWidget {
  final Widget? child;
  final Widget Function(BuildContext, CollapsibleSideNavigationContext, Widget?)
      builder;

  const CollapsibleSideNavigationContextConsumer({
    super.key,
    required this.builder,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CollapsibleSideNavigationContext>(
      builder: builder,
      child: child,
    );
  }
}

class CollapsibleSideNavigationContextProvider extends StatelessWidget {
  final Widget? child;
  final Widget Function(BuildContext, Widget?)? builder;

  const CollapsibleSideNavigationContextProvider({
    super.key,
    this.child,
    this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CollapsibleSideNavigationContext(),
      builder: builder,
      child: child,
    );
  }
}

class CollapsibleSideNavigationContext with ChangeNotifier {
  bool _notifyScheduled = false;

  /// Avisa os ouvintes sem marcar widgets como sujos no meio de um build:
  /// durante a fase de build/layout o aviso vai para depois do quadro.
  void _notify() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase != SchedulerPhase.persistentCallbacks &&
        phase != SchedulerPhase.midFrameMicrotasks) {
      notifyListeners();
      return;
    }
    if (_notifyScheduled) return;
    _notifyScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _notifyScheduled = false;
      if (_disposed) return;
      notifyListeners();
    });
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void init({
    required AnimationController animationController,
    required double maxWidth,
    required double minWidth,
    required bool isCollapsed,
    required CollapseSideNavigationMode collapseMode,
  }) {
    if (isInitialized) return;

    _maxWidth = maxWidth;
    _minWidth = minWidth;
    _isCollapsed = isCollapsed;
    _collapseMode = collapseMode;
    _animationController = animationController;
    if (_collapseMode == CollapseSideNavigationMode.NONE) _isCollapsed = false;
    _createWidthAnimation();
    _initialized = true;
    _notify();
  }

  bool Function(List<SideNavigationItem> path)? onTapMenuItem;

  bool _initialized = false;
  bool get isInitialized => _initialized;

  late double _maxWidth;
  double get maxWidth => _maxWidth;
  set maxWidth(double v) {
    _maxWidth = v;
    _createWidthAnimation();
    _notify();
  }

  late double _minWidth;
  double get minWidth => _minWidth;
  set minWidth(double v) {
    _minWidth = v;
    _createWidthAnimation();
    _notify();
  }

  late bool _isCollapsed;
  bool get isCollapsed => _isCollapsed;
  set isCollapsed(bool v) {
    _isCollapsed = v;
    _notify();
  }

  void toggle() {
    if (!isCollapsed) {
      collapse();
    } else {
      expand();
    }
  }

  void expand() {
    isCollapsed = false;
    animationController.forward();
  }

  void collapse() {
    isCollapsed = true;
    animationController.reverse();
  }

  late CollapseSideNavigationMode _collapseMode;
  CollapseSideNavigationMode get collapseMode => _collapseMode;
  set collapseMode(CollapseSideNavigationMode v) {
    _collapseMode = v;
    _notify();
  }

  late AnimationController _animationController;
  AnimationController get animationController => _animationController;
  set animationController(AnimationController v) {
    _animationController = v;
    _notify();
  }

  late Animation<double> _widthAnimation;
  Animation<double> get widthAnimation => _widthAnimation;
  set widthAnimation(Animation<double> v) {
    _widthAnimation = v;
    _notify();
  }

  void _createWidthAnimation() {
    _widthAnimation = Tween<double>(begin: minWidth, end: maxWidth)
        .chain(CurveTween(curve: Curves.ease))
        .animate(animationController);
  }
}

class _CollapsibleSideNavigationController
    extends State<CollapsibleSideNavigation> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late CollapsibleSideNavigationContext _navProvider;

  late bool _contextProvided;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
      value: widget.collapseMode == CollapseSideNavigationMode.NONE ||
              !widget.startCollapsed
          ? 1
          : 0,
    );
    try {
      _navProvider = Provider.of<CollapsibleSideNavigationContext>(
        context,
        listen: false,
      );
      _contextProvided = true;
    } catch (e) {
      _navProvider = CollapsibleSideNavigationContext();
      _contextProvided = false;
    }
    _navProvider.init(
      animationController: _animationController,
      maxWidth: widget.maxWidth,
      minWidth: widget.minWidth,
      collapseMode: widget.collapseMode,
      isCollapsed: widget.startCollapsed,
    );
    _navProvider.onTapMenuItem = widget.onTapMenuItem;
  }

  @override
  void didUpdateWidget(covariant CollapsibleSideNavigation oldWidget) {
    if (widget.maxWidth != oldWidget.maxWidth ||
        widget.minWidth != oldWidget.minWidth ||
        widget.collapseMode != oldWidget.collapseMode) {
      final expanded = widget.collapseMode == CollapseSideNavigationMode.NONE ||
          !widget.startCollapsed;
      _navProvider._animationController = _animationController;
      _navProvider._maxWidth = widget.maxWidth;
      _navProvider._minWidth = widget.minWidth;
      _navProvider._collapseMode = widget.collapseMode;
      _navProvider._isCollapsed = !expanded;
      _navProvider._createWidthAnimation();
      if (expanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
      _navProvider._notify();
    }
    if (widget.onTapMenuItem != oldWidget.onTapMenuItem) {
      _navProvider.onTapMenuItem = widget.onTapMenuItem;
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_contextProvided) return render();

    return ChangeNotifierProvider(
      create: (_) => _navProvider,
      child: render(),
    );
  }

  Widget render() {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final navState = Provider.of<CollapsibleSideNavigationContext>(context);

        return Material(
          elevation: widget.elevation,
          child: Container(
            width: navState.widthAnimation.value,
            // `background` and not `surface`, so that themes that still set
            // `background` keep the color of the menu
            // ignore: deprecated_member_use
            color: Theme.of(context).colorScheme.background,
            child: Builder(
              builder: (context) {
                final content = withHeader(context, navState);

                if (navState.collapseMode == CollapseSideNavigationMode.AUTO) {
                  return MouseRegion(
                    onEnter: (PointerEvent details) {
                      navState.expand();
                    },
                    onExit: (PointerEvent details) {
                      navState.collapse();
                    },
                    child: content,
                  );
                }

                return content!;
              },
            ),
          ),
        );
      },
    );
  }

  /// The child below the header, or only the child when there is no header.
  Widget? withHeader(
    BuildContext context,
    CollapsibleSideNavigationContext navState,
  ) {
    final headerBuilder = widget.headerBuilder;
    if (headerBuilder == null && widget.header == null) return widget.child;

    final isCollapsed = navState.isCollapsed;
    final header = headerBuilder == null
        ? widget.header!
        : AnimatedSwitcher(
            duration: kThemeAnimationDuration,
            layoutBuilder: (currentChild, previousChildren) => Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            ),
            child: UnconstrainedBox(
              key: ValueKey(isCollapsed),
              alignment: AlignmentDirectional.centerStart,
              constrainedAxis: Axis.vertical,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: isCollapsed ? navState.minWidth : navState.maxWidth,
                child: headerBuilder(context, isCollapsed),
              ),
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(child: widget.child ?? const SizedBox.shrink()),
      ],
    );
  }
}
