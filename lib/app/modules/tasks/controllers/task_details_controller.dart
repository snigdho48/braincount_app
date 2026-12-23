import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../../data/models/task_model.dart';
import '../../../data/services/api_service.dart';
import '../../../data/services/location_service.dart';
import '../../../routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/config/app_config.dart';
import 'task_list_controller.dart';
import '../../dashboard/controllers/dashboard_controller.dart';

class TaskDetailsController extends GetxController {
  final task = Rxn<TaskModel>();
  final isLoading = false.obs;
  final isTaskAccepted = false.obs; // Track if pending task is accepted
  final submission = Rxn<Map<String, dynamic>>(); // Store submission data if available
  final isCheckingLocation = false.obs; // Track location check state

  @override
  void onInit() {
    super.onInit();
    final taskData = Get.arguments?['task'];
    if (taskData != null) {
      task.value = taskData as TaskModel;
      // Load full task details from API
      loadTaskDetails();
    }
  }

  Future<void> loadTaskDetails() async {
    if (task.value == null) return;
    
    try {
      isLoading.value = true;
      final taskDetails = await ApiService.getTaskDetails(task.value!.id);
      task.value = taskDetails;
      
      // Check if task has submission data (from backend response)
      // The backend returns submission data in the task details response
    } catch (e) {
      // If API fails, keep the task data from arguments
      // Show error but don't block the UI
      String errorMsg = 'Failed to load task details';
      if (e.toString().isNotEmpty && !e.toString().contains('Exception: ')) {
        errorMsg = e.toString().replaceFirst('Exception: ', '');
      }
      Get.snackbar(
        'Error',
        errorMsg,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> acceptTask() async {
    if (task.value == null) return;
    
    try {
      final response = await ApiService.acceptTask(task.value!.id);
      
      if (response['success'] == true) {
        // Small delay to allow backend to process the change
        await Future.delayed(const Duration(milliseconds: 300));
        
        // Reload task details to get updated status
        await loadTaskDetails();
        
        // Mark as accepted locally
        isTaskAccepted.value = true;
        
        // Update task list controller if it exists
        if (Get.isRegistered<TaskListController>()) {
          try {
            final taskListController = Get.find<TaskListController>();
            taskListController.selectedFilter.value = 'accepted';
            await taskListController.loadTasks(reset: true);
          } catch (e) {
            // Error updating task list, continue anyway
          }
        }
        
        // Update dashboard controller if it exists
        if (Get.isRegistered<DashboardController>()) {
          try {
            final dashboardController = Get.find<DashboardController>();
            // Refresh dashboard data - keep current filter or switch to 'all' to show all tasks
            if (dashboardController.selectedFilter.value == 'pending') {
              // If viewing pending, switch to 'all' to show the newly accepted task
              dashboardController.selectedFilter.value = 'all';
            }
            await dashboardController.refreshDashboardSilently();
          } catch (e) {
            // Error updating dashboard, continue anyway
          }
        }
        
        Get.snackbar(
          'Task Accepted',
          response['message'] ?? 'You can now submit this task',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.primary,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
        
        // Go back after a short delay to show the updated task in the list
        Future.delayed(const Duration(milliseconds: 500), () {
          Get.back();
        });
      } else {
        Get.snackbar(
          'Error',
          response['error'] ?? 'Failed to accept task',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      String errorMsg = 'Failed to accept task';
      if (e.toString().isNotEmpty && !e.toString().contains('Exception: ')) {
        errorMsg = e.toString().replaceFirst('Exception: ', '');
      }
      Get.snackbar(
        'Error',
        errorMsg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Colors.white,
      );
    }
  }

  Future<void> rejectTask() async {
    if (task.value == null) return;
    
    try {
      final response = await ApiService.rejectTask(task.value!.id);
      
      if (response['success'] == true) {
        // Small delay to allow backend to process the change
        await Future.delayed(const Duration(milliseconds: 300));
        
        // Update task list controller if it exists
        if (Get.isRegistered<TaskListController>()) {
          try {
            final taskListController = Get.find<TaskListController>();
            // If currently viewing pending tasks, switch to 'all' to show remaining tasks
            if (taskListController.selectedFilter.value == 'pending') {
              taskListController.selectedFilter.value = 'all';
            }
            await taskListController.loadTasks(reset: true);
          } catch (e) {
            // Error updating task list, continue anyway
          }
        }
        
        // Update dashboard controller if it exists
        if (Get.isRegistered<DashboardController>()) {
          try {
            final dashboardController = Get.find<DashboardController>();
            // Refresh dashboard data to remove rejected task from view
            // Keep current filter, but if it was 'pending', the task will be filtered out automatically
            await dashboardController.refreshDashboardSilently();
          } catch (e) {
            // Error updating dashboard, continue anyway
          }
        }
        
        Get.back(); // Go back to previous screen immediately
        
        Get.snackbar(
          'Task Rejected',
          response['message'] ?? 'You have rejected "${task.value?.title}"',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.secondary,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          'Error',
          response['error'] ?? 'Failed to reject task',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      String errorMsg = 'Failed to reject task';
      if (e.toString().isNotEmpty && !e.toString().contains('Exception: ')) {
        errorMsg = e.toString().replaceFirst('Exception: ', '');
      }
      Get.snackbar(
        'Error',
        errorMsg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Colors.white,
      );
    }
  }

  void goToSubmission() {
    if (task.value == null) return;
    
    // Prevent multiple simultaneous calls
    if (isCheckingLocation.value) return;
    
    // Defer everything to avoid "Build scheduled during frame" error
    // First, wait for the current frame to complete
    SchedulerBinding.instance.addPostFrameCallback((_) {
      // Then set loading state after frame completes
      isCheckingLocation.value = true;
      
      // Wait for another frame to ensure loading state rebuild completes
      SchedulerBinding.instance.addPostFrameCallback((_) {
        // Now perform location check after all builds are complete
        Future.microtask(() async {
          await Future.delayed(const Duration(milliseconds: 100));
          await _performLocationCheckAndNavigate();
        });
      });
    });
  }

  Future<void> _performLocationCheckAndNavigate() async {
    if (task.value == null) return;
    
    // Loading state is already set in goToSubmission()
    try {

      // Check if billboard has location coordinates
      final latitude = task.value!.latitude;
      final longitude = task.value!.longitude;

      if (latitude == null || longitude == null) {
        // If no coordinates available, allow submission without location check
        await Future.delayed(const Duration(milliseconds: 100));
        isCheckingLocation.value = false;
        await Future.delayed(const Duration(milliseconds: 100));
        Get.toNamed(
          AppRoutes.taskSubmission,
          arguments: {'task': task.value},
        );
        return;
      }

      // Parse coordinates
      final billboardLat = double.tryParse(latitude);
      final billboardLng = double.tryParse(longitude);

      if (billboardLat == null || billboardLng == null) {
        isCheckingLocation.value = false; // don't leave the spinner running
        Get.snackbar(
          'Error',
          'Invalid location coordinates',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          icon: const Icon(Icons.location_off, color: Colors.white),
        );
        return;
      }

      // Longer delay to ensure UI is completely stable and out of build phase
      // before showing permission dialog (which can trigger state changes)
      await Future.delayed(const Duration(milliseconds: 300));

      // Check the worker is near the billboard, using GPS only (IP location is too coarse).
      // This will request location permission if not already granted.
      // The server repeats this check on submit; this one just gives early feedback.
      const radius = AppConfig.taskSubmissionRadiusMeters;
      final gps = await LocationService.getGpsLocation();
      final distance = gps == null
          ? null
          : LocationService.calculateDistance(
              gps.latitude, gps.longitude, billboardLat, billboardLng);

      // Clear loading state after a small delay to allow current operations to complete
      await Future.delayed(const Duration(milliseconds: 50));
      isCheckingLocation.value = false;

      // Wait a bit more before showing UI updates to avoid build conflicts
      await Future.delayed(const Duration(milliseconds: 100));

      if (distance == null) {
        Get.snackbar(
          'Location Required',
          'Turn on location (GPS) and allow BrainCount to use it to submit this task',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
          icon: const Icon(Icons.location_off, color: Colors.white),
        );
        return;
      }

      if (distance > radius) {
        Get.snackbar(
          'Too Far From Billboard',
          'You are about ${distance.round()} m away. Go within ${radius.round()} m of the billboard to submit this task',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
          icon: const Icon(Icons.location_off, color: Colors.white),
        );
        return;
      }

      // User is within radius, navigate to submission page
      Get.toNamed(
        AppRoutes.taskSubmission,
        arguments: {'task': task.value},
      );
    } catch (e) {
      // Error occurred, allow submission anyway
      await Future.delayed(const Duration(milliseconds: 100));
      isCheckingLocation.value = false;
      await Future.delayed(const Duration(milliseconds: 100));
      Get.toNamed(
        AppRoutes.taskSubmission,
        arguments: {'task': task.value},
      );
    }
  }
}


