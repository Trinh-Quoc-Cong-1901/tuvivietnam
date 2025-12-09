/// Model cho một nhóm chi tiết quyền lợi
class PremiumPlanDetailGroup {
  final String title;
  final List<PremiumPlanDetailItem> items;

  const PremiumPlanDetailGroup({
    required this.title,
    required this.items,
  });
}

/// Model cho từng item chi tiết quyền lợi
class PremiumPlanDetailItem {
  final String content;
  final List<String> subItems;

  const PremiumPlanDetailItem({
    required this.content,
    this.subItems = const [],
  });
}

/// Model cho một gói premium
class PremiumPlan {
  final String id;
  final String title;
  final String price;
  final String iconPath;
  final String subtitle;
  final String description;
  final bool isPopular;
  final List<PremiumPlanDetailGroup> detailGroups;
  final List<String> features;

  const PremiumPlan({
    required this.id,
    required this.title,
    required this.price,
    required this.iconPath,
    required this.subtitle,
    required this.description,
    this.isPopular = false,
    required this.detailGroups,
    this.features = const [],
  });

  /// Lấy danh sách các gói premium mặc định với chi tiết quyền lợi
  static List<PremiumPlan> getDefaultPlans() {
    return [
      PremiumPlan(
        id: 'plan_1',
        title: 'Gói Cá Nhân',
        price: '79.000 Đ',
        iconPath: 'assets/images/goi1.png',
        subtitle: '',
        description: '1 lá số',
        isPopular: true,
        detailGroups: [
          PremiumPlanDetailGroup(
            title: 'Quyền lợi chi tiết',
            items: [
              PremiumPlanDetailItem(
                content: 'Xem 1 lá số tử vi cá nhân đầy đủ.',
              ),
              PremiumPlanDetailItem(
                content: 'Phân tích tổng quan: mệnh, thân, sao chiếu, cục mệnh.',
              ),
              PremiumPlanDetailItem(
                content: 'Luận giải 12 cung chi tiết (Mệnh, Quan Lộc, Tài Bạch, Phu Thê, Phúc Đức...).',
              ),
              PremiumPlanDetailItem(
                content: 'Tử vi tiểu vận & đại vận theo năm.',
              ),
              PremiumPlanDetailItem(
                content: 'Lời khuyên & xu hướng vận hạn cá nhân.',
              ),
            ],
          ),
        ],
      ),

      PremiumPlan(
        id: 'plan_2',
        title: 'Gói Cá Nhân',
        price: '299.000 Đ',
        iconPath: 'assets/images/goi2.png',
        subtitle: 'Mua 5 tặng 2',
        description: '7 lá số',
        detailGroups: [
          PremiumPlanDetailGroup(
            title: 'Quyền lợi chi tiết',
            items: [
              PremiumPlanDetailItem(
                content: '7 lá số cho gia đình hoặc bạn bè.',
              ),
              PremiumPlanDetailItem(
                content: 'Mỗi lá số có phân tích tổng quan, 12 cung, tiểu vận – đại vận, lời khuyên riêng.',
              ),
              PremiumPlanDetailItem(
                content: 'Lưu trữ vĩnh viễn, xem lại bất cứ lúc nào.',
              ),
              PremiumPlanDetailItem(
                content: 'Chỉ ~42.700₫/lá số, tiết kiệm gần 50%.',
              ),
              PremiumPlanDetailItem(
                content: 'Chia sẻ kết quả với người thân.',
              ),
            ],
          ),
        ],
      ),

      PremiumPlan(
        id: 'plan_3',
        title: 'Gói Mở Rộng',
        price: '399.000 Đ',
        iconPath: 'assets/images/goi3.png',
        subtitle: 'Mua 10 tặng 5',
        description: '15 lá số',
        detailGroups: [
          PremiumPlanDetailGroup(
            title: 'Quyền lợi chi tiết',
            items: [
              PremiumPlanDetailItem(
                content: '15 lá số cho bạn bè, đồng nghiệp, khách hàng.',
              ),
              PremiumPlanDetailItem(
                content: 'Mỗi lá số gồm tổng quan, 12 cung, tiểu vận – đại vận, lời khuyên, xu hướng theo năm.',
              ),
              PremiumPlanDetailItem(
                content: 'Lưu trữ & chia sẻ vĩnh viễn.',
              ),
              PremiumPlanDetailItem(
                content: 'Chỉ ~26.600₫/lá số, tiết kiệm 65%.',
              ),
              PremiumPlanDetailItem(
                content: 'Phù hợp người yêu tử vi hoặc tư vấn phong thủy.',
              ),
              PremiumPlanDetailItem(
                content: 'Hỗ trợ xuất file PDF để in ấn.',
              ),
            ],
          ),
        ],
      ),

      PremiumPlan(
        id: 'plan_4',
        title: 'Gói Trọn Đời',
        price: '999.000 Đ',
        iconPath: 'assets/images/goi4.png',
        subtitle: 'Xem trọn đời',
        description: 'Không giới hạn',
        detailGroups: [
          PremiumPlanDetailGroup(
            title: 'Quyền lợi chi tiết',
            items: [
              PremiumPlanDetailItem(
                content: 'Xem không giới hạn lá số cho bản thân & người khác.',
              ),
              PremiumPlanDetailItem(
                content: 'Gồm phân tích tổng quan, 12 cung, tiểu vận – đại vận, lời khuyên & xu hướng từng năm.',
              ),
              PremiumPlanDetailItem(
                content: 'Tử vi con cái và tương hợp gia đình.',
              ),
              PremiumPlanDetailItem(
                content: 'Cập nhật trọn đời miễn phí khi có tính năng mới.',
              ),
              PremiumPlanDetailItem(
                content: 'Hỗ trợ VIP 24/7 qua chat.',
              ),
              PremiumPlanDetailItem(
                content: 'Xuất file PDF, chia sẻ không giới hạn.',
              ),
            ],
          ),
        ],
      ),
    ];
  }
}