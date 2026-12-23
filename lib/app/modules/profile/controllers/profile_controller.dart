import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../../../data/models/user_model.dart';
import '../../../data/services/storage_service.dart';
import '../../../data/services/api_service.dart';
import '../../../data/services/theme_service.dart';
import '../../../routes/app_routes.dart';

class ProfileController extends GetxController {
  final currentUser = Rxn<UserModel>();
  Rxn<UserModel> get user => currentUser; // Alias for currentUser
  
  // Language selection
  final selectedLanguage = 'EN'.obs;
  final availableLanguages = ['EN', 'BN'];
  
  // Theme service
  final ThemeService _themeService = Get.find<ThemeService>();
  
  // Computed property for theme mode
  bool get isDarkMode => _themeService.isDarkMode.value;
  RxBool get isDarkModeObs => _themeService.isDarkMode;

  // Edit states
  final isEditingPhone = false.obs;
  final isEditingProfilePic = false.obs;
  final phoneEditingController = TextEditingController();

  void navigateToLogin() {
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }
  
  void changeLanguage(String language) {
    selectedLanguage.value = language;
    // TODO: Implement actual language change logic with GetX localization
  }
  
  void toggleTheme() {
    _themeService.toggleTheme();
  }

  Future<void> loadUserData() async {
    try {
      // Load user from storage first
      final userData = await StorageService.getUser();
      if (userData != null) {
        currentUser.value = userData;
      }
      
      // Refresh balance from dashboard API
      try {
        final stats = await ApiService.getDashboardStats();
        if (userData != null && stats.balance != userData.balance) {
          final updatedUser = userData.copyWith(balance: stats.balance);
          await StorageService.saveUser(updatedUser);
          currentUser.value = updatedUser;
        }
      } catch (e) {
        // If API fails, keep existing user data
      }
    } catch (e) {
      // Error handled silently
    }
  }

  void goToBalanceHistory() {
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

  void startEditingPhone() {
    phoneEditingController.text = currentUser.value?.phone ?? '';
    isEditingPhone.value = true;
  }

  void cancelEditingPhone() {
    isEditingPhone.value = false;
    phoneEditingController.clear();
  }

  Future<void> savePhoneNumber() async {
    try {
      final newPhone = phoneEditingController.text.trim();
      if (newPhone.isEmpty) {
        Get.snackbar(
          'Error',
          'Phone number cannot be empty',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error,
          colorText: Colors.white,
        );
        return;
      }

      await ApiService.updateProfile(phoneNumber: newPhone);
      
      // Update local user data
      if (currentUser.value != null) {
        final updatedUser = currentUser.value!.copyWith(phone: newPhone);
        await StorageService.saveUser(updatedUser);
        currentUser.value = updatedUser;
      }

      isEditingPhone.value = false;
      Get.snackbar(
        'Success',
        'Phone number updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update phone number: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Colors.white,
      );
    }
  }

  Future<void> pickAndUpdateProfileImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image == null) {
        isEditingProfilePic.value = false;
        return;
      }

      // Read image file and convert to base64
      final File imageFile = File(image.path);
      final List<int> imageBytes = await imageFile.readAsBytes();
      final String base64Image = base64Encode(imageBytes);
      final String dataUri = 'data:image/jpeg;base64,$base64Image';

      // Update profile image
      await ApiService.updateProfile(profileImageBase64: dataUri);

      // Update local user data
      if (currentUser.value != null) {
        final updatedUser = currentUser.value!.copyWith(photoUrl: dataUri);
        await StorageService.saveUser(updatedUser);
        currentUser.value = updatedUser;
      }

      isEditingProfilePic.value = false;
      Get.snackbar(
        'Success',
        'Profile picture updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Colors.white,
      );
    } catch (e) {
      isEditingProfilePic.value = false;
      Get.snackbar(
        'Error',
        'Failed to update profile picture: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Colors.white,
      );
    }
  }

  @override
  void onClose() {
    phoneEditingController.dispose();
    super.onClose();
  }
}


