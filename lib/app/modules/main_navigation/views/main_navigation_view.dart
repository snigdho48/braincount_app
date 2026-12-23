import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import '../controllers/main_navigation_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../dashboard/views/dashboard_view.dart';
import '../../tasks/views/task_list_view.dart';
import '../../profile/views/profile_view.dart';

class MainNavigationView extends GetView<MainNavigationController> {
  const MainNavigationView({super.key});

  // Each tab is cached as its own layer so switching tabs doesn't repaint the others.
  static const List<Widget> _pages = [
    RepaintBoundary(child: DashboardView()),
    RepaintBoundary(child: TaskListView()),
    RepaintBoundary(child: ProfileView()),
  ];

  @override
  Widget build(BuildContext context) {

    final iconList = <IconData>[
      Icons.home,
      Icons.person,
    ];

    return Scaffold(
      extendBody: true,  // Allows content to extend behind the nav bar
      resizeToAvoidBottomInset: false,  // Prevent resizing when keyboard appears
      body: Obx(() => _FadingIndexedStack(
            index: controller.currentIndex.value,
            children: _pages,
          )),
      floatingActionButton: Container(
        width: 75 * Responsive.scale,
        height: 75 * Responsive.scale,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE786C2), // Pink
              Color(0xFF85428C), // Purple
            ],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF85428C).withOpacity(0.4),
              blurRadius: 15 * Responsive.scale,
              spreadRadius: 3 * Responsive.scale,
              offset: Offset(0, -1 * Responsive.scale),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => controller.changePage(1),
            customBorder: const CircleBorder(),
            child: Center(
              child: FaIcon(
                FontAwesomeIcons.clipboardCheck,
                color: Colors.white,
                size: 28 * Responsive.scale,
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      // The bar package paints its background into the bottom system inset; lift it above
      // the gesture pill with transparent padding so the content behind shows through.
      bottomNavigationBar: Builder(builder: (context) {
        // Gesture navigation reports only a ~1px nav inset while its bottom gesture
        // strip (where the pill sits) is the mandatory system gesture inset.
        final mq = MediaQuery.of(context);
        final bottomInset = mq.padding.bottom > mq.systemGestureInsets.bottom
            ? mq.padding.bottom
            : mq.systemGestureInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: Obx(() => AnimatedBottomNavigationBar(
            icons: iconList,
            activeIndex: controller.currentIndex.value == 1 ? 0 : controller.currentIndex.value,
            gapLocation: GapLocation.center,
            notchSmoothness: NotchSmoothness.softEdge,
            leftCornerRadius: Responsive.radiusLg,
            rightCornerRadius: Responsive.radiusLg,
            onTap: (index) {
              // Map indices: 0 = Home, 1 = Profile (Tasks is FAB)
              if (index == 0) {
                controller.changePage(0); // Home
              } else if (index == 1) {
                controller.changePage(2); // Profile
              }
            },
            backgroundColor: AppColors.cardBackground,
            activeColor: AppColors.primary,
            inactiveColor: AppColors.secondaryText,
            iconSize: 26 * Responsive.scale,
            height: 60 * Responsive.scale,
            splashColor: AppColors.primary.withOpacity(0.2),
            splashSpeedInMilliseconds: 300,
            notchMargin: 6 * Responsive.scale,
            gapWidth: 100 * Responsive.scale,
            shadow: BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10 * Responsive.scale,
              offset: Offset(0, -2 * Responsive.scale),
            ),
          )),
          ),
        );
      }),
    );
  }
}

/// IndexedStack (keeps every tab alive) with a short directional slide + fade
/// whenever the tab changes: moving to a higher index slides in from the right,
/// moving to a lower index slides in from the left.
class _FadingIndexedStack extends StatefulWidget {
  const _FadingIndexedStack({required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<_FadingIndexedStack> createState() => _FadingIndexedStackState();
}

class _FadingIndexedStackState extends State<_FadingIndexedStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1,
  );
  late final Animation<double> _curve =
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  late final Animation<double> _opacity =
      Tween<double>(begin: 0.4, end: 1.0).animate(_curve);

  int _prevIndex = 0;
  double _direction = 1; // 1: from right, -1: from left

  @override
  void didUpdateWidget(covariant _FadingIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _prevIndex = oldWidget.index;
      _direction = widget.index > _prevIndex ? 1 : -1;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Opacity(
        opacity: _opacity.value,
        child: FractionalTranslation(
          translation: Offset(_direction * 0.06 * (1 - _curve.value), 0),
          child: child,
        ),
      ),
      child: IndexedStack(
        index: widget.index,
        children: widget.children,
      ),
    );
  }
}
