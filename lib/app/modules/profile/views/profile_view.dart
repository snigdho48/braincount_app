import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../controllers/profile_controller.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/services/api_service.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale;
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User Header
                
                SizedBox(height: 6 * scale),
                
                // Back Button & Title
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16 * scale),
                  child: Row(
                    children: [
                      // GestureDetector(
                      //   onTap: () => Get.back(),
                      //   child: Container(
                      //     padding: EdgeInsets.all(8 * scale),
                      //     child: Icon(
                      //       Icons.arrow_back_ios,
                      //       size: 18 * scale,
                      //       color: Colors.white,
                      //     ),
                      //   ),
                      // ),
                      Expanded(
                        child: Text(
                          'Profile',
                          style: TextStyle(
                            fontFamily: 'BebasNeue',
                            fontSize: 20 * scale,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryText,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      // SizedBox(width: 34 * scale), // Balance back button
                    ],
                  ),
                ),
                
                SizedBox(height: 48 * scale),
                
                // Main Content
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16 * scale),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile Card
                      _buildProfileCard(scale),
                      
                      SizedBox(height: 20 * scale),
                      
                      // Information Section
                      _buildInformationSection(scale),
                      
                      SizedBox(height: 20 * scale),
                      
                      // Preferences Section
                      _buildPreferencesSection(scale),
                      
                      SizedBox(height: 30 * scale),
                      
                      // Logout Button
                      _buildLogoutButton(scale),
                      
                      // Bottom padding for nav + device navigation
                      SizedBox(height: 80 * scale + MediaQuery.of(context).padding.bottom),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      )),
    );
  }

  Widget _buildLogoutButton(double scale) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16 * scale),
      child: GestureDetector(
        onTap: controller.navigateToLogin,
        child: Container(
          width: double.infinity,
          height: 50 * scale,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFF4B4B),
                Color(0xFFE63946),
              ],
            ),
            borderRadius: BorderRadius.circular(11 * scale),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE63946).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.logout,
                size: 20 * scale,
                color: Colors.white,
              ),
              SizedBox(width: 10 * scale),
              Text(
                'Logout',
                style: TextStyle(
                  fontFamily: 'BebasNeue',
                  fontSize: 16 * scale,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(double scale) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: 361 * scale,
      height: 149 * scale,
      padding: EdgeInsets.symmetric(horizontal: 20 * scale, vertical: 26 * scale),
      decoration: BoxDecoration(
        // Always use dark mode gradient (purple gradient)
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.fromARGB(255, 127, 80, 163),
            Color(0xFF7B1BAB),
            Color.fromARGB(255, 157, 43, 245),
          ],
        ),
        borderRadius: BorderRadius.circular(20 * scale),
        // No border in any theme
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Avatar (always use dark mode styling)
          Container(
            width: 106 * scale,
            height: 97 * scale,
            padding: EdgeInsets.all(5 * scale),
            decoration: BoxDecoration(
              color: const Color(0xFFE0B8FF),  // Always light purple background
              borderRadius: BorderRadius.circular(13 * scale),
            ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(13 * scale),
                  child: Obx(() {
                    final photoUrl = controller.user.value?.photoUrl;
                    return photoUrl != null && photoUrl.isNotEmpty
                        ? (photoUrl.startsWith('data:image')
                            ? Image.memory(
                                // Base64 image - extract base64 part and decode
                                base64Decode(photoUrl.split(',')[1]),
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: const Color(0xFFE0B8FF),
                                  child: Icon(
                                    Icons.person,
                                    size: 50 * scale,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : Image.network(
                                // Network URL (fallback for old data)
                                photoUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: const Color(0xFFE0B8FF),
                                  child: Icon(
                                    Icons.person,
                                    size: 50 * scale,
                                    color: Colors.white,
                                  ),
                                ),
                              ))
                        : Image.asset(
                            'assets/figma_exports/52ec367639c91dd0186e7c21dba64d8ed1375a47.png',
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: const Color(0xFFE0B8FF),
                              child: Icon(
                                Icons.person,
                                size: 50 * scale,
                                color: Colors.white,
                              ),
                            ),
                          );
                  }),
                ),
                Positioned(
                  top: 5 * scale,
                  right: 5 * scale,
                  child: Obx(() => GestureDetector(
                    onTap: () {
                      if (controller.isEditingProfilePic.value) {
                        controller.isEditingProfilePic.value = false;
                      } else {
                        controller.isEditingProfilePic.value = true;
                        controller.pickAndUpdateProfileImage();
                      }
                    },
                    child: Container(
                      width: 22 * scale,
                      height: 22 * scale,
                      decoration: BoxDecoration(
                        color: Colors.white,  // Always white circle
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF5B099B),
                          width: 1.5 * scale,
                        ),
                      ),
                      child: Icon(
                        controller.isEditingProfilePic.value ? Icons.close : Icons.edit,
                        size: 14 * scale,
                        color: const Color(0xFF5B099B),  // Always purple icon
                      ),
                    ),
                  )),
                ),
              ],
            ),
          ),
          
          // User Info
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Balance
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/figma_exports/52a872e8cda9ffb4d0024f72bc025103b71aefd9.png',
                    width: 27 * scale,
                    height: 27 * scale,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.currency_bitcoin,
                      size: 27 * scale,
                      color: const Color(0xFFFFBB27),
                    ),
                  ),
                  SizedBox(width: 4 * scale),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() => Text(
                        controller.user.value?.balance.toStringAsFixed(0) ?? '2,387',
                        style: TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,  // Always white text
                        ),
                      )),
                      Text(
                        'Balance',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10 * scale,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFDEA5FF),  // Always light purple
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              // Name
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Obx(() {
                    final user = controller.user.value;
                    // Show name if exists, else show username, else fallback
                    final displayName = (user?.name != null && user!.name.isNotEmpty)
                        ? user.name
                        : (user?.username ?? 'NAFSIN RAHMAN');
                    return Text(
                      displayName.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'BebasNeue',
                        fontSize: 20 * scale,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,  // Always white text
                      ),
                      textAlign: TextAlign.center,
                    );
                  }),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInformationSection(double scale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informations:',
          style: TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 13 * scale,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF7B7B7B),
          ),
        ),
        SizedBox(height: 5 * scale),
        
        // All three rows grouped together as one container
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(11 * scale),
          ),
          child: Column(
            children: [
              // Email Row
              Container(
                padding: EdgeInsets.symmetric(horizontal: 39 * scale, vertical: 23 * scale),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.divider,
                      width: Responsive.sp(3.05),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/figma_exports/388e9002c3b03627b8d59a100889100bb11d532e.png',
                      width: 20 * scale,
                      height: 20 * scale,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.email,
                        size: 20 * scale,
                        color: AppColors.primaryText,
                      ),
                    ),
                    SizedBox(width: 18 * scale),
                    Text(
                      'Email:',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16 * scale,
                        fontWeight: FontWeight.w400,
                        color: AppColors.primaryText,
                        letterSpacing: 0.32 * scale,
                      ),
                    ),
                    SizedBox(width: 42 * scale),
                    Expanded(
                      child: Obx(() => Text(
                        textAlign: TextAlign.end,
                        controller.user.value?.email ?? 'N/A',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w400,
                          color: AppColors.secondaryText,
                          letterSpacing: 0.32 * scale,
                        ),
                        overflow: TextOverflow.ellipsis,
                      )),
                    ),
                  ],
                ),
              ),
              
              // Phone Row
              Container(
                padding: EdgeInsets.symmetric(horizontal: 37 * scale, vertical: 21 * scale),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.divider,
                      width: Responsive.sp(3),
                    ),
                  ),
                ),
                child: Obx(() {
                  final isEditing = controller.isEditingPhone.value;
                  return Row(
                    children: [
                      Image.asset(
                        'assets/figma_exports/5ebda7c46aa25670e261fe423176ad470bfc21fc.png',
                        width: 24 * scale,
                        height: 24 * scale,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.phone,
                          size: 24 * scale,
                          color: AppColors.primaryText,
                        ),
                      ),
                      SizedBox(width: 16 * scale),
                      Text(
                        'Phone:',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w400,
                          color: AppColors.primaryText,
                          letterSpacing: 0.32 * scale,
                        ),
                      ),
                      SizedBox(width: 16 * scale),
                      Expanded(
                        child: isEditing
                            ? Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: controller.phoneEditingController,
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 16 * scale,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.primaryText,
                                        letterSpacing: 0.32 * scale,
                                      ),
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        hintText: 'Enter phone number',
                                        hintStyle: TextStyle(
                                          color: AppColors.secondaryText,
                                          fontSize: 16 * scale,
                                        ),
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      keyboardType: TextInputType.phone,
                                      autofocus: true,
                                    ),
                                  ),
                                  SizedBox(width: 8 * scale),
                                  GestureDetector(
                                    onTap: controller.savePhoneNumber,
                                    child: Container(
                                      padding: EdgeInsets.all(4 * scale),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(4 * scale),
                                      ),
                                      child: Icon(
                                        Icons.check,
                                        size: 18 * scale,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 4 * scale),
                                  GestureDetector(
                                    onTap: controller.cancelEditingPhone,
                                    child: Container(
                                      padding: EdgeInsets.all(4 * scale),
                                      decoration: BoxDecoration(
                                        color: AppColors.error,
                                        borderRadius: BorderRadius.circular(4 * scale),
                                      ),
                                      child: Icon(
                                        Icons.close,
                                        size: 18 * scale,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Text(
                                      textAlign: TextAlign.end,
                                      controller.user.value?.phone ?? 'N/A',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 16 * scale,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.secondaryText,
                                        letterSpacing: 0.32 * scale,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SizedBox(width: 8 * scale),
                                  GestureDetector(
                                    onTap: controller.startEditingPhone,
                                    child: Container(
                                      padding: EdgeInsets.all(4 * scale),
                                      decoration: BoxDecoration(
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.circular(4 * scale),
                                      ),
                                      child: Icon(
                                        Icons.edit,
                                        size: 18 * scale,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  );
                }),
              ),
              
              // Total Withdraw Row
            //   Container(
            //     height: 67 * scale,
            //     padding: EdgeInsets.symmetric(horizontal: 35 * scale, vertical: 19 * scale),
            //     child: Row(
            //       children: [
            //         Image.asset(
            //           'assets/figma_exports/c33c2922af6e3138ba83c64c20e4f805a0c07d4a.png',
            //           width: 26 * scale,
            //           height: 26 * scale,
            //           errorBuilder: (context, error, stackTrace) => Icon(
            //             Icons.account_balance_wallet,
            //             size: 26 * scale,
            //             color: Colors.white,
            //           ),
            //         ),
            //         SizedBox(width: 16 * scale),
            //         Text(
            //           'Total Withdraw:',
            //           style: TextStyle(
            //             fontFamily: 'Inter',
            //             fontSize: 16 * scale,
            //             fontWeight: FontWeight.w400,
            //             color: Colors.white,
            //             letterSpacing: 0.32 * scale,
            //           ),
            //         ),
            //         SizedBox(width: 39 * scale),
            //         Text(
            //           '23,322 BDT',
            //           style: TextStyle(
            //             fontFamily: 'Inter',
            //             fontSize: 16 * scale,
            //             fontWeight: FontWeight.w400,
            //             color: const Color(0xFF888787),
            //             letterSpacing: 0.32 * scale,
            //           ),
            //         ),
            //       ],
            //     ),
            //   ),
            // 
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreferencesSection(double scale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preference:',
          style: TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 13 * scale,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF7B7B7B),
          ),
        ),
        SizedBox(height: 6 * scale),
        
        // Both rows grouped together as one container
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(11 * scale),
          ),
          child: Column(
            children: [
              // Language Row
              Container(
             
                padding: EdgeInsets.symmetric(horizontal: 39 * scale, vertical: 22 * scale),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.divider,
                      width: Responsive.sp(3),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/figma_exports/e625ba0757712e63f8dea7328c4031b13cb43b91.png',
                          width: 22 * scale,
                          height: 22 * scale,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.language,
                            size: 22 * scale,
                            color: AppColors.primaryText,
                          ),
                        ),
                        SizedBox(width: 16 * scale),
                        Text(
                          'Language:',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16 * scale,
                            fontWeight: FontWeight.w400,
                            color: AppColors.primaryText,
                            letterSpacing: 0.32 * scale,
                          ),
                        ),
                      ],
                    ),
              GestureDetector(
                onTap: () => _showLanguageSelector(scale),
                child: Container(
                
                  padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 4 * scale),
                  decoration: BoxDecoration(
                    color: controller.isDarkMode ? AppColors.tertiaryBackground : AppColors.shadowColor,
                    borderRadius: BorderRadius.circular(24 * scale),
                    border: Border.all(
                      color: controller.isDarkMode ? AppColors.divider : AppColors.divider,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(() => Text(
                        controller.selectedLanguage.value,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w400,
                          color: AppColors.secondaryText,
                          letterSpacing: 0.24 * scale,
                        ),
                      )),
                      SizedBox(width: 5 * scale),
                      Icon(
                        Icons.arrow_drop_down,
                        size: 16 * scale,
                        color: AppColors.secondaryText,
                      ),
                    ],
                  ),
                ),
              ),
                  ],
                ),
              ),
              
              // Theme Row
              GestureDetector(
                onTap: () => _showThemeSelector(scale),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 39 * scale, vertical: 20 * scale),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: AppColors.divider,
                        width: Responsive.sp(3),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'assets/figma_exports/37e5b09f05424b21df5d9d6c983e73dff12561ea.png',
                            width: 26 * scale,
                            height: 26 * scale,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.palette,
                              size: 26 * scale,
                              color: AppColors.primaryText,
                            ),
                          ),
                          SizedBox(width: 12 * scale),
                          Text(
                            'Theme:',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16 * scale,
                              fontWeight: FontWeight.w400,
                              color: AppColors.primaryText,
                              letterSpacing: 0.32 * scale,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 4 * scale),
                        decoration: BoxDecoration(
                          color: controller.isDarkMode
                              ? AppColors.tertiaryBackground
                              : AppColors.shadowColor,
                          borderRadius: BorderRadius.circular(24 * scale),
                          border: Border.all(
                            color: controller.isDarkMode ? AppColors.divider : AppColors.divider,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Obx(() => Text(
                              controller.isDarkMode ? 'Dark' : 'Light',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16 * scale,
                                fontWeight: FontWeight.w400,
                                color: AppColors.secondaryText,
                                letterSpacing: 0.32 * scale,
                              ),
                            )),
                            SizedBox(width: 5 * scale),
                            Icon(
                              Icons.arrow_drop_down,
                              size: 16 * scale,
                              color: AppColors.secondaryText,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Change Password Row
              GestureDetector(
                onTap: () => _showChangePasswordModal(scale),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 39 * scale, vertical: 20 * scale),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.lock,
                            size: 26 * scale,
                            color: AppColors.primaryText,
                          ),
                          SizedBox(width: 12 * scale),
                          Text(
                            'Change Password:',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16 * scale,
                              fontWeight: FontWeight.w400,
                              color: AppColors.primaryText,
                              letterSpacing: 0.32 * scale,
                            ),
                          ),
                        ],
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16 * scale,
                        color: AppColors.secondaryText,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showLanguageSelector(double scale) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20 * scale),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: EdgeInsets.only(top: 12 * scale),
              width: 40 * scale,
              height: 4 * scale,
              decoration: BoxDecoration(
                color: AppColors.secondaryText,
                borderRadius: BorderRadius.circular(2 * scale),
              ),
            ),
            
            // Title
            Padding(
              padding: EdgeInsets.all(20 * scale),
              child: Text(
                'Select Language',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18 * scale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryText,
                ),
              ),
            ),
            
            // Language options
            ...controller.availableLanguages.map((language) {
              return Obx(() {
                final isSelected = controller.selectedLanguage.value == language;
                return InkWell(
                  onTap: () {
                    controller.changeLanguage(language);
                    Get.back();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20 * scale,
                      vertical: 16 * scale,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? AppColors.primary.withOpacity(0.1)
                          : Colors.transparent,
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.divider,
                          width: Responsive.sp(3),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          language == 'EN' ? 'English' : 'বাংলা',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16 * scale,
                            fontWeight: FontWeight.w400,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.secondaryText,
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                            size: 20 * scale,
                          ),
                      ],
                    ),
                  ),
                );
              });
            }),
            
            SizedBox(height: 20 * scale),
          ],
        ),
      ),
      isDismissible: true,
      enableDrag: true,
    );
  }

  void _showThemeSelector(double scale) {
    final themes = [
      {'name': 'Dark', 'value': true, 'icon': Icons.dark_mode},
      {'name': 'Light', 'value': false, 'icon': Icons.light_mode},
    ];

    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20 * scale),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: EdgeInsets.only(top: 12 * scale),
              width: 40 * scale,
              height: 4 * scale,
              decoration: BoxDecoration(
                color: AppColors.secondaryText,
                borderRadius: BorderRadius.circular(2 * scale),
              ),
            ),
            
            // Title
            Padding(
              padding: EdgeInsets.all(20 * scale),
              child: Text(
                'Select Theme',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18 * scale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryText,
                ),
              ),
            ),
            
            // Theme options
            ...themes.map((theme) {
              return Obx(() {
                final isSelected = controller.isDarkMode == theme['value'];
                return InkWell(
                  onTap: () {
                    controller.toggleTheme();
                    Get.back();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20 * scale,
                      vertical: 16 * scale,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? AppColors.primary.withOpacity(0.1)
                          : Colors.transparent,
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.divider,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              theme['icon'] as IconData,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.secondaryText,
                              size: 24 * scale,
                            ),
                            SizedBox(width: 16 * scale),
                            Text(
                              theme['name'] as String,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16 * scale,
                                fontWeight: FontWeight.w400,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                            size: 20 * scale,
                          ),
                      ],
                    ),
                  ),
                );
              });
            }),
            
            SizedBox(height: 20 * scale),
          ],
        ),
      ),
      isDismissible: true,
      enableDrag: true,
    );
  }

  void _showChangePasswordModal(double scale) {
    Get.bottomSheet(
      ChangePasswordModal(scale: scale),
      isDismissible: true,
      enableDrag: true,
      isScrollControlled: true,
    );
  }
}

