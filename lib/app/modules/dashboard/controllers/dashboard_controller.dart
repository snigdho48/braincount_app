import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/dashboard_stats_model.dart';
import '../../../data/services/storage_service.dart';
import '../../../data/services/api_service.dart';
import '../../../data/services/location_service.dart';
import '../../../routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../tasks/controllers/task_list_controller.dart';

class DashboardController extends GetxController {
  final currentUser = Rxn<UserModel>();
  final stats = Rxn<DashboardStatsModel>();
  final recentTasks = <TaskModel>[].obs;
  final latest3DTasks = <TaskModel>[].obs; // Latest 2 tasks for 3D view
  final isLoading = false.obs;
  final selectedTab = 0.obs;
  final selectedFilter = 'all'.obs; // For task filtering - default to 'all' to show all tasks
  
  // 3D card zoom state
  final isTaskZoomed = false.obs;
  final zoomedTask = Rxn<TaskModel>();
  
  // Location checking state for task submission
  final checkingLocationForTaskId = Rxn<String>();

  @override
  void onInit() {
    super.onInit();
    loadUserData();
    loadDashboardData();
  }

  @override
  void onReady() {
    super.onReady();
    // Refresh dashboard data when view becomes ready
    // This ensures data is always fresh when user navigates to dashboard
    refreshDashboardSilently();
  }
  
  @override
  void onClose() {
    super.onClose();
    // Cleanup if needed
  }
  
  /// Silently refresh dashboard data without showing loading indicator
  Future<void> refreshDashboardSilently() async {
    try {
      // Only load dashboard stats silently (no tasks, no loading indicator)
      final statsData = await ApiService.getDashboardStats();

      // Update stats silently
      stats.value = statsData;
      
      // Update user balance from stats (always update to ensure it's fresh)
      final user = await StorageService.getUser();
      if (user != null) {
        // Always update currentUser to ensure balance is fresh
        if (statsData.balance != user.balance) {
          final updatedUser = user.copyWith(balance: statsData.balance);
          await StorageService.saveUser(updatedUser);
          currentUser.value = updatedUser;
        } else {
          // Even if balance is same, ensure currentUser is set for reactive updates
          currentUser.value = user;
        }
      }
      
      // Load recent tasks separately (silently, in background)
      _loadRecentTasksSilently();
    } catch (e) {
      // Silently fail - don't show error to user
      // Data will remain as is
    }
  }
  
  /// Load recent tasks silently in the background
  Future<void> _loadRecentTasksSilently() async {
    try {
      final recentTasksData = await ApiService.getDashboardRecentTasks();
      if (recentTasksData.isNotEmpty) {
        recentTasks.value = List.from(recentTasksData);
        
        // Get latest 2 pending tasks for 3D view
        final pendingTasks = recentTasksData
            .where((task) => task.isPending)
            .toList();
        latest3DTasks.value = pendingTasks.take(2).toList();
      }
    } catch (e) {
      // Silently fail - keep existing tasks
    }
  }

  Future<void> loadUserData() async {
    final user = await StorageService.getUser();
    if (user != null) {
      currentUser.value = user;
      
      // Update balance from dashboard stats
      try {
        final stats = await ApiService.getDashboardStats();
        if (stats.balance != user.balance) {
          final updatedUser = user.copyWith(balance: stats.balance);
          await StorageService.saveUser(updatedUser);
          currentUser.value = updatedUser;
        }
      } catch (e) {
        // If API fails, keep existing user data
      }
    }
  }

