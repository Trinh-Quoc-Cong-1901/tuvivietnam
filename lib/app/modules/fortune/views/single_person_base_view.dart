import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tu_vi_dau_so/app/modules/fortune/controllers/single_person_base_controller.dart';

/// Base view for single person fortune telling features
/// View cơ sở cho các tính năng tử vi một người
abstract class SinglePersonBaseView<T extends SinglePersonBaseController> extends GetView<T> {
  const SinglePersonBaseView({super.key});

  // --- ABSTRACT PROPERTIES ---
  /// App bar title
  String get appBarTitle;

  /// Title for user info section
  String get userInfoSectionTitle;

  /// Label for birth date field
  String get birthDateLabel;

  /// Title for date range section
  String get dateRangeSectionTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildUserInfoSection(),
            const SizedBox(height: 24),
            _buildDateRangeSection(),
            const SizedBox(height: 32),
            _buildProcessButton(),
          ],
        ),
      ),
    );
  }

  /// Build user info section
  Widget _buildUserInfoSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.person,
                  color: Get.theme.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  userInfoSectionTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildBirthDateField(),
          ],
        ),
      ),
    );
  }

  /// Build birth date field
  Widget _buildBirthDateField() {
    return Obx(() => InkWell(
      onTap: controller.selectBirthDate,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              color: Colors.grey.shade600,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    birthDateLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    controller.birthDateText,
                    style: TextStyle(
                      fontSize: 16,
                      color: controller.selectedBirthDate.value != null
                          ? Colors.black87
                          : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    ));
  }

  /// Build date range section
  Widget _buildDateRangeSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.date_range,
                  color: Get.theme.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  dateRangeSectionTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildFromDateField()),
                const SizedBox(width: 12),
                Expanded(child: _buildToDateField()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build from date field
  Widget _buildFromDateField() {
    return Obx(() => InkWell(
      onTap: controller.selectFromDate,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Từ ngày',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              controller.fromDateText,
              style: TextStyle(
                fontSize: 14,
                color: controller.selectedFromDate.value != null
                    ? Colors.black87
                    : Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    ));
  }

  /// Build to date field
  Widget _buildToDateField() {
    return Obx(() => InkWell(
      onTap: controller.selectToDate,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Đến ngày',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              controller.toDateText,
              style: TextStyle(
                fontSize: 14,
                color: controller.selectedToDate.value != null
                    ? Colors.black87
                    : Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    ));
  }

  /// Build process button
  Widget _buildProcessButton() {
    return Obx(() => ElevatedButton(
      onPressed: controller.canProceed && !controller.isLoading.value
          ? controller.processAndNavigate
          : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: Get.theme.primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 4,
      ),
      child: controller.isLoading.value
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Text(
              'XEM KẾT QUẢ',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
    ));
  }
}