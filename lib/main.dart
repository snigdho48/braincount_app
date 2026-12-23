import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:one_request/one_request.dart';
import 'app/core/config/app_config.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/services/theme_service.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/core/transitions/app_transitions.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize app configuration (OneRequest, etc.)
  AppConfig.initialize();
  // Register Google Fonts licenses
  AppConfig.registerFontLicenses();
  
  await AppConfig.initializeFirebase();

  
  // Initialize theme service
  await AppConfig.initializeTheme();
  
  runApp(const BrainCountApp());
}

/// Register licenses for Google Fonts used in the app


class BrainCountApp extends StatelessWidget {
  const BrainCountApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Get.find<ThemeService>();
    
    return Obx(() => GetMaterialApp(
      title: 'BrainCount',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeService.themeMode,
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash, // Start with custom splash screen
      getPages: AppPages.routes,
      // Shared-axis glide by default; each GetPage sets its own customTransition.
      customTransition: SharedAxisHorizontalTransition(),
      transitionDuration: AppTransitionDurations.sharedAxis,
      builder: OneRequest.initLoading, // Initialize OneRequest loading overlay
    ));
  }
}
