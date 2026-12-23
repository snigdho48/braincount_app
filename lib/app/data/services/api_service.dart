import 'package:one_request/one_request.dart';
import 'dart:io';
import 'dart:convert';
import '../models/task_model.dart';
import '../models/dashboard_stats_model.dart';
import '../models/balance_model.dart';
import '../models/task_submission_model.dart';
import '../../core/config/app_config.dart';
import 'storage_service.dart';

class ApiService {
  static final OneRequest _request = OneRequest();

  /// Runs an authenticated request. On 401 it refreshes the access token once
  /// (AppConfig.refreshSession) and retries. If refresh is impossible the user is
  /// sent to login. Do NOT use for login/register/google sign-in.
  static Future<R> _authedSend<R>(Future<R> Function() call) async {
    final before = AppConfig.unauthorizedCount;
    final result = await call();
    if (AppConfig.unauthorizedCount == before) return result;

    final refreshed = await AppConfig.refreshSession();
    if (!refreshed) return result;
    return call();
  }


  /// Tells the server to blacklist the refresh token (POST /auth/logout/ {refresh}).
  /// Best effort: never throws, so a network problem can't block logging out.
  static Future<void> logout() async {
    try {
      final refresh = await StorageService.getRefreshToken();
      if (refresh == null || refresh.isEmpty) return;
      await _request
          .send<Map<String, dynamic>>(
            url: '/auth/logout/',
            method: RequestType.POST,
            body: {'refresh': refresh},
            loader: false,
          )
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // Ignore network/server errors; local logout still happens.
    }
  }

