import 'package:get/get.dart';
import 'package:tu_vi_dau_so/app/modules/compatibility_overview/bindings/compatibility_overview_bindings.dart';
import 'package:tu_vi_dau_so/app/modules/compatibility_overview/views/compatibility_overview_views.dart';
import 'package:tu_vi_dau_so/app/modules/compatibility_result/views/compatibility_result_view.dart';
import 'package:tu_vi_dau_so/app/modules/compatibility_detail/views/compatibility_detail_view.dart.dart';

import '../modules/compatibility/bindings/compatibility_binding.dart';
import '../modules/compatibility/views/compatibility_view.dart';
import '../modules/compatibility_card/bindings/compatibility_card_binding.dart';
import '../modules/compatibility_card/views/compatibility_card_view.dart';
import '../modules/compatibility_couple/bindings/compatibility_couple_binding.dart';
import '../modules/compatibility_couple/views/compatibility_couple_view.dart';
import '../modules/compatibility_create/bindings/compatibility_create_binding.dart';
import '../modules/compatibility_create/views/compatibility_create_view.dart';
import '../modules/compatibility_result/bindings/compatibility_result_bindings.dart';
import '../modules/compatibility_detail/bindings/compatibility_detail__binding.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/main/bindings/main_binding.dart';
import '../modules/main/views/main_view.dart';
import '../modules/utilities/bindings/utilities_binding.dart';
import '../modules/utilities/views/utilities_view.dart';
import '../modules/horoscope_create/bindings/horoscope_create_binding.dart';
import '../modules/horoscope_create/views/horoscope_create_view.dart';
import '../modules/horoscope_result/bindings/horoscope_result_binding.dart';
import '../modules/horoscope_result/views/horoscope_result_view.dart';
import '../modules/horoscope_detail/bindings/horoscope_detail_binding.dart';
import '../modules/horoscope_detail/views/horoscope_detail_view.dart';
import '../modules/events_list/bindings/events_list_binding.dart';
import '../modules/events_list/views/events_list_view.dart';
import '../modules/event_countdown/bindings/event_countdown_binding.dart';
import '../modules/event_countdown/views/event_countdown_view.dart';
import '../modules/profile_details/bindings/profile_details_binding.dart';
import '../modules/profile_details/views/profile_details_view.dart';
import '../modules/horoscope_interpretation/bindings/horoscope_interpretation_binding.dart';
import '../modules/horoscope_interpretation/views/horoscope_interpretation_view.dart';
import '../modules/horoscope_palace_detail/bindings/horoscope_palace_detail_binding.dart';
import '../modules/horoscope_palace_detail/views/horoscope_palace_detail_view.dart';
import '../modules/premium_upgrade/bindings/premium_upgrade_binding.dart';
import '../modules/premium_upgrade/views/premium_upgrade_view.dart';
import '../modules/u_good_days_detail/bindings/good_days_detail_binding.dart';
import '../modules/u_good_days_detail/views/good_days_detail_view.dart';
import '../modules/xem_ngay_tot_xau/bindings/xem_ngay_tot_xau_binding.dart';
import '../modules/xem_ngay_tot_xau/views/xem_ngay_tot_xau_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: _Paths.ONBOARDING,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.MAIN,
      page: () => const MainView(),
      binding: MainBinding(),
    ),
    GetPage(
      name: _Paths.UTILITIES,
      page: () => const UtilitiesView(),
      binding: UtilitiesBinding(),
    ),
    GetPage(
      name: _Paths.HOROSCOPE_CREATE,
      page: () => const HoroscopeCreateView(),
      binding: HoroscopeCreateBinding(),
    ),
    GetPage(
      name: _Paths.HOROSCOPE_RESULT,
      page: () => const HoroscopeResultView(),
      binding: HoroscopeResultBinding(),
    ),
    GetPage(
      name: _Paths.HOROSCOPE_DETAIL,
      page: () => const HoroscopeDetailView(),
      binding: HoroscopeDetailBinding(),
    ),
    GetPage(
      name: _Paths.EVENTS_LIST,
      page: () => const EventsListView(),
      binding: EventsListBinding(),
    ),
    GetPage(
      name: _Paths.EVENT_COUNTDOWN,
      page: () => const EventCountdownView(),
      binding: EventCountdownBinding(),
    ),
    GetPage(
      name: _Paths.PROFILE_DETAILS,
      page: () => const ProfileDetailsView(),
      binding: ProfileDetailsBinding(),
    ),
    GetPage(
      name: _Paths.HOROSCOPE_INTERPRETATION,
      page: () => const HoroscopeInterpretationView(),
      binding: HoroscopeInterpretationBinding(),
    ),
    GetPage(
      name: _Paths.HOROSCOPE_PALACE_DETAIL,
      page: () => const HoroscopePalaceDetailView(),
      binding: HoroscopePalaceDetailBinding(),
    ),
    GetPage(
      name: _Paths.PREMIUM_UPGRADE,
      page: () => const PremiumUpgradeView(),
      binding: PremiumUpgradeBinding(),
    ),
    GetPage(
      name: _Paths.COMPATIBILITY,
      page: () => const CompatibilityView(),
      binding: CompatibilityBinding(),
    ),
    GetPage(
      name: _Paths.COMPATIBILITY_COUPLE,
      page: () => const CompatibilityCoupleResultView(),
      binding: CompatibilityCoupleBinding(),
    ),
    GetPage(
      name: _Paths.COMPATIBILITY_CREATE,
      page: () => const CompatibilityCreateView(),
      binding: CompatibilityCreateBinding(),
    ),
    GetPage(
      name: _Paths.COMPATIBILITY_RESULT,
      page: () => const CompatibilityResultView(),
      binding: CompatibilityResultBinding(),
    ),
    GetPage(
      name: _Paths.COMPATIBILITY_OVERVIEW,
      page: () => const CompatibilityOverviewView(),
      binding: CompatibilityOverviewBinding(),
    ),
    GetPage(
      name: _Paths.COMPATIBILITY_DETAIL,
      page: () => CompatibilityDetailView(),
      binding: CompatibilityDetailBinding(),
    ),
    GetPage(
      name: _Paths.COMPATIBILITY_CARD,
      page: () => const CompatibilityCardView(
        primaryImageUrl: null,
        secondaryImageUrl: null,
        isPartner: false,
      ),
      binding: CompatibilityCardBinding(),
    ),
    GetPage(
      name: _Paths.GOOD_DAYS_DETAIL,
      page: () => const GoodDaysDetailView(),
      binding: GoodDaysDetailBinding(),
    ),
    GetPage(
      name: _Paths.xemNgayTotXau,
      page: () => const XemNgayTotXauView(),
      binding: XemNgayTotXauBinding(),
    ),
  ];
}
