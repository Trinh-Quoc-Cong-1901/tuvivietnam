import 'package:get/get.dart';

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
  ];
}