class ChangePasswordModal extends StatefulWidget {
  final double scale;

  const ChangePasswordModal({super.key, required this.scale});

  @override
  State<ChangePasswordModal> createState() => _ChangePasswordModalState();
}

class _ChangePasswordModalState extends State<ChangePasswordModal> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureOldPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ApiService.changePassword(
        _oldPasswordController.text,
        _newPasswordController.text,
      );

      if (response['success'] == true) {
        Get.back();
        Get.snackbar(
          'Success',
          'Password changed successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.success,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Failed to change password',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          icon: const Icon(Icons.error, color: Colors.white),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.error, color: Colors.white),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = widget.scale;

    return StatefulBuilder(
      builder: (context, setModalState) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height * 0.6,
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20 * scale),
              ),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 12 * scale),
                width: 40 * scale,
                height: 4 * scale,
                decoration: BoxDecoration(
                  color: AppColors.secondaryText,
                  borderRadius: BorderRadius.circular(2 * scale),
                ),
              ),
              
              // Title
              Padding(
                padding: EdgeInsets.all(20 * scale),
                child: Text(
                  'Change Password',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18 * scale,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              
              SizedBox(height: 10 * scale),
              
              // Form
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20 * scale),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Old Password
                      TextFormField(
                        controller: _oldPasswordController,
                        obscureText: _obscureOldPassword,
                        decoration: InputDecoration(
                          labelText: 'Old Password',
                          hintText: 'Enter your current password',
                          prefixIcon: Icon(Icons.lock_outline, color: AppColors.primaryText),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureOldPassword ? Icons.visibility_off : Icons.visibility,
                              color: AppColors.secondaryText,
                            ),
                            onPressed: () {
                              setModalState(() {
                                _obscureOldPassword = !_obscureOldPassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11 * scale),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your old password';
                          }
                          return null;
                        },
                      ),
                      
                      SizedBox(height: 20 * scale),
                      
                      // New Password
                      TextFormField(
                        controller: _newPasswordController,
                        obscureText: _obscureNewPassword,
                        decoration: InputDecoration(
                          labelText: 'New Password',
                          hintText: 'Enter your new password',
                          prefixIcon: Icon(Icons.lock, color: AppColors.primaryText),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
                              color: AppColors.secondaryText,
                            ),
                            onPressed: () {
                              setModalState(() {
                                _obscureNewPassword = !_obscureNewPassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11 * scale),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a new password';
                          }
                          if (value.length < 8) {
                            return 'Password must be at least 8 characters';
                          }
                          return null;
                        },
                      ),
                      
                      SizedBox(height: 20 * scale),
                      
                      // Confirm Password
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          hintText: 'Confirm your new password',
                          prefixIcon: Icon(Icons.lock, color: AppColors.primaryText),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                              color: AppColors.secondaryText,
                            ),
                            onPressed: () {
                              setModalState(() {
                                _obscureConfirmPassword = !_obscureConfirmPassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11 * scale),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != _newPasswordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      
                      SizedBox(height: 30 * scale),
                      
                      // Change Password Button
                      SizedBox(
                        width: double.infinity,
                        height: 50 * scale,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _changePassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11 * scale),
                            ),
                          ),
                          child: _isLoading
                              ? SizedBox(
                                  width: 20 * scale,
                                  height: 20 * scale,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(
                                  'Change Password',
                                  style: TextStyle(
                                    fontFamily: 'BebasNeue',
                                    fontSize: 16 * scale,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                      
                      SizedBox(height: 30 * scale),
                    ],
                  ),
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
