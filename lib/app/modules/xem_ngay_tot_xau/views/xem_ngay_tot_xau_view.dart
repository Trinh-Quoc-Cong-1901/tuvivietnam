import 'package:tu_vi_dau_so/app/modules/fortune/views/single_person_base_view.dart';
import 'package:tu_vi_dau_so/app/modules/xem_ngay_tot_xau/controllers/xem_ngay_tot_xau_controller.dart';

class XemNgayTotXauView extends SinglePersonBaseView<XemNgayTotXauController> {
  const XemNgayTotXauView({super.key});

  @override
  String get appBarTitle => 'XEM NGÀY TỐT XẤU';

  @override
  String get userInfoSectionTitle => 'THÔNG TIN NGƯỜI XEM';

  @override
  String get birthDateLabel => 'Ngày sinh người xem';

  @override
  String get dateRangeSectionTitle => 'KHOẢNG THỜI GIAN CẦN XEM';
}
