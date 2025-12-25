import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../core/widgets/premium_card_widget.dart';
import '../../../core/services/compatibility_couple_storage_service.dart';
import '../../../core/services/compatibility_partner_storage_service.dart';

class CompatibilityView extends StatelessWidget {
  const CompatibilityView({super.key});

  @override
  Widget build(BuildContext context) {
    print('🏗️ CompatibilityView build() - showing static content immediately');

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          // Background layers
          PatternBackground.utilities(),
          PatternBackground.utilitiesCircle(),
          // Main content
          SafeArea(
            child: Column(
              children: [
                // Scrollable content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: _buildContent(),
                  ),
                ),
              ],
            ),
          ),
          // Premium card positioned at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 10.h,
            child: Container(
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.only(top: 20.h, bottom: 10.h),
                  child: _buildPremiumCard(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build main content - static content that doesn't depend on controllers
  Widget _buildContent() {
    print('🔍 CompatibilityView: Building static content immediately...');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.h),
        _buildHeader(),
        SizedBox(height: 24.h),
        _buildCompatibilitySection(),
        SizedBox(height: 20.h),
        _buildPartnershipSection(),
        SizedBox(height: 100.h), // Space for bottom card
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Text(
        'Xét độ tương hợp',
        style: TextStyle(
          fontSize: 24.sp,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCompatibilitySection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: _buildCompatibilityCard(
        title: 'Cặp đôi',
        description: 'Xét độ hòa hợp vợ chồng, người yêu theo\ncung - mệnh',
        tags: ['Tỉ lệ hòa hợp', 'Cải thiện', 'Năng lượng'],
        onTap: () async => _navigateToCompatibilityDetail(),
      ),
    );
  }

  Widget _buildPartnershipSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: _buildCompatibilityCard(
        title: 'Đối tác',
        description: 'Đánh giá mức độ hợp tác trong làm ăn,\nkinh doanh.',
        tags: ['Độ tin cậy', 'Phối hợp'],
        onTap: () async => _navigateToPartnershipDetail(),
      ),
    );
  }

  Widget _buildCompatibilityCard({
    required String title,
    required String description,
    required List<String> tags,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Image.asset(
                  'assets/icons/onright.png',
                  width: 24.w,
                  color: Color(0xFF1F1F1F),
                  errorBuilder: (context, error, stackTrace) {
                    print('❌ Compatibility arrow icon failed to load: $error');
                    return Icon(
                      Icons.arrow_forward_ios,
                      size: 16.sp,
                      color: Color(0xFF1F1F1F),
                    );
                  },
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              description,
              style: TextStyle(
                fontSize: 16.sp,
                color: Color(0xFF595959),
                height: 1.4,
              ),
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: tags.map((tag) => _buildTag(tag)).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text) {
    // Define colors for each tag
    final tagColors = {
      'Tỉ lệ hòa hợp': {
        'background': const Color(0xFFF9F5FF), // Light purple
        'text': const Color(0xFF6941C6), // Purple
        'border': const Color(0xFFE9D7FE), // Purple border
      },
      'Cải thiện': {
        'background': const Color(0xFFEEF4FF), // Light blue
        'text': const Color(0xFF3538CD), // Blue
        'border': const Color(0xFFC7D7FE), // Blue border
      },
      'Năng lượng': {
        'background': const Color(0xFFFDF2FA), // Light pink
        'text': const Color(0xFFC11574), // Pink
        'border': const Color(0xFFFCCEEE), // Pink border
      },
      'Độ tin cậy': {
        'background': const Color(0xFFECFDF3), // Light green
        'text': const Color(0xFF067647), // Green
        'border': const Color(0xFFABEFC6), // Green border
      },
      'Phối hợp': {
        'background': const Color(0xFFFDF2FA), // Light pink
        'text': const Color(0xFFC11574), // Pink
        'border': const Color(0xFFFCCEEE), // Pink border
      },
    };

    final colors =
        tagColors[text] ??
        {
          'background': const Color(0xFFECFDF3), // Light green
          'text': const Color(0xFF067647), // Green
          'border': const Color(0xFFABEFC6), // Green border
        };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: colors['background'],
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors['border']!, width: 1.w),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14.sp,
          color: colors['text'],
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPremiumCard() {
    return PremiumCardWidget();
  }

  Future<void> _navigateToCompatibilityDetail() async {
    try {
      final storage = CompatibilityCoupleStorageService.instance;
      final couples = await storage.loadCouplesList();
      SavedCoupleData? singleCouple;

      if (couples.isEmpty) {
        singleCouple = await storage.loadCoupleData();
      }

      final hasCouple = couples.isNotEmpty || singleCouple != null;
      if (hasCouple) {
        Get.toNamed('/compatibility-couple', arguments: {'type': 'couple'});
      } else {
        Get.toNamed('/compatibility-create', arguments: {'type': 'couple'});
      }
    } catch (e) {
      print('❌ Compatibility navigation failed: $e');
      Get.toNamed('/compatibility-create');
    }
  }

  Future<void> _navigateToPartnershipDetail() async {
    try {
      final storage = CompatibilityPartnerStorageService.instance;
      final partners = await storage.loadPartnersList();
      SavedPartnerData? singlePartner;

      if (partners.isEmpty) {
        singlePartner = await storage.loadPartnerData();
      }

      final hasPartner = partners.isNotEmpty || singlePartner != null;
      if (hasPartner) {
        Get.toNamed('/compatibility-couple', arguments: {'type': 'partner'});
      } else {
        Get.toNamed('/compatibility-create', arguments: {'type': 'partner'});
      }
    } catch (e) {
      print('❌ Navigation to partnership detail failed: $e');
      Get.toNamed('/compatibility-create', arguments: {'type': 'partner'});
    }
  }
}
