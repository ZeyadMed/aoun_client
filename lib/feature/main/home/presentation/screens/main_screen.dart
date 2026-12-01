import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aoun_client/core/service_locator/service_locator.dart';
import 'package:aoun_client/feature/main/catalog/presentation/bloc/get_cart_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/common_widget/exit_confirm_toast.dart';

class MainScreen extends StatefulWidget {
  final StatefulNavigationShell shell;

  const MainScreen({super.key, required this.shell});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  DateTime? _lastBackPress;
  OverlayEntry? _exitToast;

  Future<void> _handleBack(int idx) async {
    if (idx != 0) {
      widget.shell.goBranch(0);
      return;
    }

    final now = DateTime.now();
    if (_lastBackPress != null &&
        now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
      _removeExitToast();
      await SystemNavigator.pop();
      return;
    }

    _lastBackPress = now;
    _removeExitToast();
    _exitToast = ExitConfirmToast.show(context);
  }

  void _removeExitToast() {
    if (_exitToast?.mounted == true) _exitToast!.remove();
    _exitToast = null;
  }

  @override
  void dispose() {
    _removeExitToast();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final idx = widget.shell.currentIndex;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack(idx);
      },
      // One cart for the whole shell: the catalog, the cart screen and the
      // shop-tab badge all read the same cubit.
      child: BlocProvider<GetCartCubit>(
        create: (_) => getIt<GetCartCubit>()..getCart(),
        child: Scaffold(
          backgroundColor: AppColors.bgPrimary,
          // The dock floats over the tab content, which scrolls beneath it.
          extendBody: true,
          body: widget.shell,
          bottomNavigationBar: _FloatingNavBar(
            index: idx,
            // Re-tapping the current tab returns it to its first page.
            onTap: (i) => widget.shell.goBranch(
              i,
              initialLocation: i == widget.shell.currentIndex,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.activeIcon, this.label);
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// Floating ink dock. The active tab expands into a saffron pill with its
/// label.
class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    _NavItem(Icons.home_outlined, Icons.home_rounded, 'nav.home'),
    _NavItem(
      Icons.description_outlined,
      Icons.description_rounded,
      'nav.contracts',
    ),
    _NavItem(
      Icons.shopping_bag_outlined,
      Icons.shopping_bag_rounded,
      'nav.shop',
    ),
    _NavItem(
      Icons.receipt_long_outlined,
      Icons.receipt_long_rounded,
      'nav.statement',
    ),
    _NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'nav.profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, bottom > 0 ? bottom : 14.h),
      child: Container(
        height: 66.h,
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(33.r),
          border: AppColors.isDark
              ? Border.all(color: Colors.white.withValues(alpha: 0.06))
              : null,
          boxShadow: [
            BoxShadow(
              color: const Color(0xff17152B)
                  .withValues(alpha: AppColors.isDark ? 0.5 : 0.28),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            // All tabs share one style (no raised center button).
            for (var i = 0; i < _items.length; i++)
              _NavButton(
                item: _items[i],
                badge: i == 2 ? const _CartBadge() : null,
                selected: index == i,
                onTap: () {
                  if (index != i) HapticFeedback.selectionClick();
                  onTap(i);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final _NavItem item;
  final Widget? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: selected ? 7 : 3,
      child: Semantics(
        button: true,
        selected: selected,
        label: item.label.tr(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: selected ? 12.w : 0,
                vertical: 11.h,
              ),
              decoration: BoxDecoration(
                color: selected ? AppColors.highlight : Colors.transparent,
                borderRadius: BorderRadius.circular(26.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        selected ? item.activeIcon : item.icon,
                        size: 22.sp,
                        color: selected
                            ? const Color(0xff17152B)
                            : AppColors.onInkMuted,
                      ),
                      if (badge != null)
                        // Start side, so it never covers the label that
                        // opens on the end side of the active tab.
                        PositionedDirectional(
                          top: -6.h,
                          start: -8.w,
                          child: badge!,
                        ),
                    ],
                  ),
                  if (selected) ...[
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        item.label.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: AppTextTheme.captionBold.copyWith(
                          color: const Color(0xff17152B),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Number of items in the cart, shown on the shop tab.
class _CartBadge extends StatelessWidget {
  const _CartBadge();

  @override
  Widget build(BuildContext context) {
    final count = context.select<GetCartCubit, int>(
      (c) => c.state.data?.totalItems ?? 0,
    );
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, anim) =>
          ScaleTransition(scale: anim, child: child),
      child: count == 0
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey(count),
              constraints: BoxConstraints(minWidth: 17.w),
              height: 17.w,
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppColors.ink, width: 1.5),
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: AppTextTheme.captionBold.copyWith(
                  color: Colors.white,
                  fontSize: 9.sp,
                  height: 1.1,
                ),
              ),
            ),
    );
  }
}
