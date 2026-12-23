import 'dart:async';
import 'dart:convert';

import 'package:braincount/app/data/services/theme_service.dart';
import 'package:braincount/app/widgets/brain_loader.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:one_request/one_request.dart';
import '../../data/services/storage_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:braincount/firebase_options.dart';
import '../../routes/app_routes.dart';


class AppConfig {
  static void initialize() {
    _configureOneRequest();
    _initializeAuthHeaders();
  }
  static Future<void> initializeFirebase() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  static Future<void> _initializeAuthHeaders() async {
    final token = await StorageService.getToken();
    if (token != null) {
      updateAuthHeaders(token);
    }
  }

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.braincount.net/api',
  );

  static Completer<bool>? _refreshCompleter;

  /// Workers must be within this distance (meters) of the billboard to submit a task.
  /// Keep in sync with TASK_SUBMISSION_MAX_DISTANCE_METERS on the server (the server is the real check).
  static const double taskSubmissionRadiusMeters = 100.0;

  /// Incremented by the OneRequest error handler on every 401.
  /// ApiService compares it before/after a request to know it should refresh + retry.
  static int _unauthorizedCount = 0;
  static int get unauthorizedCount => _unauthorizedCount;

  static Future<void> _forceLogout() async {
    await StorageService.clearAll();
    Get.offAllNamed(AppRoutes.login);
  }

  static void updateAuthHeaders(String token) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };

    if (baseUrl.contains('ngrok')) {
      headers['ngrok-skip-browser-warning'] = 'true';
    }
    
    // Get current overlay settings to preserve them
    final overlaySettings = OneRequest.getOverlaySettings();
    
    OneRequest.configure(
      baseUrl: baseUrl,
      headers: headers,
      enableLogger: overlaySettings['logger'] ?? true, // Preserve logger setting
      enableLoader: true,
      enableErrorOverlay: overlaySettings['errorOverlay'],
      enableSuccessOverlay: overlaySettings['successOverlay'],
    );
  }

  /// Refresh access token once for parallel 401s. Returns true if refreshed.
  /// Only call this for authenticated requests (see ApiService._authedSend):
  /// if there is no refresh token or the server rejects it, the user is sent to login.
  static Future<bool> refreshSession() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }
    _refreshCompleter = Completer<bool>();
    try {
      final refresh = await StorageService.getRefreshToken();
      if (refresh == null || refresh.isEmpty) {
        // e.g. logged in on an old app build that never stored a refresh token
        await _forceLogout();
        _refreshCompleter!.complete(false);
        return false;
      }
      final uri = Uri.parse('$baseUrl/auth/token/refresh/');
      final resp = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (baseUrl.contains('ngrok')) 'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({'refresh': refresh}),
      );
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final newToken = (data['token'] ?? data['access'])?.toString();
        final newRefresh = data['refresh']?.toString();
        if (newToken == null || newToken.isEmpty) {
          _refreshCompleter!.complete(false);
          return false;
        }
        await StorageService.saveToken(newToken);
        if (newRefresh != null && newRefresh.isNotEmpty) {
          await StorageService.saveRefreshToken(newRefresh);
        }
        updateAuthHeaders(newToken);
        _refreshCompleter!.complete(true);
        return true;
      }
      await _forceLogout();
      _refreshCompleter!.complete(false);
      return false;
    } catch (_) {
      // Network error while refreshing: keep the session, the next request can try again.
      _refreshCompleter!.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }
  
  /// Enable or disable global overlays
  /// Use this to control loading, error, and success overlays globally
  static void setOverlaySettings({
    bool? enableLoader,
    bool? enableErrorOverlay,
    bool? enableSuccessOverlay,
  }) {
    OneRequest.setOverlaySettings(
      enableLoader: enableLoader,
      enableErrorOverlay: enableErrorOverlay,
      enableSuccessOverlay: enableSuccessOverlay,
    );
  }
  
  /// Get current overlay settings
  static Map<String, bool> getOverlaySettings() {
    return OneRequest.getOverlaySettings();
  }