  // Auth APIs
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final result = await _request.send<Map<String, dynamic>>(
        url: '/auth/login/',
        method: RequestType.POST,
        body: {'username': email, 'password': password},
        loader: false,
        maxRetries: 2,
        retryDelay: const Duration(seconds: 1),
      );

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Login failed';
          if (error is String && error.isNotEmpty) {
            errorMsg = error;
          } else if (error is SocketException) {
            errorMsg = 'Network error: ${error.toString()}';
          } else {
            errorMsg = error.toString();
            if (errorMsg.isEmpty || errorMsg == 'null') {
              errorMsg = 'Login failed. Please check your credentials.';
            }
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) {
          // Extract user ID from token if available
          String userId = '1';
          try {
            // Try to decode JWT token to get user_id
            final token = data['token'] ?? '';
            if (token.isNotEmpty) {
              final parts = token.split('.');
              if (parts.length == 3) {
                // Decode payload (second part)
                final payload = parts[1];
                // Add padding if needed
                String normalizedPayload = payload;
                switch (payload.length % 4) {
                  case 1:
                    normalizedPayload += '===';
                    break;
                  case 2:
                    normalizedPayload += '==';
                    break;
                  case 3:
                    normalizedPayload += '=';
                    break;
                }
                try {
                  final decoded = Uri.decodeComponent(
                    String.fromCharCodes(
                      List<int>.from(
                        base64.decode(normalizedPayload),
                      ),
                    ),
                  );
                  final jsonData = jsonDecode(decoded);
                  userId = jsonData['user_id']?.toString() ?? 
                          jsonData['id']?.toString() ?? 
                          '1';
                } catch (e) {
                  // If decoding fails, use default
                }
              }
            }
          } catch (e) {
            // If token parsing fails, use default
          }
          
          // Transform backend response to match Flutter app's expected format
          // Use name if exists, otherwise use username as fallback
          final displayName = (data['name'] != null && data['name'].toString().isNotEmpty) 
              ? data['name'] 
              : (data['username'] ?? 'User');
          
          return {
            'success': true,
            'token': data['token'],
            'refresh': data['refresh'],
            'user': {
              'id': userId,
              'name': displayName,
              'username': data['username'], // Store username for fallback
              'email': data['email'] ?? email,
              'user_id': userId,
              'phone': data['phone'],
              'photo_url': data['photo_url'], // Include profile image URL
              'balance': 0.0, // Will be fetched from dashboard
            },
          };
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String? phoneNumber, // Optional phone number
  ) async {
    try {
      final result = await _request.send<Map<String, dynamic>>(
        url: '/auth/app-users/register',
        method: RequestType.POST,
        body: {
          'user': {
            'username': email, // Use email as username
            'password': password,
            'email': email,
            'first_name': name, // Pass name to backend
          },
          'phone_number': phoneNumber ?? '', // Include phone number if provided
          'address': '',
        },
        loader: false,
      );

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Registration failed';
          if (error is String && error.isNotEmpty) {
            errorMsg = error;
          } else {
            errorMsg = error.toString();
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) => {
          'success': true,
          'message': 'Registration successful',
          'data': data,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> verifyOTP(String email, String otp) async {
    // Mock response for demo
    await Future.delayed(const Duration(seconds: 1));
    return {
      'success': true,
      'token': 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
      'user': {
        'id': '1',
        'name': 'NAFSIN RAHMAN',
        'email': email,
        'user_id': '34874',
        'balance': 12000.0,
      },
    };
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    return {'success': true, 'message': 'OTP sent to your email'};
  }

  static Future<Map<String, dynamic>> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    return {'success': true, 'message': 'Password reset successful'};
  }

  static Future<Map<String, dynamic>> changePassword(
    String oldPassword,
    String newPassword,
  ) async {
    try {
      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/auth/users/change-password/',
        method: RequestType.POST,
        body: {
          'old_password': oldPassword,
          'new_password': newPassword,
        },
        loader: true,
        maxRetries: 2,
        retryDelay: const Duration(seconds: 1),
      ));

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Failed to change password';
          if (error is String && error.isNotEmpty) {
            errorMsg = error;
          } else {
            errorMsg = error.toString();
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) => data,
      );
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updateProfile({
    String? phoneNumber,
    String? profileImageBase64,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (phoneNumber != null) {
        body['phone_number'] = phoneNumber;
      }
      if (profileImageBase64 != null) {
        body['profile_image'] = profileImageBase64;
      }

      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/auth/users/update_me/',
        method: RequestType.PATCH,
        body: body,
        loader: true,
        maxRetries: 2,
        retryDelay: const Duration(seconds: 1),
      ));
      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Failed to update profile';
          if (error is String && error.isNotEmpty) {
            errorMsg = error;
          } else {
            errorMsg = error.toString();
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) => data,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Dashboard APIs
  static Future<DashboardStatsModel> getDashboardStats() async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Not authenticated. Please login again.');
      }
      
