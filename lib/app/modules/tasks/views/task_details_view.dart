import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/task_details_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/custom_button.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/models/task_model.dart';

class TaskDetailsView extends GetView<TaskDetailsController> {
  const TaskDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      body: Obx(() => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),
              // Content
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value && controller.task.value == null) {
                    return Container(); // Maintain layout structure while global loader shows
                  }
                  
                  final task = controller.task.value;
                  if (task == null) {
                    return  Center(
                      child: Text(
                        'Task not found',
                        style: TextStyle(color: AppColors.secondaryText),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding: EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 20,
                      bottom: 20 + MediaQuery.of(context).padding.bottom + 80,  // Bottom nav + device nav
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Task Image - Use a separate widget to avoid rebuild issues with base64 images
                        _buildTaskImage(task.imageUrl),
                        const SizedBox(height: 24),
                        // Task Title with Map Button
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                task.title,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryText,
                                ),
                              ),
                            ),
                            if (task.latitude != null && task.longitude != null) ...[
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () => _openMapLocation(task.latitude!, task.longitude!),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.primary.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.map,
                                        size: 18,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'See on Map',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Task Details
                        _buildDetailRow('Task ID:', task.id),
                        _buildDetailRow('Location:', task.location),
                        _buildDetailRow(
                          'Reward:',
                          '৳${task.reward.toStringAsFixed(2)}',
                        ),
                        _buildDetailRow(
                          'Status:',
                          task.isSubmittedTask 
                              ? 'SUBMITTED' 
                              : task.status.toUpperCase(),
                          statusColor: task.isSubmittedTask
                              ? AppColors.success
                              : task.isAccepted
                                  ? AppColors.success
                                  : task.isPending
                                      ? AppColors.warning
                                      : AppColors.error,
                        ),
                        if (task.submittedStatus != null)
                          _buildDetailRow(
                            'Payment Status:',
                            task.submittedStatus!.toUpperCase(),
                            statusColor: task.submittedStatus == 'approved'
                                ? AppColors.success
                                : task.submittedStatus == 'pending'
                                    ? AppColors.warning
                                    : AppColors.error,
                          ),
                        if (task.deadline != null)
                          _buildDetailRow(
                            'Deadline:',
                            DateFormat('dd MMM yyyy, HH:mm')
                                .format(task.deadline!),
                          ),
                        const SizedBox(height: 16),
                        // Description
                        Text(
                          'Description:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          task.description,
                          style:  TextStyle(
                            fontSize: 14,
                            color: AppColors.secondaryText,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Submission Info - Show if task has been submitted (has submission data)
                        // Check multiple conditions to ensure we show submission info when available
                        if (task.isSubmittedTask || 
                            task.submittedAt != null || 
                            task.submissionStatus != null ||
                            task.overallStatus != null) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.success.withOpacity(0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Submission Information',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                _buildDetailRow('Submitted Status:',
                                    task.submittedStatus ?? 'N/A'),
                                if (task.submittedAt != null)
                                  _buildDetailRow(
                                    'Submitted At:',
                                    DateFormat('dd MMM yyyy, HH:mm')
                                        .format(task.submittedAt!),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Submission Images
                          if (task.frontImageUrl != null || 
                              task.leftImageUrl != null || 
                              task.rightImageUrl != null || 
                              task.closeImageUrl != null) ...[
                            Text(
                              'Submission Images',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildSubmissionImages(task),
                            const SizedBox(height: 24),
                          ],
                        ],
                        // Buttons for pending tasks
                        if (task.isPending || task.isAccepted) ...[
                          // Use Obx only to watch isTaskAccepted - access task from controller to make it reactive
                          Obx(() {
                            final currentTask = controller.task.value;
                            if (currentTask == null) return const SizedBox.shrink();
                            
                            // Show Accept/Reject buttons if pending and not yet accepted
                            if (currentTask.isPending && !controller.isTaskAccepted.value) {
                              return Row(
                                children: [
                                  // Accept Button
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: controller.acceptTask,
                                      child: Container(
                                        height: Responsive.buttonHeight,
                                        decoration: BoxDecoration(
                                          color: AppColors.success,
                                          borderRadius: BorderRadius.circular(Responsive.radiusXl + Responsive.sp(6)),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.success.withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.check_circle,
                                              color: Colors.white,
                                              size: Responsive.iconSize,
                                            ),
                                            SizedBox(width: Responsive.sm),
                                            Text(
                                              'Accept',
                                              style: TextStyle(
                                                fontSize: Responsive.fontSize(16),
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Reject Button
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: controller.rejectTask,
                                      child: Container(
                                        height: Responsive.buttonHeight,
                                        decoration: BoxDecoration(
                                          color: AppColors.error,
                                          borderRadius: BorderRadius.circular(Responsive.radiusXl + Responsive.sp(6)),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.error.withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.cancel,
                                              color: Colors.white,
                                              size: Responsive.iconSize,
                                            ),
                                            SizedBox(width: Responsive.sm),
                                            Text(
                                              'Reject',
                                              style: TextStyle(
                                                fontSize: Responsive.fontSize(16),
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }
                            
                            // Show Submit Task button after accepting
                            return Obx(() => CustomButton(
                              text: 'Submit Task',
                              onPressed: controller.goToSubmission,
                              icon: Icons.camera_alt,
                              isLoading: controller.isCheckingLocation.value,
                            ));
                          }),
                        ],
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      )),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.only(bottom: Responsive.lg),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: Icon(
              Icons.arrow_back_ios,
              color: AppColors.primaryText,
            ),
          ),
          Expanded(
            child: Text(
              'Task Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryText,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? statusColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child:               Text(
              label,
              style:  TextStyle(
                fontSize: 14,
                color: AppColors.secondaryText,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: statusColor ?? AppColors.primaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to open location in map app or browser
  Future<void> _openMapLocation(String latitude, String longitude) async {
    try {
      // Try to parse coordinates
      final lat = double.tryParse(latitude);
      final lng = double.tryParse(longitude);
      
      if (lat == null || lng == null) {
        Get.snackbar(
          'Error',
          'Invalid location coordinates',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
        );
        return;
      }

      // Google Maps web URL - opens directly in browser
      final googleMapsWebUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
      
      // Open Google Maps directly in browser (skip map apps)
      bool webLaunched = false;
      
      // Try 1: External application (opens in browser) - preferred for web URLs
      try {
        webLaunched = await launchUrl(googleMapsWebUrl, mode: LaunchMode.externalApplication);
        if (webLaunched) {
          debugPrint('Successfully opened Google Maps in browser');
          return;
        }
      } catch (e) {
        debugPrint('External application mode failed: $e');
      }
      
      // Try 2: Platform default (usually browser)
      if (!webLaunched) {
        try {
          webLaunched = await launchUrl(googleMapsWebUrl, mode: LaunchMode.platformDefault);
          if (webLaunched) {
            debugPrint('Successfully opened Google Maps with platform default');
            return;
          }
        } catch (e) {
          debugPrint('Platform default mode failed: $e');
        }
      }
      
      // Try 3: In-app web view (last resort)
      if (!webLaunched) {
        try {
          webLaunched = await launchUrl(googleMapsWebUrl, mode: LaunchMode.inAppWebView);
          if (webLaunched) {
            debugPrint('Successfully opened Google Maps in web view');
            return;
          }
        } catch (e) {
          debugPrint('In-app web view mode failed: $e');
        }
      }
      
      // If all attempts failed, show the URL so user can copy it
      if (!webLaunched) {
        throw Exception('Could not open browser automatically. Please copy and open this URL:\n$googleMapsWebUrl');
      }
    } catch (e) {
      debugPrint('Map opening error: $e');
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'Error Opening Map',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
        maxWidth: 400,
      );
    }
  }

  // Helper method to build task image - prevents rebuild issues with base64 images
  // Helper function to decode base64 from data URL
  Uint8List? _decodeBase64Image(String dataUrl) {
    try {
      if (dataUrl.isEmpty || !dataUrl.startsWith('data:image')) {
        return null;
      }
      
      // Extract base64 part after comma (format: data:image/jpeg;base64,<base64_string>)
      String base64String;
      if (dataUrl.contains(',')) {
        // Split by comma and take everything after it
        base64String = dataUrl.substring(dataUrl.indexOf(',') + 1);
      } else {
        // Fallback: try to remove the data URL prefix using regex
        base64String = dataUrl.replaceFirst(RegExp(r'data:image/[^;]+;base64,'), '');
      }
      
      // Remove any whitespace that might interfere
      base64String = base64String.trim();
      
      // Decode the base64 string
      return base64Decode(base64String);
    } catch (e) {
      // Log error for debugging (only in debug mode)
      debugPrint('Error decoding base64 image: $e');
      return null;
    }
  }

  Widget _buildTaskImage(String imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: imageUrl.isNotEmpty && imageUrl.startsWith('data:image')
          ? Builder(
              builder: (context) {
                final imageBytes = _decodeBase64Image(imageUrl);
                if (imageBytes != null) {
                  return Image.memory(
                    imageBytes,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: 200,
                        color: AppColors.cardBackground,
                        child: Icon(
                          Icons.image,
                          color: AppColors.secondaryText,
                          size: 64,
                        ),
                      );
                    },
                  );
                } else {
                  return Container(
                    width: double.infinity,
                    height: 200,
                    color: AppColors.cardBackground,
                    child: Icon(
                      Icons.image,
                      color: AppColors.secondaryText,
                      size: 64,
                    ),
                  );
                }
              },
            )
          : Image.asset(
              'assets/designs/dashboard dafult.png',
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: double.infinity,
                  height: 200,
                  color: AppColors.cardBackground,
                  child: Icon(
                    Icons.image,
                    color: AppColors.secondaryText,
                    size: 64,
                  ),
                );
              },
            ),
    );
  }

  // Build submission images grid
  Widget _buildSubmissionImages(TaskModel task) {
    final images = <Map<String, String>>[];
    
    if (task.frontImageUrl != null) {
      images.add({'type': 'Front', 'url': task.frontImageUrl!});
    }
    if (task.leftImageUrl != null) {
      images.add({'type': 'Left', 'url': task.leftImageUrl!});
    }
    if (task.rightImageUrl != null) {
      images.add({'type': 'Right', 'url': task.rightImageUrl!});
    }
    if (task.closeImageUrl != null) {
      images.add({'type': 'Close', 'url': task.closeImageUrl!});
    }
    
    if (images.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.0,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        final image = images[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: image['url']!.isNotEmpty && image['url']!.startsWith('data:image')
                      ? Builder(
                          builder: (context) {
                            final imageBytes = _decodeBase64Image(image['url']!);
                            if (imageBytes != null) {
                              return Image.memory(
                                imageBytes,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Center(
                                    child: Icon(
                                      Icons.image,
                                      color: AppColors.secondaryText,
                                      size: 32,
                                    ),
                                  );
                                },
                              );
                            } else {
                              return Center(
                                child: Icon(
                                  Icons.image,
                                  color: AppColors.secondaryText,
                                  size: 32,
                                ),
                              );
                            }
                          },
                        )
                      : Center(
                          child: Icon(
                            Icons.image,
                            color: AppColors.secondaryText,
                            size: 32,
                          ),
                        ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  color: AppColors.cardBackground,
                  child: Text(
                    image['type']!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primaryText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