static Future<void> initializeTheme() async {
    // Initialize theme service
  final themeService = ThemeService();
  themeService.onInit();
  await themeService.loadTheme();
  Get.put(themeService);
}
  /// Register licenses for ALL fonts - CRITICAL for Play Store approval
  /// All fonts now have proper open-source licenses
  static void registerFontLicenses() {
    LicenseRegistry.addLicense(() async* {
      // 1. BebasNeue (Google Fonts - OFL license)
      try {
        final String bebasNeueLicense =
            await rootBundle.loadString('assets/fonts/OFL_BebasNeue.txt');
        yield LicenseEntryWithLineBreaks(['BebasNeue'], bebasNeueLicense);
      } catch (_) {
        // License file not found
      }

      // 2. Poppins (Google Fonts - OFL license)
      try {
        final String poppinsLicense =
            await rootBundle.loadString('assets/fonts/OFL_Poppins.txt');
        yield LicenseEntryWithLineBreaks(['Poppins'], poppinsLicense);
      } catch (_) {}

      // 3. Inter (Google Fonts - OFL license)
      try {
        final String interLicense =
            await rootBundle.loadString('assets/fonts/OFL_Inter.txt');
        yield LicenseEntryWithLineBreaks(['Inter'], interLicense);
      } catch (_) {}

      // 4. Satoshi (Fontshare - FFL license)
      try {
        final String satoshiLicense =
            await rootBundle.loadString('assets/fonts/OFL_Satoshi.txt');
        yield LicenseEntryWithLineBreaks(['Satoshi'], satoshiLicense);
      } catch (_) {}
    });
  }
  static void _configureOneRequest() {
    // Configure loading UI with BrainCount theme
    // Use custom builder to include status text inside BrainLoaderIndicator
    LoadingStuff.setCustomBuilders(
      loadingBuilder: (context, status) => BrainLoaderIndicator(
        message: status, // Include status text inside the widget
      ),
    );
    
    OneRequest.loadingconfig(
      backgroundColor: Colors.transparent, // Transparent background - no colored box
      indicator: const BrainLoaderIndicator(), // Fallback if customBuilder not used
      indicatorColor: Colors.transparent,
      progressColor: Colors.transparent,
      textColor: Colors.transparent, // Hide status text by making it transparent
      radius: 0.0, // No rounded corners
      fontSize: 0.1, // Hide font size (must be > 0)
      indicatorSize: 100.0, // Match your BrainLoader size
      contentPadding: EdgeInsets.zero, // No padding around indicator
      maskType: EasyLoadingMaskType.black, // Black overlay background
      maskColor: Colors.transparent, // Semi-transparent overlay
      success: const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 32),
      error: const Icon(Icons.error, color: Color(0xFFEF4444), size: 32),
      info: const Icon(Icons.info, color: Color(0xFF3B82F6), size: 32),
    );
    
    // Additional EasyLoading configuration to ensure status text is hidden
    // and background is fully transparent
    EasyLoading.instance
      ..textPadding = EdgeInsets.zero // Remove text padding
      ..textStyle = const TextStyle(fontSize: 0.1, height: 0.01); // Hide text by making it 0 size

    // Set global base URL and initial headers (without auth token)
    // Auth token will be added via updateAuthHeaders() after login
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (baseUrl.contains('ngrok')) {
      headers['ngrok-skip-browser-warning'] = 'true';
    }

    OneRequest.configure(
      baseUrl: baseUrl,
      headers: headers,
      // Global overlay settings - set to false to disable overlays globally
      enableLoader: true, // Set to false to disable loading overlay globally
      enableErrorOverlay: false, // Set to false to disable error overlay globally
      enableSuccessOverlay: false, // Set to false to disable success overlay globally
      enableErrorLogger: kDebugMode, // Enable error logging only in debug mode
      enableResponseLogger: kDebugMode, // Enable response logging only in debug mode (reduces log clutter)
      // Keep 2.2.1 error text: no sanitizing/collapsing and no 220-char truncation.
      sanitizeErrorMessages: false,
      maxErrorMessageLength: 1 << 30,
    );
    
    // Verify logger is enabled (for debugging)
    if (OneRequest.isLoggerEnabled()) {
      final errorEnabled = OneRequest.isErrorLoggerEnabled();
      final responseEnabled = OneRequest.isResponseLoggerEnabled();
      print('✅ OneRequest logger is ENABLED');
      print('   - Error Logger: ${errorEnabled ? "✅ Enabled" : "❌ Disabled"}');
      print('   - Response Logger: ${responseEnabled ? "✅ Enabled" : "❌ Disabled"}');
      print('   - Request Logger: ✅ Auto-enabled (shows when any logger is enabled)');
    } else {
      print('❌ OneRequest logger is DISABLED - No API logs will be shown');
    }

    // Set custom error handler to extract meaningful error messages
    OneRequest.setErrorHandler(
      handler: (body, status, url) {
        // Try to extract error message from response body
        String errorMsg = 'Network error occurred';
        
        // Handle Map response body (OneRequest passes body as Map)
        final bodyMap = body as Map<String, dynamic>?;
        if (bodyMap != null) {
          // Try to get error message from common fields
          final errorValue = bodyMap['error'];
          final messageValue = bodyMap['message'];
          final detailValue = bodyMap['detail'];
          
          // Handle different types of error values
          if (errorValue != null) {
            if (errorValue is String && errorValue.trim().isNotEmpty) {
              errorMsg = errorValue.trim();
            } else if (errorValue is Map) {
              // If error is a map, try to get message from it
              final mapMsg = (errorValue['message'] ?? errorValue.toString()).toString().trim();
              if (mapMsg.isNotEmpty) {
                errorMsg = mapMsg;
              }
            } else {
              final strMsg = errorValue.toString().trim();
              if (strMsg.isNotEmpty) {
                errorMsg = strMsg;
              }
            }
          } else if (messageValue != null) {
            final msg = messageValue.toString().trim();
            if (msg.isNotEmpty) {
              errorMsg = msg;
            }
          } else if (detailValue != null) {
            final detail = detailValue.toString().trim();
            if (detail.isNotEmpty) {
              errorMsg = detail;
            }
          }
        }
        
        // If we still don't have a valid error message, use status-based defaults
        if (status == 401) {
          // ApiService._authedSend sees this, refreshes once and retries the request.
          _unauthorizedCount++;
        }

        if (errorMsg.trim().isEmpty || errorMsg == 'Network error occurred') {
          if (status == 401) {
            errorMsg = 'Authentication failed. Please login again.';
          } else if (status == 403) {
            errorMsg = 'You do not have permission to access this resource.';
          } else if (status == 404) {
            errorMsg = 'Resource not found.';
          } else if (status == 500) {
            errorMsg = 'Server error. Please try again later.';
          } else if (status != null) {
            errorMsg = 'Request failed with status $status';
          } else {
            errorMsg = 'Network error occurred. Please check your connection.';
          }
        }
        
        // Final safety check - never return empty string
        if (errorMsg.trim().isEmpty) {
          errorMsg = 'An error occurred. Please try again.';
        }
        
        return errorMsg;
      },
      logger: (error, stack) {
        // Error logging disabled for production
      },
    );
  }
}

