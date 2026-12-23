import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/models/task_model.dart';
import '../../../data/services/theme_service.dart';

class AcceptedTaskCard extends StatelessWidget {
  final TaskModel task;
  final int index;
  final VoidCallback? onDetails;
  final VoidCallback? onSubmit; // Callback for submit action
  final bool isLoading; // Loading state for submit button

  const AcceptedTaskCard({
    super.key,
    required this.task,
    required this.index,
    this.onDetails,
    this.onSubmit,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Get.find<ThemeService>().isDarkMode.value;
    final cardColor = isDark ? AppColors.cardBackground : Colors.white;
    
    return GestureDetector(
      onTap: onDetails,
      child: Stack(
        children: [
          Container(
            margin: EdgeInsets.only(bottom: Responsive.sp(12)),
            padding: EdgeInsets.all(Responsive.sp(14)),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(Responsive.sp(10)),
              border: Border.all(
                color: isDark 
                    ? AppColors.primary.withOpacity(0.5) 
                    : AppColors.primary.withOpacity(0.2),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark 
                      ? Colors.black.withOpacity(0.3)
                      : Colors.black.withOpacity(0.15),
                  blurRadius: isDark ? 8 : 12,
                  offset: Offset(0, isDark ? 2 : 4),
                  spreadRadius: isDark ? 0 : 1,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Task number
                    Padding(
                      padding: EdgeInsets.only(right: Responsive.sp(10)),
                      child: Text(
                        '${(index + 1).toString().padLeft(2, '0')}:',
                        style: TextStyle(
                          fontSize: Responsive.fontSize(12),
                          color: AppColors.primaryText,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    
                    // Task content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Task title
                          Text(
                            (task.title.toUpperCase().startsWith('TASK:') ? task.title : 'TASK: ${task.title}'),
                            style: TextStyle(
                              fontSize: Responsive.fontSize(15),
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryText,
                              letterSpacing: -0.15,
                              height: 1.5,
                            ),
                          ),
                          
                          SizedBox(height: Responsive.sp(8)),
                          
                          // Task image and details
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Task image
                              Container(
                                width: Responsive.sp(66),
                                height: Responsive.sp(42),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(Responsive.sp(6)),
                                  color: AppColors.cardBackground,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(Responsive.sp(6)),
                                  child: _buildTaskImage(
                                    task.imageUrl,
                                    width: Responsive.sp(66),
                                    height: Responsive.sp(42),
                                  ),
                                ),
                              ),
                              
                              SizedBox(width: Responsive.sp(18)),
                              
                              // Task details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Location: ${task.location}',
                                      style: TextStyle(
                                        fontSize: Responsive.fontSize(9),
                                        color: AppColors.primaryText,
                                        height: 1.25,
                                        letterSpacing: 0.18,
                                      ),
                                    ),
                                    SizedBox(height: Responsive.sp(4)),
                                    Text(
                                      'Reward: ${task.reward.toStringAsFixed(2)} BDT',
                                      style: TextStyle(
                                        fontSize: Responsive.fontSize(9),
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w600,
                                        height: 1.25,
                                        letterSpacing: 0.18,
                                      ),
                                    ),
                                    SizedBox(height: Responsive.sp(4)),
                                    Text(
                                      'Status: Accepted',
                                      style: TextStyle(
                                        fontSize: Responsive.fontSize(9),
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                        height: 1.25,
                                        letterSpacing: 0.18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              // Arrow icon
                              Transform.rotate(
                                angle: 0,
                                child: Icon(
                                  Icons.arrow_forward_ios,
                                  size: Responsive.sp(12),
                                  color: AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: Responsive.sp(12)),
                
                // Submit Task Button
                GestureDetector(
                  onTap: isLoading ? null : onSubmit,
                  child: Opacity(
                    opacity: isLoading ? 0.6 : 1.0,
                    child: Container(
                      height: Responsive.sp(40),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(Responsive.sp(8)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: isLoading
                            ? [
                                SizedBox(
                                  width: Responsive.sp(18),
                                  height: Responsive.sp(18),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                ),
                              ]
                            : [
                                Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: Responsive.sp(18),
                                ),
                                SizedBox(width: Responsive.sp(8)),
                                Text(
                                  'Submit Task',
                                  style: TextStyle(
                                    fontSize: Responsive.fontSize(14),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Expiry badge
          _buildExpiryBadge(),
        ],
      ),
    );
  }

  // Helper function to decode base64 from data URL
  Uint8List? _decodeBase64Image(String dataUrl) {
    try {
      if (dataUrl.isEmpty || !dataUrl.startsWith('data:image')) {
        return null;
      }
      
      // Extract base64 part after comma (format: data:image/jpeg;base64,<base64_string>)
      String base64String;
      if (dataUrl.contains(',')) {
        base64String = dataUrl.substring(dataUrl.indexOf(',') + 1);
      } else {
        base64String = dataUrl.replaceFirst(RegExp(r'data:image/[^;]+;base64,'), '');
      }
      
      base64String = base64String.trim();
      return base64Decode(base64String);
    } catch (e) {
      debugPrint('Error decoding base64 image: $e');
      return null;
    }
  }

  Widget _buildTaskImage(String imageUrl, {required double width, required double height}) {
    if (imageUrl.isNotEmpty && imageUrl.startsWith('data:image')) {
      final imageBytes = _decodeBase64Image(imageUrl);
      if (imageBytes != null) {
        return Image.memory(
          imageBytes,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Image.asset(
              'assets/figma_exports/50f61fdb67813faee19ba296bbb09fda88e00dfd.png',
              width: width,
              height: height,
              fit: BoxFit.cover,
            );
          },
        );
      }
    } else if (imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(
            'assets/figma_exports/50f61fdb67813faee19ba296bbb09fda88e00dfd.png',
            width: width,
            height: height,
            fit: BoxFit.cover,
          );
        },
      );
    }
    
    return Image.asset(
      'assets/figma_exports/50f61fdb67813faee19ba296bbb09fda88e00dfd.png',
      width: width,
      height: height,
      fit: BoxFit.cover,
    );
  }

  Widget _buildExpiryBadge() {
    if (task.deadline == null) return const SizedBox.shrink();
    
    final deadlineText = '${task.deadline!.day.toString().padLeft(2, '0')}/${task.deadline!.month.toString().padLeft(2, '0')}/${task.deadline!.year.toString().substring(2)}';
    
    return Positioned(
      right: Responsive.sp(10),
      bottom: Responsive.sp(80),  // Higher because of submit button
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.sp(6),
          vertical: Responsive.sp(3),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Responsive.sp(12)),
          border: Border.all(color: AppColors.error.withOpacity(0.5)),
        ),
        child: RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: Responsive.fontSize(8),
              height: 1.25,
              letterSpacing: 0.16,
            ),
            children: [
              TextSpan(
                text: 'Exp: ',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.error,
                ),
              ),
              TextSpan(
                text: deadlineText,
                style: TextStyle(
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