      // Ensure global headers are updated with current token
      AppConfig.updateAuthHeaders(token);
      
      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/mobile/dashboard/stats/',
        method: RequestType.GET,
        maxRedirects: 5,
        loader: false,
      ));

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Failed to fetch dashboard stats';
          if (error is String) {
            final trimmed = error.trim();
            if (trimmed.isNotEmpty) {
              errorMsg = trimmed;
            }
          } else if (error is SocketException) {
            errorMsg = 'Network error: ${error.toString()}';
          } else {
            final errorStr = error.toString().trim();
            if (errorStr.isNotEmpty && errorStr != 'null') {
              errorMsg = errorStr;
            }
          }
          // Final fallback
          if (errorMsg.trim().isEmpty) {
            errorMsg = 'Unable to connect to server. Please check your connection.';
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) {
          return DashboardStatsModel.fromJson(data);
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // Get Recent Tasks for Dashboard
  static Future<List<TaskModel>> getDashboardRecentTasks() async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Not authenticated. Please login again.');
      }
      
      // Ensure global headers are updated with current token
      AppConfig.updateAuthHeaders(token);
      
      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/mobile/dashboard/recent-tasks/',
        method: RequestType.GET,
        maxRedirects: 5,
        loader: false,
      ));

      return result.fold(
        ifLeft: (error) {
          // Silently return empty list on error
          return <TaskModel>[];
        },
        ifRight: (data) {
          final recentTasks = data['recent_tasks'] as List?;
          if (recentTasks != null) {
            return recentTasks
                .map((task) => TaskModel.fromJson(task as Map<String, dynamic>))
                .toList();
          }
          return <TaskModel>[];
        },
      );
    } catch (e) {
      // Return empty list on error
      return <TaskModel>[];
    }
  }

  // Get Task Details
  static Future<TaskModel> getTaskDetails(String taskId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Not authenticated. Please login again.');
      }
      
      // Ensure global headers are updated with current token
      AppConfig.updateAuthHeaders(token);
      
      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/mobile/tasks/$taskId/details/',
        method: RequestType.GET,
        maxRedirects: 5,
        loader: false,
      ));

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Failed to fetch task details';
          if (error is String) {
            final trimmed = error.trim();
            if (trimmed.isNotEmpty) {
              errorMsg = trimmed;
            }
          } else if (error is SocketException) {
            errorMsg = 'Network error: ${error.toString()}';
          } else {
            final errorStr = error.toString().trim();
            if (errorStr.isNotEmpty && errorStr != 'null') {
              errorMsg = errorStr;
            }
          }
          if (errorMsg.trim().isEmpty) {
            errorMsg = 'Unable to connect to server. Please check your connection.';
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) {
          return TaskModel.fromJson(data);
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getTasks({
    String status = 'all',
    int page = 1,
    int pageSize = 10,
    bool showLoader = true,
  }) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Not authenticated. Please login again.');
      }
      
      // Ensure global headers are updated with current token
      AppConfig.updateAuthHeaders(token);
      
      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/mobile/tasks/list/',
        method: RequestType.GET,
        queryParameters: {
          'status': status,
          'page': page.toString(),
          'page_size': pageSize.toString(),
        },
        maxRedirects: 5,
        loader: showLoader && page == 1, // Only show loader on first page if requested
      ));

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Failed to fetch tasks';
          if (error is String) {
            // Trim and check if not empty
            final trimmed = error.trim();
            if (trimmed.isNotEmpty) {
              errorMsg = trimmed;
            }
          } else if (error is SocketException) {
            errorMsg = 'Network error: ${error.toString()}';
          } else {
            final errorStr = error.toString().trim();
            if (errorStr.isNotEmpty && errorStr != 'null') {
              errorMsg = errorStr;
            }
          }
          // Final fallback
          if (errorMsg.trim().isEmpty) {
            errorMsg = 'Unable to connect to server. Please check your connection.';
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) {
          return data;
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // Accept Task API
  static Future<Map<String, dynamic>> acceptTask(String taskId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Not authenticated. Please login again.');
      }
      
      // Ensure global headers are updated with current token
      AppConfig.updateAuthHeaders(token);
      
      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/mobile/tasks/$taskId/accept/',
        method: RequestType.POST,
        maxRedirects: 5,
        loader: false,
      ));

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Failed to accept task';
          if (error is String && error.isNotEmpty) {
            errorMsg = error;
          } else {
            errorMsg = error.toString();
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) => data,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Reject Task API
  static Future<Map<String, dynamic>> rejectTask(String taskId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Not authenticated. Please login again.');
      }
      
      // Ensure global headers are updated with current token
      AppConfig.updateAuthHeaders(token);
      
      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/mobile/tasks/$taskId/reject/',
        method: RequestType.POST,
        maxRedirects: 5,
        loader: false,
      ));

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Failed to reject task';
          if (error is String && error.isNotEmpty) {
            errorMsg = error;
          } else {
            errorMsg = error.toString();
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) => data,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Task Submission API
  static Future<Map<String, dynamic>> submitTask(
    TaskSubmissionModel submission,
  ) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Not authenticated. Please login again.');
      }
      
      // Map images to backend format
      // The Flutter app has images in a list, but we need to map them by position
      // Assumes: images[0]=front, images[1]=left, images[2]=right, images[3]=close
      Map<String, String?> imageMap = {
        'front_image': null,
        'left_image': null,
        'right_image': null,
        'close_image': null,
      };

      // Map images based on position (assuming order: front, left, right, close)
      for (int i = 0; i < submission.images.length && i < 4; i++) {
        String? imageKey;
        switch (submission.images[i].slot ?? i) {
          case 0:
            imageKey = 'front_image';
            break;
          case 1:
            imageKey = 'left_image';
            break;
          case 2:
            imageKey = 'right_image';
            break;
          case 3:
            imageKey = 'close_image';
            break;
        }
        if (imageKey != null) {
          imageMap[imageKey] = submission.images[i].base64Data;
        }
      }

      // Ensure global headers are updated with current token
      AppConfig.updateAuthHeaders(token);

      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/mobile/task-submission/${submission.taskId}/submit/',
        method: RequestType.POST,
        body: {
          'notes': submission.notes ?? '',
          ...imageMap,
          // Status fields (4 different parts)
          if (submission.colourStatus != null) 'colour_status': submission.colourStatus,
          if (submission.structureStatus != null) 'structure_status': submission.structureStatus,
          if (submission.mediumStatus != null) 'medium_status': submission.mediumStatus,
          if (submission.communicationStatus != null) 'communication_status': submission.communicationStatus,
          // GPS position: required by the server's location check.
          // Rounded to 8 decimals to fit the server's DecimalField.
          if (submission.latitude != null) 'latitude': double.parse(submission.latitude!.toStringAsFixed(8)),
          if (submission.longitude != null) 'longitude': double.parse(submission.longitude!.toStringAsFixed(8)),
        },
        maxRedirects: 5,
        loader: false,
      ));

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Failed to submit task';
          if (error is String && error.isNotEmpty) {
            errorMsg = error;
          } else {
            errorMsg = error.toString();
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) => data,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Balance APIs
  static Future<Map<String, dynamic>> getBalanceHistory() async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Not authenticated. Please login again.');
      }
      
      // Ensure global headers are updated with current token
      AppConfig.updateAuthHeaders(token);
      
      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/mobile/balance/history/',
        method: RequestType.GET,
        maxRedirects: 5,
        loader: false,
      ));

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Failed to fetch balance history';
          if (error is String && error.isNotEmpty) {
            errorMsg = error;
          } else {
            errorMsg = error.toString();
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) {
          final pendingBalance = (data['pending_balance'] ?? 0.0).toDouble();
          final pendingWithdrawalAmount = (data['pending_withdrawal_amount'] ?? 0.0).toDouble();
          
          return {
            'pending_balance': pendingBalance,
            'pending_withdrawal_amount': pendingWithdrawalAmount,
          };
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // Withdrawal History API
  static Future<Map<String, dynamic>> getWithdrawalHistory({int page = 1, int pageSize = 20}) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Not authenticated. Please login again.');
      }
      
      AppConfig.updateAuthHeaders(token);
      
      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/mobile/balance/withdrawal-history/?page=$page&page_size=$pageSize',
        method: RequestType.GET,
        maxRedirects: 5,
        loader: false,
      ));

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Failed to fetch withdrawal history';
          if (error is String && error.isNotEmpty) {
            errorMsg = error;
          } else {
            errorMsg = error.toString();
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) {
          final withdrawals = data['withdrawals'] as List?;
          final pendingAmount = (data['pending_amount'] ?? 0.0).toDouble();
          return {
            'withdrawals': withdrawals ?? <dynamic>[],
            'pending_amount': pendingAmount,
            'count': data['count'] ?? withdrawals?.length ?? 0,
            'next': data['next'],
            'previous': data['previous'],
            'page': data['page'] ?? page,
            'page_size': data['page_size'] ?? pageSize,
            'total_pages': data['total_pages'] ?? 1,
          };
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  // Withdraw API
  static Future<Map<String, dynamic>> withdrawRequest(
    double amount,
    String method,
    Map<String, dynamic> details,
  ) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Not authenticated. Please login again.');
      }
      
      // Map method to backend format
      String paymentMethod;
      switch (method) {
        case 'bank':
          paymentMethod = 'bank_transfer';
          break;
        case 'bkash':
        case 'nagad':
        case 'rocket':
          paymentMethod = 'mobile_banking';
          break;
        default:
          paymentMethod = 'other';
      }

      // Ensure global headers are updated with current token
      AppConfig.updateAuthHeaders(token);

      final result = await _authedSend(() => _request.send<Map<String, dynamic>>(
        url: '/mobile/withdraw/request/',
        method: RequestType.POST,
        body: {
          'amount': amount,
          'payment_method': paymentMethod,
          'account_details': details.toString(),
          'notes': details.toString(), // Can be customized
        },
        maxRedirects: 5,
        loader: false,
      ));

      return result.fold(
        ifLeft: (error) {
          String errorMsg = 'Failed to submit withdrawal request';
          if (error is String && error.isNotEmpty) {
            errorMsg = error;
          } else {
            errorMsg = error.toString();
          }
          throw Exception(errorMsg);
        },
        ifRight: (data) => data,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Google Sign In
static Future<Map<String, dynamic>> googleSignIn(String googleToken) async {
    try {
      print('[GoogleSignIn] Sending token length: ${googleToken.length}');

      final response = await _request.send<Map<String, dynamic>>(
        url: '/auth/google-signin/',
        method: RequestType.POST,
        body: {'id_token': googleToken},
        loader: false,
        maxRetries: 2,
        retryDelay: const Duration(seconds: 1),
      );

      return response.fold(
        ifLeft: (error) {
          print('[GoogleSignIn] API ERROR: $error');
          final errorMsg =
              error is String && error.isNotEmpty ? error : error.toString();
          throw Exception(errorMsg);
        },
        ifRight: (data) {
          print('[GoogleSignIn] Response: $data');

          // Get backend user_id
          String userId = data['user_id']?.toString() ?? '';

          // If backend does NOT give user_id → extract from JWT token
          if (userId.isEmpty) {
            final jwt = data['token'];
            if (jwt != null && jwt is String && jwt.contains('.')) {
              try {
                final payload = jwt.split('.')[1];

                /// Normalize padding for correct base64 decoding
                String normalized = payload.padRight(
                  payload.length + (4 - payload.length % 4) % 4,
                  '=',
                );

                final decodedBytes = base64Url.decode(normalized);
                final decodedJson = jsonDecode(utf8.decode(decodedBytes));

                userId = decodedJson['user_id']?.toString() ??
                    decodedJson['id']?.toString() ??
                    '';
              } catch (e) {
                print('[GoogleSignIn] JWT decode error: $e');
              }
            }
          }

          // If STILL empty → fallback
          if (userId.isEmpty) userId = '1';

          // Use name if exists, otherwise use username as fallback
          final displayName = (data['name'] != null && data['name'].toString().isNotEmpty) 
              ? data['name'] 
              : (data['username'] ?? 'User');
          
          return {
            'success': true,
            'token': data['token'],
            'refresh': data['refresh'],
            'user': {
              'id': userId,
              'user_id': userId,
              'name': displayName,
              'username': data['username'], // Store username for fallback
              'email': data['email'] ?? '',
              'phone': data['phone'] ?? '',
              'photo_url': data['photo_url'], // Include profile image URL
              'balance': data['balance'] ?? 0.0,
            },
          };
        },
      );
    } catch (e) {
      print('[GoogleSignIn] Exception: $e');
      rethrow;
    }
  }

}

