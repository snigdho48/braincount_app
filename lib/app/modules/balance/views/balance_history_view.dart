import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/balance_history_controller.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/theme/app_colors.dart';

class BalanceHistoryView extends GetView<BalanceHistoryController> {
  const BalanceHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scaleWidth(393.0);
    final screenWidth = Get.width;

    return Scaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 60),  // Above nav bar
        child: _buildRequestButton(scale),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      body: Obx(() => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Column(
          children: [
            Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Section with Background
                
                Container(
                  width: screenWidth,
                  height: 350 * scale,
                  padding: EdgeInsets.only(top: Get.mediaQuery.padding.top),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(25 * scale),
                    border: Border.all(
                      color: AppColors.border.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Background Container
                 
                      
                      // Content in top section (centered)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(height: 10 * scale),
                            // Balance History Title
                            Column(
                              children: [
                                Text(
                                  'Balance History',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'BebasNeue',
                                    fontSize: 20 * scale,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                Text(
                                  'Total withdrawal amount',
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 16 * scale,
                                    color: AppColors.secondaryText,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                        
                        SizedBox(height: 9 * scale),
                        
                        // 3D Coin
                        Image.asset(
                          'assets/figma_exports/f95735da83252e978fe0c91533b59558cce94027.png',
                          width: 113 * scale,
                          height: 113 * scale,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.account_balance_wallet,
                            size: 80 * scale,
                            color: Colors.amber,
                          ),
                        ),
                        
                        SizedBox(height: 15 * scale),
                        
                        // Balance Amount
                        Obx(() => RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: controller.availableBalance.value.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},'),
                                style: TextStyle(
                                  fontFamily: 'BebasNeue',
                                  fontSize: 48 * scale,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFFFBB27),
                                ),
                              ),
                              TextSpan(
                                text: ' BDT',
                                style: TextStyle(
                                  fontFamily: 'BebasNeue',
                                  fontSize: 48 * scale,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        )),
                          ],
                        ),
                      ),
                      
                      // Back Button (positioned absolutely in top section)
                      Positioned(
                        left: 16 * scale,
                        top: 16 * scale,
                        child: GestureDetector(
                          onTap: () => Get.back(),
                          child: Container(
                            padding: EdgeInsets.all(8 * scale),
                            child: Icon(
                              Icons.arrow_back_ios,
                              size: 20 * scale,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: 20 * scale),
                
                // History Label
           ],
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  );
                }
                
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      // Stats Section (Always visible)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16 * scale),
                        child: _buildStatsSection(scale),
                      ),

                      SizedBox(height: 30 * scale),

                        // Withdraw History Section (Collapsible)
                        _buildCollapsibleSection(
                          title: 'Withdraw History:',
                          isExpanded: controller.isWithdrawHistoryExpanded,
                          onToggle: controller.toggleWithdrawHistory,
                          scale: scale,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16 * scale),
                            child: Column(
                              children: [
                                _buildWithdrawHistoryList(scale),
                                // Loading more indicator for withdrawals
                                if (controller.isLoadingMoreWithdrawals.value)
                                  Padding(
                                    padding: EdgeInsets.symmetric(vertical: 20 * scale),
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),


                        SizedBox(height: 100 * scale + MediaQuery.of(context).padding.bottom),  // Bottom nav + device nav
                      ],
                    ),
                );
              }),
            )
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildStatsSection(double scale) {
    return SizedBox(
      width: 360 * scale,
      child: Column(
        children: [
          _buildStatCard(
            'Pending Task:',
            controller.pendingTasks.value.toString().padLeft(2, '0'),
            'assets/figma_exports/aef459389e4d924042d590b4feb4814a7e12b0dc.png',
            scale,
            isFirst: true,
          ),
          SizedBox(height: 3 * scale),
          _buildStatCard(
            'Rejected Task:',
            controller.rejectedTasks.value.toString().padLeft(2, '0'),
            'assets/figma_exports/1675285846cd7b5e8d301751b7fad513321145d8.png',
            scale,
          ),
          SizedBox(height: 3 * scale),
          _buildStatCard(
            'Task Completed:',
            controller.completedTasks.value.toString().padLeft(2, '0'),
            'assets/figma_exports/a29cb327491524ea2c54f667bc26f5de70644a1e.png',
            scale,
          ),
          SizedBox(height: 3 * scale),
          _buildStatCard(
            'Pending Amount:',
            '${controller.pendingAmount.value.toStringAsFixed(0)} BDT',
            'assets/figma_exports/ced8213fa5d46c747c4716e117d8a33b5e7cb0a3.png',
            scale,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, String iconPath, double scale, {bool isFirst = false, bool isLast = false}) {
    return Container(
      height: 67 * scale,
      padding: EdgeInsets.symmetric(horizontal: 21 * scale),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        border: Border.all(
          color: AppColors.border.withOpacity(0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.only(
          topLeft: isFirst ? Radius.circular(11 * scale) : Radius.zero,
          topRight: isFirst ? Radius.circular(11 * scale) : Radius.zero,
          bottomLeft: isLast ? Radius.circular(11 * scale) : Radius.zero,
          bottomRight: isLast ? Radius.circular(11 * scale) : Radius.zero,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Image.asset(
            iconPath,
            width: label == 'Pending Task:' ? 22 * scale : 24 * scale,
            height: label == 'Pending Task:' ? 22 * scale : 24 * scale,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.info_outline,
              size: 20 * scale,
              color: AppColors.primaryText,
            ),
          ),
          SizedBox(width: 18 * scale),
          // Label
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16 * scale,
              color: AppColors.primaryText,
              letterSpacing: 0.32 * scale,
              height: 1.25,
            ),
          ),
          const Spacer(),
          // Value
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16 * scale,
              color: AppColors.secondaryText,
              letterSpacing: 0.32 * scale,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawHistoryList(double scale) {
    return Obx(() {
      // Use withdrawal transactions from controller (loaded from backend-only endpoint)
      final withdrawals = controller.withdrawalTransactions;
      
      if (withdrawals.isEmpty) {
        return SizedBox(
          width: 360 * scale,
          height: 186 * scale,
          child: Center(
            child: Text(
              'No withdrawal history found.',
              style: TextStyle(
                fontSize: 14 * scale,
                color: AppColors.secondaryText,
              ),
            ),
          ),
        );
      }
      
      return NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          if (scrollInfo is ScrollEndNotification) {
            final metrics = scrollInfo.metrics;
            // Load more when user scrolls near the bottom (within 100 pixels)
            if (!controller.isLoadingMoreWithdrawals.value &&
                controller.hasMoreWithdrawalPages &&
                metrics.pixels >= metrics.maxScrollExtent - 100) {
              // User scrolled near bottom, load more withdrawals
              controller.loadMoreWithdrawalHistory();
            }
          }
          return false;
        },
        child: SizedBox(
          width: 360 * scale,
          child: Column(
            children: List.generate(
              withdrawals.length,
              (index) {
                final transaction = withdrawals[index];
                final isFirst = index == 0;
                final isLast = index == withdrawals.length - 1;
                
                return Column(
                  children: [
                    if (index > 0) SizedBox(height: 3 * scale),
                    _buildTransactionCard(transaction, index, scale, isFirst: isFirst, isLast: isLast),
                  ],
                );
              },
            ),
          ),
        ),
      );
    });
  }

  Widget _buildTransactionCard(dynamic transaction, int index, double scale, {bool isFirst = false, bool isLast = false}) {
    return Container(
      height: 62 * scale,
      width: 360 * scale,
      padding: EdgeInsets.symmetric(horizontal: 17 * scale, vertical: 9 * scale),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        border: Border.all(
          color: AppColors.border.withOpacity(0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.only(
          topLeft: isFirst ? Radius.circular(11 * scale) : Radius.zero,
          topRight: isFirst ? Radius.circular(11 * scale) : Radius.zero,
          bottomLeft: isLast ? Radius.circular(11 * scale) : Radius.zero,
          bottomRight: isLast ? Radius.circular(11 * scale) : Radius.zero,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 306 * scale,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${index + 1}. ${transaction.title}',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16 * scale,
                      color: AppColors.primaryText,
                      letterSpacing: 0.32 * scale,
                      height: 1.25,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                SizedBox(width: 8 * scale), // Add spacing between title and amount
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: transaction.amount.toStringAsFixed(0),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          fontSize: 16 * scale,
                          color: AppColors.primaryText,
                        ),
                      ),
                      TextSpan(
                        text: ' BDT',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16 * scale,
                          color: AppColors.secondaryText,
                          letterSpacing: 0.32 * scale,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 3 * scale),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Date: ${transaction.date.day.toString().padLeft(2, '0')}/${transaction.date.month.toString().padLeft(2, '0')}/${transaction.date.year.toString().substring(2, 4)}',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w300,
                  fontSize: 8 * scale,
                  color: AppColors.secondaryText.withOpacity(0.7),
                  letterSpacing: 0.16 * scale,
                  height: 1.25,
                ),
              ),
              // Show status for withdrawal transactions
              if (transaction.type == 'withdrawal')
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 2 * scale),
                  decoration: BoxDecoration(
                    color: transaction.status == 'paid'
                        ? Colors.green.withOpacity(0.2)
                        : transaction.status == 'rejected'
                            ? Colors.red.withOpacity(0.2)
                            : Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4 * scale),
                  ),
                  child: Text(
                    transaction.status.toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 8 * scale,
                      color: transaction.status == 'paid'
                          ? Colors.green
                          : transaction.status == 'rejected'
                              ? Colors.red
                              : Colors.orange,
                      letterSpacing: 0.16 * scale,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRequestButton(double scale) {
    return GestureDetector(
      onTap: controller.goToWithdrawRequest,
      child: Container(
        width: 216 * scale,
        height: 45 * scale,
        padding: EdgeInsets.symmetric(horizontal: 21 * scale, vertical: 8 * scale),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22 * scale),
          gradient: const RadialGradient(
            center: Alignment(-0.126, -2.234),
            radius: 1.5,
            colors: [
              Color(0xEB58A3D8), // rgba(88,163,216,0.92)
              Color(0xE78C98EC), // rgba(140,152,236,0.905)
              Color(0xE3C08EFF), // rgba(192,142,255,0.89)
            ],
            stops: [0.242, 0.545, 0.849],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Request Withdraw',
              style: TextStyle(
                fontFamily: 'BebasNeue',
                fontSize: 16 * scale,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.32 * scale,
                height: 1.25,
              ),
            ),
            SizedBox(width: 10 * scale),
            Transform.rotate(
              angle: 268.584 * 3.14159 / 180,
              child: Icon(
                Icons.arrow_forward,
                size: 11 * scale,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollapsibleSection({
    required String title,
    required RxBool isExpanded,
    required VoidCallback onToggle,
    required double scale,
    required Widget child,
  }) {
    return Obx(() => Column(
      children: [
        // Header with title and expand/collapse icon
        GestureDetector(
          onTap: onToggle,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16 * scale, vertical: 12 * scale),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Satoshi',
                    fontWeight: FontWeight.w500,
                    fontSize: 13 * scale,
                    color: AppColors.secondaryText,
                  ),
                ),
                SizedBox(width: 8 * scale),
                AnimatedRotation(
                  turns: isExpanded.value ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.secondaryText,
                    size: 20 * scale,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Collapsible content with animation
        AnimatedCrossFade(
          firstChild: Padding(
            padding: EdgeInsets.only(top: 7 * scale),
            child: child,
          ),
          secondChild: const SizedBox(width: double.infinity, height: 0),
          crossFadeState: isExpanded.value 
              ? CrossFadeState.showFirst 
              : CrossFadeState.showSecond,
          duration: const Duration(milliseconds: 300),
          sizeCurve: Curves.easeInOut,
        ),
      ],
    ));
  }
}