  Future<void> loadDashboardData() async {
    try {
      isLoading.value = true;
      
      // Load dashboard stats and tasks separately for better performance
      final results = await Future.wait([
        ApiService.getDashboardStats(),
        ApiService.getTasks(status: 'all', page: 1, pageSize: 100, showLoader: false),  // Get first 100 tasks for filtering
        ApiService.getDashboardRecentTasks(),  // Get recent tasks from dedicated endpoint
      ]);

      final statsData = results[0] as DashboardStatsModel;
      final allTasksResponse = results[1] as Map<String, dynamic>;
      final recentTasksData = results[2] as List<TaskModel>;

      stats.value = statsData;
      
      // Extract tasks from paginated response
      final tasksList = ((allTasksResponse['results'] ?? allTasksResponse['tasks'] ?? []) as List)
          .map((task) => TaskModel.fromJson(task as Map<String, dynamic>))
          .toList();
      
      // Use recent tasks from dedicated endpoint if available
      if (recentTasksData.isNotEmpty) {
        recentTasks.value = List.from(recentTasksData);
      } else {
        // Fallback to all tasks if recent tasks not available
        recentTasks.value = List.from(tasksList);
      }
      
      // Also get all tasks for filtering - use all tasks from tasks endpoint
      // Keep all tasks available for filtering
      
      // Get latest 2 pending tasks for 3D view
      final pendingTasks = tasksList
          .where((task) => task.isPending)
          .toList();
      latest3DTasks.value = pendingTasks.take(2).toList();
    } catch (e) {
      // Show error to user
      Get.snackbar(
        'Error',
        'Failed to load dashboard data: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void changeTab(int index) {
    selectedTab.value = index;
  }

  void changeFilter(String filter) {
    selectedFilter.value = filter;
    // No need to reload - filtering is done by the getter
    // The filteredRecentTasks getter will automatically update when selectedFilter changes
  }
  
  List<TaskModel> get filteredRecentTasks {
    List<TaskModel> filtered;
    
    if (selectedFilter.value == 'all') {
      // Show all tasks except rejected ones
      filtered = recentTasks.where((task) => !task.isRejected).toList();
    } else if (selectedFilter.value == 'pending') {
      filtered = recentTasks.where((task) => task.isPending).toList();
    } else if (selectedFilter.value == 'accepted') {
      // Accepted but not yet submitted
      filtered = recentTasks.where((task) => task.status == 'accepted' && !task.isSubmitted).toList();
    } else if (selectedFilter.value == 'submitted') {
      // Submitted tasks (status='submitted' or isSubmitted flag is true)
      filtered = recentTasks.where((task) => task.isSubmittedTask).toList();
    } else {
      // Default: show all except rejected
      filtered = recentTasks.where((task) => !task.isRejected).toList();
    }
    
    // Sort by creation date (most recent first) and return
    filtered.sort((a, b) {
      // Sort pending tasks first, then by date
      if (a.isPending && !b.isPending) return -1;
      if (!a.isPending && b.isPending) return 1;
      if (a.deadline != null && b.deadline != null) {
        return b.deadline!.compareTo(a.deadline!);
      }
      return 0;
    });
    
    return filtered;
  }

  void goToTaskDetails(TaskModel task) {
    Get.toNamed(
      AppRoutes.taskDetails,
      arguments: {'task': task},
    );
  }

  /// Check location and navigate to submission for a task
  /// Used by AcceptedTaskCard to check location before submission
  void goToSubmission(TaskModel task) {
    // Prevent multiple simultaneous calls for the same task
    if (checkingLocationForTaskId.value == task.id) return;
    
    // Defer everything to avoid "Build scheduled during frame" error
    // First, wait for the current frame to complete
    SchedulerBinding.instance.addPostFrameCallback((_) {
      // Then set loading state after frame completes
      checkingLocationForTaskId.value = task.id;
      
      // Wait for another frame to ensure loading state rebuild completes
      SchedulerBinding.instance.addPostFrameCallback((_) {
        // Now perform location check after all builds are complete
        Future.microtask(() async {
          await Future.delayed(const Duration(milliseconds: 100));
          await _performLocationCheckAndNavigate(task);
        });
      });
    });
  }

  Future<void> _performLocationCheckAndNavigate(TaskModel task) async {
    try {
      // Loading state is already set in goToSubmission()

      // Check if billboard has location coordinates
      final latitude = task.latitude;
      final longitude = task.longitude;


      // Always perform location check if coordinates exist
      if (latitude != null && longitude != null) {
        // Parse coordinates
        final billboardLat = double.tryParse(latitude);
        final billboardLng = double.tryParse(longitude);

        if (billboardLat != null && billboardLng != null) {
          // Longer delay to ensure UI is completely stable and out of build phase
          // before showing permission dialog (which can trigger state changes)
          await Future.delayed(const Duration(milliseconds: 300));

          // First, try to get user's current location (GPS or IP fallback)
          // This will request location permission if not already granted
          LocationResult? currentLocation;
          try {
            currentLocation = await LocationService.getCurrentLocation();
          } catch (locationError) {
            // Location service failed completely, show error and don't navigate
            checkingLocationForTaskId.value = null;
            await Future.delayed(const Duration(milliseconds: 100));
            Get.snackbar(
              'Location Error',
              'Unable to get your location. Please enable location services and try again.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: AppColors.error,
              colorText: Colors.white,
              duration: const Duration(seconds: 3),
              icon: const Icon(Icons.location_off, color: Colors.white),
            );
            return;
          }

          // If we couldn't get location even with IP fallback, don't navigate
          if (currentLocation == null) {
            checkingLocationForTaskId.value = null;
            await Future.delayed(const Duration(milliseconds: 100));
            Get.snackbar(
              'Location Error',
              'Unable to determine your location. Please check your internet connection and try again.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: AppColors.error,
              colorText: Colors.white,
              duration: const Duration(seconds: 3),
              icon: const Icon(Icons.location_off, color: Colors.white),
            );
            return;
          }

          // Calculate distance to billboard
          double distance;
          try {
            distance = LocationService.calculateDistance(
              currentLocation.latitude,
              currentLocation.longitude,
              billboardLat,
              billboardLng,
            );
          } catch (e) {
            // Distance calculation failed, show error and don't navigate
            checkingLocationForTaskId.value = null;
            await Future.delayed(const Duration(milliseconds: 100));
            Get.snackbar(
              'Location Error',
              'Unable to calculate distance. Please try again.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: AppColors.error,
              colorText: Colors.white,
              duration: const Duration(seconds: 3),
              icon: const Icon(Icons.location_off, color: Colors.white),
            );
            return;
          }

          // Check if within 100 meters radius
          bool isWithinRadius = distance <= 100.0;

          // Clear loading state after a small delay to allow current operations to complete
          await Future.delayed(const Duration(milliseconds: 50));
          checkingLocationForTaskId.value = null;

          // Wait a bit more before showing UI updates to avoid build conflicts
          await Future.delayed(const Duration(milliseconds: 100));

          if (!isWithinRadius) {
            // Show toast message to go near the billboard
            Get.snackbar(
              'Location Required',
              'Please go within 100 meters of the billboard to submit this task',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: AppColors.error,
              colorText: Colors.white,
              duration: const Duration(seconds: 3),
              icon: const Icon(Icons.location_off, color: Colors.white),
            );
            return;
          }

          // Small delay before navigation
          await Future.delayed(const Duration(milliseconds: 100));
          
          // User is within radius, navigate to submission page
          Get.toNamed(
            AppRoutes.taskSubmission,
            arguments: {'task': task},
          );
          return;
        }
      }

      // If no coordinates available, allow submission without location check
      await Future.delayed(const Duration(milliseconds: 100));
      checkingLocationForTaskId.value = null;
      await Future.delayed(const Duration(milliseconds: 100));
      Get.toNamed(
        AppRoutes.taskSubmission,
        arguments: {'task': task},
      );
    } catch (e) {
      // Error occurred, show error and don't navigate
      checkingLocationForTaskId.value = null;
      await Future.delayed(const Duration(milliseconds: 100));
      Get.snackbar(
        'Location Error',
        'Unable to verify your location. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.location_off, color: Colors.white),
      );
    }
  }

  /// Check if location is being checked for a specific task
  bool isCheckingLocation(String taskId) {
    return checkingLocationForTaskId.value == taskId;
  }

  void goToWithdraw() {
    Get.toNamed(AppRoutes.balanceHistory);
  }

  void goToSettings() {
    // Navigate to settings
  }

  Future<void> logout() async {
    await ApiService.logout(); // blacklist the refresh token on the server first
    await StorageService.clearAll();
    Get.offAllNamed(AppRoutes.login);
  }

  // 3D Card zoom methods
  void zoomToTask(TaskModel task) {
    zoomedTask.value = task;
    isTaskZoomed.value = true;
  }

  void closeZoomedTask() {
    isTaskZoomed.value = false;
    Future.delayed(const Duration(milliseconds: 300), () {
      zoomedTask.value = null;
    });
  }

  // Accept/Reject task methods
  Future<void> acceptTask(TaskModel task) async {
    try {
      final response = await ApiService.acceptTask(task.id);
      
      if (response['success'] == true) {
        closeZoomedTask();
        
        // Change filter to 'all' to show all tasks including the newly accepted one
        // Or keep current filter if it's 'all' or 'accepted'
        if (selectedFilter.value == 'pending') {
          selectedFilter.value = 'all';
        }
        
        // Small delay to allow backend to process the change
        await Future.delayed(const Duration(milliseconds: 300));
        
        // Refresh dashboard stats silently (updates pending, rejected, completed counts automatically)
        await refreshDashboardSilently();
        
        // Also refresh task list controller if it exists
        if (Get.isRegistered<TaskListController>()) {
          try {
            final taskListController = Get.find<TaskListController>();
            await taskListController.loadTasks(reset: true);
          } catch (e) {
            // Error updating task list, continue anyway
          }
        }
        
        // Also reload all tasks for dashboard view (silently)
        try {
          final allTasksResponse = await ApiService.getTasks(status: 'all', page: 1, pageSize: 100, showLoader: false);
          final responseMap = allTasksResponse;
          final tasksList = ((responseMap['results'] ?? responseMap['tasks'] ?? []) as List)
              .map((task) => TaskModel.fromJson(task as Map<String, dynamic>))
              .toList();
          recentTasks.value = List.from(tasksList);
          
          // Get latest 2 pending tasks for 3D view
          final pendingTasks = tasksList
              .where((task) => task.isPending)
              .toList();
          latest3DTasks.value = pendingTasks.take(2).toList();
        } catch (e) {
          // Silently fail - tasks will be updated on next full load
        }
        
        Get.snackbar(
          'Task Accepted',
          response['message'] ?? 'You can now submit "${task.title}"',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.success,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          'Error',
          response['error'] ?? 'Failed to accept task',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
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
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    }
  }

  Future<void> rejectTask(TaskModel task) async {
    try {
      final response = await ApiService.rejectTask(task.id);
      
      if (response['success'] == true) {
        closeZoomedTask();
        
        // Change filter to 'all' to show remaining tasks (rejected tasks are filtered out)
        selectedFilter.value = 'all';
        
        // Small delay to allow backend to process the change
        await Future.delayed(const Duration(milliseconds: 300));
        
        // Refresh dashboard stats silently (updates pending, rejected, completed counts automatically)
        await refreshDashboardSilently();
        
        // Also refresh task list controller if it exists
        if (Get.isRegistered<TaskListController>()) {
          try {
            final taskListController = Get.find<TaskListController>();
            await taskListController.loadTasks(reset: true);
          } catch (e) {
            // Error updating task list, continue anyway
          }
        }
        
        // Also reload all tasks for dashboard view (silently)
        try {
          final allTasksResponse = await ApiService.getTasks(status: 'all', page: 1, pageSize: 100, showLoader: false);
          final responseMap = allTasksResponse;
          final tasksList = ((responseMap['results'] ?? responseMap['tasks'] ?? []) as List)
              .map((task) => TaskModel.fromJson(task as Map<String, dynamic>))
              .toList();
          recentTasks.value = List.from(tasksList);
          
          // Get latest 2 pending tasks for 3D view
          final pendingTasks = tasksList
              .where((task) => task.isPending)
              .toList();
          latest3DTasks.value = pendingTasks.take(2).toList();
        } catch (e) {
          // Silently fail - tasks will be updated on next full load
        }
        
        Get.snackbar(
          'Task Rejected',
          response['message'] ?? 'You have rejected "${task.title}"',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.warning,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          'Error',
          response['error'] ?? 'Failed to reject task',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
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
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    }
  }
}


