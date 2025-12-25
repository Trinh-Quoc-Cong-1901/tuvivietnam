import 'package:tu_vi_dau_so/app/data/models/xem_ngay_tot_xau_result_data.dart';
import 'package:tu_vi_dau_so/app/modules/fortune/controllers/single_person_base_controller.dart';
import 'package:tu_vi_dau_so/app/routes/app_pages.dart';
import 'package:intl/intl.dart';
import 'package:tu_vi_dau_so/app/core/services/lunar_service.dart';

class XemNgayTotXauController extends SinglePersonBaseController {
  @override
  String get personLabel => 'người xem ngày';
  
  @override
  String get birthDatePickerTitle => 'Chọn ngày sinh người xem ngày';
  
  @override
  String get errorMessage => 'Lỗi khi xử lý xem ngày tốt xấu';
  
  @override
  String get routeName => Routes.XEM_NGAY_TOT_XAU_RESULT;
  
  @override
  dynamic createPersonInfo(DateTime solarDate, DateTime lunarDate) {
    return ViewerInfo(
      solarBirthDate: DateFormat('dd/MM/yyyy').format(solarDate),
      lunarBirthDate:
          "${DateFormat('dd/MM/yyyy').format(lunarDate)} (${LunarService.getCanChiYear(solarDate)})",
      age: DateTime.now().year - solarDate.year,
      element: LunarService.getNapAmOnly(solarDate, isDay: false),
    );
  }
  
  @override
  String getPersonInfoKey() => 'originalViewerInfoInput';
  
  @override
  String getLunarBirthDateKey() => 'actualViewerBirthDateLunar';
}