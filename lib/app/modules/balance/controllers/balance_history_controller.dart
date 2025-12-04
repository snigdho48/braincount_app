import 'package:get/get.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/balance_model.dart';
import '../../../data/services/api_service.dart';
import '../../../data/services/storage_service.dart';
import '../../../routes/app_routes.dart';

class BalanceHistoryController extends GetxController {
  final transactions = <TransactionModel>[].obs;
  final withdrawalTransactions = <TransactionModel>[].obs;  // Separate list for withdrawals only
  final isLoading = false.obs;
  
  // User info
  final userName = ''.obs;
  final userId = ''.obs;
  
  // Stats
  final totalWithdrawn = 0.0.obs;
  final pendingTasks = 0.obs;
  final rejectedTasks = 0.obs;
  final completedTasks = 0.obs;
  final pendingAmount = 0.0.obs;  // Sum of withdrawal requests not yet paid
  final availableBalance = 0.0.obs;  // Available balance (total approved - total withdrawn)
  
  // Pagination for withdrawal history
  int withdrawalCurrentPage = 1;
  final int withdrawalPageSize = 20;
  bool hasMoreWithdrawalPages = true;
  int withdrawalTotalPages = 1;
  final isLoadingMoreWithdrawals = false.obs;
  
  // Collapsible sections
  final isHistoryExpanded = true.obs;
  final isWithdrawHistoryExpanded = true.obs;
  
  void toggleHistory() {
    isHistoryExpanded.value = !isHistoryExpanded.value;
  }
  
  void toggleWithdrawHistory() {
    isWithdrawHistoryExpanded.value = !isWithdrawHistoryExpanded.value;
  }

  @override
  void onInit() {
    super.onInit();
    loadUserData();
    loadHistory();
    loadStats();
  }

  Future<void> loadUserData() async {
    final user = await StorageService.getUser();
    if (user != null) {
      userName.value = user.name;
      userId.value = user.id.toString();
    }
  }

  Future<void> loadHistory() async {
    try {
      isLoading.value = true;
      
      final response = await ApiService.getBalanceHistory();
      final pendingBalanceFromApi = (response['pending_balance'] ?? 0.0) as double;
      
      // Store available balance (what user can still withdraw)
      availableBalance.value = pendingBalanceFromApi;
      
      // Load withdrawals separately from dedicated endpoint (backend-only withdrawals, no earnings)
      // This will also update pendingAmount to the correct value (only counts 'pending' status)
      await loadWithdrawalHistory();
      
      // Note: 
      // - availableBalance = total approved - total withdrawn (what you can withdraw)
      // - pendingAmount = sum of withdrawal requests with status 'pending' only (what's waiting to be paid)
      
      // Calculate total withdrawn from withdrawal transactions
      totalWithdrawn.value = withdrawalTransactions.fold(0.0, (sum, t) => sum + t.amount);
    } catch (e) {
      // Show error but don't crash
      transactions.value = [];
      withdrawalTransactions.value = [];
      Get.snackbar(
        'Error',
        'Failed to load balance history',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadWithdrawalHistory({bool loadMore = false}) async {
    try {
      if (loadMore) {
        if (!hasMoreWithdrawalPages || isLoadingMoreWithdrawals.value) return;
        isLoadingMoreWithdrawals.value = true;
        withdrawalCurrentPage++;
      } else {
        withdrawalCurrentPage = 1;
        withdrawalTransactions.value = [];
        hasMoreWithdrawalPages = true;
      }
      
      // Load withdrawals from dedicated endpoint that returns ONLY withdrawals (no earnings)
      final response = await ApiService.getWithdrawalHistory(
        page: withdrawalCurrentPage,
        pageSize: withdrawalPageSize,
      );
      final withdrawalsList = response['withdrawals'] as List;
      final pendingAmountFromApi = (response['pending_amount'] ?? 0.0) as double;
      
      // Convert to TransactionModel and filter to ensure only withdrawals are included
      final newWithdrawals = withdrawalsList
          .where((withdrawalData) {
            // Double-check: ensure type is 'withdrawal' (should already be from backend)
            final data = withdrawalData as Map<String, dynamic>;
            return data['type'] == 'withdrawal';
          })
          .toList()
          .asMap()
          .entries
          .map((entry) {
            final index = (withdrawalCurrentPage - 1) * withdrawalPageSize + entry.key + 1;
            final withdrawalData = entry.value as Map<String, dynamic>;
            final balanceModel = BalanceModel.fromJson(withdrawalData);
            return TransactionModel(
              id: index,
              title: balanceModel.description.isNotEmpty
                  ? balanceModel.description
                  : 'Withdrawal Request',
              amount: balanceModel.amount,
              date: balanceModel.date,
              status: balanceModel.status,
              type: balanceModel.type,
            );
          }).toList();
      
      if (loadMore) {
        withdrawalTransactions.addAll(newWithdrawals);
      } else {
        withdrawalTransactions.value = newWithdrawals;
      }
      
      // Update pagination info
      withdrawalTotalPages = response['total_pages'] ?? 1;
      hasMoreWithdrawalPages = response['next'] != null;
      
      // Update pending amount from withdrawal history endpoint (only counts 'pending' status)
      pendingAmount.value = pendingAmountFromApi;
    } catch (e) {
      // If withdrawal history fails, just set empty list
      if (!loadMore) {
        withdrawalTransactions.value = [];
      }
      if (loadMore) {
        withdrawalCurrentPage--; // Revert page increment on error
      }
    } finally {
      if (loadMore) {
        isLoadingMoreWithdrawals.value = false;
      }
    }
  }
  
  Future<void> loadMoreWithdrawalHistory() async {
    await loadWithdrawalHistory(loadMore: true);
  }

  Future<void> loadStats() async {
    try {
      // Get stats from dashboard API
      final stats = await ApiService.getDashboardStats();
      completedTasks.value = stats.taskCompleted;
      pendingTasks.value = stats.taskPending;
      rejectedTasks.value = stats.taskRejected;
      
      // Total withdrawn is already calculated in loadHistory() from withdrawalTransactions
      // No need to recalculate here
      
      // Pending amount is already set from loadHistory() using API response
      // Dashboard balance already represents pending balance (approved - withdrawn)
      final user = await StorageService.getUser();
      if (user != null && pendingAmount.value == 0.0) {
        // Fallback to user balance if pending balance not yet loaded from history
        pendingAmount.value = user.balance;
      }
    } catch (e) {
      // Error handled silently - keep existing values
    }
  }

  Future<void> refreshTransactions() async {
    await loadHistory();
    await loadStats();
  }

  void goToWithdrawRequest() {
    Get.toNamed(AppRoutes.withdraw);
  }
}


