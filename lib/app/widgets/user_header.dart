import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../data/services/storage_service.dart';
import '../data/services/theme_service.dart';
import '../core/theme/app_colors.dart';
import '../data/models/user_model.dart';

/// Reusable User Header Widget
/// Displays user avatar, name, ID, and theme toggle
/// Used across multiple screens (Dashboard, Withdraw, Balance History, etc.)
class UserHeader extends StatefulWidget {
  final double scale;
  final bool showThemeToggle;

  const UserHeader({
    super.key,
    required this.scale,
    this.showThemeToggle = true,
  });

  @override
  State<UserHeader> createState() => _UserHeaderState();
}

class _UserHeaderState extends State<UserHeader> {
  /// Single load per widget instance — avoids re-running [StorageService.getUser]
  /// on every rebuild (which caused repeated work and jank).
  late final Future<UserModel?> _userFuture = StorageService.getUser();

  @override
  Widget build(BuildContext context) {
    final scale = widget.scale;
    return FutureBuilder<UserModel?>(
      future: _userFuture,
      builder: (context, snapshot) {
        final user = snapshot.data;
        // Show name if exists, else show username, else fallback
        final userName = (user?.name != null && user!.name.isNotEmpty) 
            ? user.name 
            : (user?.username != null && user!.username!.isNotEmpty
                ? user.username!
                : 'NAFSIN RAHMAN');
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: 16 * scale,
            vertical: 12 * scale,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // User Info
              Expanded(
                child: Row(
                  children: [
                    // Avatar - Perfect Circle
                    ClipOval(
                      child: Container(
                        width: 40 * scale,
                        height: 40 * scale,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0B8FF), // Fallback background color
                          shape: BoxShape.circle,
                        ),
                        child: user?.photoUrl != null && user!.photoUrl!.isNotEmpty
                            ? (user.photoUrl!.startsWith('data:image')
                                ? Image.memory(
                                    // Base64 image - extract base64 part and decode
                                    base64Decode(user.photoUrl!.split(',')[1]),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      color: const Color(0xFFE0B8FF),
                                      child: Icon(
                                        Icons.person,
                                        size: 24 * scale,
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                                  )
                                : Image.network(
                                    // Network URL (fallback for old data)
                                    user.photoUrl!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      color: const Color(0xFFE0B8FF),
                                      child: Icon(
                                        Icons.person,
                                        size: 24 * scale,
                                        color: AppColors.primaryText,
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
                                    size: 24 * scale,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                              ),
                        ),
                      ),
                    
                    SizedBox(width: 7 * scale),
                    
                    // User Details
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName.toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'BebasNeue',
                              fontSize: 13 * scale,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryText,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Theme Toggle Switch
              if (widget.showThemeToggle)
                Obx(() {
                  final themeService = Get.find<ThemeService>();
                  final isDark = themeService.isDarkMode.value;
                  
                  return GestureDetector(
                    onTap: () => themeService.toggleTheme(),
                    child: SizedBox(
                      width: 60 * scale,
                      height: 32 * scale,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Track (recessed background)
                          Container(
                            width: 56 * scale,
                            height: 24 * scale,
                            decoration: BoxDecoration(
                              color: isDark 
                                  ? const Color(0xFF2A2D3E)
                                  : const Color(0xFFE4E7EC),
                              borderRadius: BorderRadius.circular(12 * scale),
                                   border: Border.all(
                                color: isDark
                                    ? const Color(0xFF5B7CE6)
                                    : const Color(0xFFFF9500),
                                width: 1,
                              ),
                              boxShadow: [
                                // Inner shadow effect (top-left)
                                BoxShadow(
                                  color: isDark
                                      ? const Color.fromARGB(255, 255, 255, 255).withOpacity(0.3)
                                      : Colors.black.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: const Offset(-2, -0),
                                  spreadRadius: -1,
                                ),
                                // Inner shadow effect (bottom-right)
                                BoxShadow(
                                  color: isDark
                                      ? Colors.white.withOpacity(0.05)
                                      : Colors.white.withOpacity(0.7),
                                  blurRadius: 4,
                                  offset: const Offset(2, 2),
                                  spreadRadius: -2,
                                ),
                           
                              ],
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6 * scale),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Sun icon (shown when dark mode is active)
                                  Icon(
                                    Icons.light_mode_outlined,
                                    size: 12 * scale,
                                    color: isDark
                                        ? Colors.grey.shade600
                                        : Colors.transparent,
                                  ),
                                  // Moon icon (shown when light mode is active)
                                  Icon(
                                    Icons.dark_mode_outlined,
                                    size: 12 * scale,
                                    color: !isDark
                                        ? Colors.grey.shade500
                                        : Colors.transparent,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          // Animated Thumb (larger button)
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            left: isDark ? 32 * scale : 0,
                            child: Container(
                              width: 28 * scale,
                              height: 28 * scale,
                              decoration: BoxDecoration(
                                color: isDark 
                                    ? const Color(0xFF5B7CE6)
                                    : const Color(0xFFFF9500),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                  BoxShadow(
                                    color: isDark
                                        ? const Color(0xFF5B7CE6).withOpacity(0.3)
                                        : const Color(0xFFFF9500).withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  transitionBuilder: (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: ScaleTransition(
                                        scale: animation,
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Icon(
                                    isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                                    key: ValueKey<bool>(isDark),
                                    size: 16 * scale,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}


