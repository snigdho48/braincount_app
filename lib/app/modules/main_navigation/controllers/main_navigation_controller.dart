import 'package:get/get.dart';
import '../../dashboard/controllers/dashboard_controller.dart';

class MainNavigationController extends GetxController {
  final currentIndex = 0.obs;
  int _previousIndex = 0;

  @override
  void onInit() {
    super.onInit();
    _previousIndex = 0;
    // Listen to index changes to refresh dashboard when user navigates back
    ever(currentIndex, (int index) {
      // If user navigates to dashboard (index 0) and wasn't there before
      if (index == 0 && _previousIndex != 0) {
        // Wait until the tab fade has finished so the refresh rebuild doesn't stutter it.
        Future.delayed(const Duration(milliseconds: 220), () {
          if (currentIndex.value == 0) _refreshDashboardSilently();
        });
      }
      _previousIndex = index;
    });
  }

  void changePage(int index) {
    currentIndex.value = index;
  }

  void changeTab(int index) {
    currentIndex.value = index;
  }
  
  /// Silently refresh dashboard when user navigates back to it
  void _refreshDashboardSilently() {
    try {
      if (Get.isRegistered<DashboardController>()) {
        final dashboardController = Get.find<DashboardController>();
        dashboardController.refreshDashboardSilently();
      }
    } catch (e) {
      // Silently fail if dashboard controller not found
    }
  }
}





