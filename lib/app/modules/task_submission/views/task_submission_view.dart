import 'dart:convert';
import 'package:braincount/app/core/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dotted_border/dotted_border.dart';
import '../controllers/task_submission_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/custom_button.dart';
import '../../../data/services/camera_service.dart';

class TaskSubmissionView extends GetView<TaskSubmissionController> {
  const TaskSubmissionView({super.key});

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
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: Responsive.md,
                    right: Responsive.md,
                    top: Responsive.md,
                    bottom: Responsive.md + MediaQuery.of(context).padding.bottom + 80,  // Bottom nav + device nav
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Current Billboard Image
                      _buildCurrentBillboardImage(),
                      SizedBox(height: Responsive.lgVertical),
                      // Status Section (4 different parts)
                      _buildStatusSection(),
                      SizedBox(height: Responsive.lgVertical),
                      // Notes Section
                      _buildNotesSection(),
                      SizedBox(height: Responsive.lgVertical),
                      // Billboard Pictures
                      _buildPicturesSection(),
                      SizedBox(height: Responsive.lgVertical),
                      // Upload List
                      _buildUploadList(),
                      SizedBox(height: Responsive.lgVertical),
                      // Submit Button
                      Obx(() => CustomButton(
                            text: 'Submit',
                            onPressed: controller.submitTask,
                            isLoading: controller.isSubmitting.value,
                          )),
                      SizedBox(height: Responsive.lgVertical),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      )),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.only(bottom: Responsive.sm),
      decoration: BoxDecoration(
        color: Colors.transparent,
      ),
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
              'Task Submission',
              style: TextStyle(
                fontSize: Responsive.fontSize(18),
                fontWeight: FontWeight.bold,
                color: AppColors.primaryText,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(width: Responsive.sp(40)),
        ],
      ),
    );
  }

  Widget _buildCurrentBillboardImage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
             Text(
              'Current Billboard Image:',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: Responsive.fontSize(14),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.sp(12), 
                vertical: Responsive.sp(4)
              ),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.8),
                borderRadius: BorderRadius.circular(Responsive.radiusLg),
              ),
              child: Text(
                'Severe Damage',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: Responsive.fontSize(11),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: Responsive.smVertical),
        ClipRRect(
          borderRadius: BorderRadius.circular(Responsive.radiusLg),
          child: Image.asset(
            'assets/designs/dashboard dafult.png',
            width: double.infinity,
            height: Responsive.sp(150),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: double.infinity,
                height: Responsive.sp(150),
                color: AppColors.cardBackground,
                child:  Icon(
                  Icons.image,
                  color: AppColors.secondaryText,
                  size: Responsive.sp(48),
                ),
              );
            },
          ),
        ),
        SizedBox(height: Responsive.smVertical),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: () {},
              icon: Icon(Icons.map, color: AppColors.success, size: Responsive.sp(16)),
              label: Text(
                'See Map',
                style: TextStyle(
                  color: AppColors.success,
                  fontSize: Responsive.fontSize(12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller.notesController,
          maxLines: 3,
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: Responsive.fontSize(14),
          ),
          decoration: InputDecoration(
            hintText: 'intentional damage or hacking of display system',
            hintStyle: TextStyle(
              color: AppColors.secondaryText,
              fontSize: Responsive.fontSize(14),
            ),
            filled: true,
            fillColor: AppColors.cardBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Responsive.radiusLg),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusSection() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Responsive.md, vertical: Responsive.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(Responsive.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Status Assessment',
                style: TextStyle(
                  fontSize: Responsive.fontSize(16),
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
              Spacer(),
              Obx(() {
                final hasAllSelections = controller.colourStatus.value != null &&
                    controller.structureStatus.value != null &&
                    controller.mediumStatus.value != null &&
                    controller.communicationStatus.value != null;
                if (!hasAllSelections) {
                  return Text(
                    '* Required',
                    style: TextStyle(
                      fontSize: Responsive.fontSize(12),
                      color: Colors.orange,
                      fontStyle: FontStyle.italic,
                    ),
                  );
                }
                return SizedBox.shrink();
              }),
            ],
          ),
          SizedBox(height: Responsive.mdVertical),
          // Colour Status
          Obx(() => _buildStatusDropdown(
            label: 'Colour Status *',
            value: controller.colourStatus.value,
            options: controller.colourStatusOptions,
            onChanged: (value) => controller.colourStatus.value = value,
          )),
          SizedBox(height: Responsive.mdVertical),
          // Structure Status
          Obx(() => _buildStatusDropdown(
            label: 'Structure Status *',
            value: controller.structureStatus.value,
            options: controller.structureStatusOptions,
            onChanged: (value) => controller.structureStatus.value = value,
          )),
          SizedBox(height: Responsive.mdVertical),
          // Medium Status
          Obx(() => _buildStatusDropdown(
            label: 'Medium Status *',
            value: controller.mediumStatus.value,
            options: controller.mediumStatusOptions,
            onChanged: (value) => controller.mediumStatus.value = value,
          )),
          SizedBox(height: Responsive.mdVertical),
          // Communication Status
          Obx(() => _buildStatusDropdown(
            label: 'Communication Status *',
            value: controller.communicationStatus.value,
            options: controller.communicationStatusOptions,
            onChanged: (value) => controller.communicationStatus.value = value,
          )),
        ],
      ),
    );
  }

  Widget _buildStatusDropdown({
    required String label,
    required String? value,
    required List<String> options,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Responsive.fontSize(14),
            fontWeight: FontWeight.w500,
            color: AppColors.primaryText,
          ),
        ),
        SizedBox(height: Responsive.sp(8)),
        Container(
          padding: EdgeInsets.symmetric(horizontal: Responsive.md),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            border: Border.all(
              color: value == null ? AppColors.border.withOpacity(0.5) : AppColors.primary,
              width: value == null ? 1 : 2,
            ),
            borderRadius: BorderRadius.circular(Responsive.radiusMd),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: SizedBox.shrink(),
            icon: Icon(
              Icons.arrow_drop_down,
              color: AppColors.primaryText,
            ),
            dropdownColor: AppColors.cardBackground,
            hint: Text(
              'Select $label',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: Responsive.fontSize(14),
              ),
            ),
            items: options.map((String option) {
              // Get color based on status
              Color statusColor = AppColors.primaryText;
              if (option == 'critical') {
                statusColor = Colors.red;
              } else if (option == 'degraded') {
                statusColor = Colors.orange;
              } else if (option == 'good') {
                statusColor = Colors.green;
              }
              
              return DropdownMenuItem<String>(
                value: option,
                child: Row(
                  children: [
                    Container(
                      width: Responsive.sp(12),
                      height: Responsive.sp(12),
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: Responsive.sp(8)),
                    Text(
                      option.toUpperCase(),
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: Responsive.fontSize(14),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: onChanged,
            selectedItemBuilder: (BuildContext context) {
              return options.map((String option) {
                Color statusColor = AppColors.primaryText;
                if (option == 'critical') {
                  statusColor = Colors.red;
                } else if (option == 'degraded') {
                  statusColor = Colors.orange;
                } else if (option == 'good') {
                  statusColor = Colors.green;
                }
                
                return Row(
                  children: [
                    if (value == option) ...[
                      Container(
                        width: Responsive.sp(12),
                        height: Responsive.sp(12),
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: Responsive.sp(8)),
                    ],
                    Text(
                      value == option ? option.toUpperCase() : option.toUpperCase(),
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: Responsive.fontSize(14),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              }).toList();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPicturesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Billboard Picture:',
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: Responsive.fontSize(14),
          ),
        ),
        SizedBox(height: Responsive.sp(4)),
         Text(
          'You can select 4 images at once. Only JPG or PNG supported.',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: Responsive.fontSize(11),
          ),
        ),
        SizedBox(height: Responsive.mdVertical),
        // Image Slots
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildImageSlot(0),
            _buildImageSlot(1),
            _buildImageSlot(2),
            _buildImageSlot(3),
          ],
        ),
      ],
    );
  }

  Widget _buildImageSlot(int index) {
    return Obx(() {
      final hasImage = controller.submittedImages.containsKey(index);
      final isUploading = controller.isUploading.contains(index);
      
      return GestureDetector(
        onTap: hasImage ? null : () => controller.captureImage(index),
        child: DottedBorder(
          options: RoundedRectDottedBorderOptions(
            color: AppColors.borderColor,
            strokeWidth: 2,
            dashPattern: [Responsive.sp(6), Responsive.sp(3)],
            radius: Radius.circular(Responsive.radiusLg),
          ),
          child: Container(
            width: Responsive.sp(70),
            height: Responsive.sp(70),
            clipBehavior: Clip.none,
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(Responsive.radiusLg),
            ),
            child: hasImage
                ? Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(Responsive.radiusLg),
                        child: Image.memory(
                          base64Decode(
                              controller.submittedImages[index]!.base64Data),
                          width: Responsive.sp(70),
                          height: Responsive.sp(70),
                          fit: BoxFit.cover,
                        ),
                      ),
                      // Reload button
                      Positioned(
                        top: Responsive.sp(-9),
                        right: Responsive.sp(-8),
                        child: GestureDetector(
                          onTap: () => controller.captureImage(index),
                          child: Container(
                            padding: EdgeInsets.all(Responsive.sp(0)),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.refresh,
                              size: Responsive.sp(20),
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : isUploading
                    ? Center(
                        child: SizedBox(
                          width: Responsive.sp(24),
                          height: Responsive.sp(24),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                      )
                    : Icon(
                        Icons.add,
                        color: AppColors.secondaryText,
                        size: Responsive.sp(32),
                      ),
          ),
        ),
      );
    });
  }

  Widget _buildUploadList() {
    return Obx(() {
      if (controller.submittedImages.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        children: controller.submittedImages.entries.map((entry) {
          final index = entry.key;
          final image = entry.value;
          final isUploading = controller.isUploading.contains(index);

          return Container(
            margin: EdgeInsets.only(bottom: Responsive.smVertical),
            padding: EdgeInsets.all(Responsive.md),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(Responsive.radiusLg),
              border: Border.all(
                color: AppColors.border.withOpacity(0.3),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.description,
                  color: AppColors.info,
                  size: Responsive.sp(32),
                ),
                SizedBox(width: Responsive.sp(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        image.fileName,
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: Responsive.fontSize(14),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: Responsive.sp(4)),
                      Row(
                        children: [
                          Text(
                            '${CameraService.formatFileSize(image.fileSize)} • ',
                            style:  TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: Responsive.fontSize(12),
                            ),
                          ),
                          if (isUploading)
                            Text(
                              'Uploading...',
                              style: TextStyle(
                                color: AppColors.warning,
                                fontSize: Responsive.fontSize(12),
                              ),
                            )
                          else
                            Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: AppColors.success,
                                  size: Responsive.sp(14),
                                ),
                                SizedBox(width: Responsive.sp(4)),
                                Text(
                                  'Completed',
                                  style: TextStyle(
                                    color: AppColors.success,
                                    fontSize: Responsive.fontSize(12),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    });
  }
}


