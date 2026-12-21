class AppAssets {
  const AppAssets._();

  /// ER PMIS train mark used on splash, app bar, and the launcher icon.
  static const String logo = 'assets/brand/er_pmis_app_icon.png';

  /// Compact app-bar / launcher mark — same train icon.
  static const String markLogo = 'assets/brand/er_pmis_app_icon.png';

  /// Official Eastern Railway seal — login card, RFI PDF headers, and print.
  static const String railwayLogo = 'assets/brand/er_logo.png';

  /// Live web Home background (`/erpmis/static/media/er-dashboard-bg.*.jpg`).
  static const String dashboardBackground =
      'assets/dashboard/er-dashboard-bg.jpg';

  /// Splash Lottie — navy train on a light field.
  static const String splashLottie = 'assets/animations/er_pmis_splash.json';

  /// Splash Lottie — white train for the navy splash background.
  static const String splashOnDarkLottie =
      'assets/animations/er_pmis_splash_on_dark.json';

  /// Fullscreen / blocking loader — navy strokes on light surfaces.
  static const String loaderFullscreenLottie =
      'assets/animations/er_pmis_fullscreen_loader.json';

  /// Fullscreen / blocking loader — white strokes on dark surfaces.
  static const String loaderFullscreenOnDarkLottie =
      'assets/animations/er_pmis_fullscreen_loader_on_dark.json';

  /// Compact button loader — navy strokes (outlined / light buttons).
  static const String loaderButtonNavyLottie =
      'assets/animations/er_pmis_button_loader.json';

  /// Compact button loader — white strokes (filled / primary buttons).
  static const String loaderButtonWhiteLottie =
      'assets/animations/er_pmis_button_loader_on_dark.json';

  /// Compact inline loader — navy ring on light surfaces.
  static const String loaderSmallLottie =
      'assets/animations/er_pmis_small_loader.json';

  /// Compact inline loader — white ring on dark surfaces.
  static const String loaderSmallOnDarkLottie =
      'assets/animations/er_pmis_small_loader_on_dark.json';

  /// Button success check. Red disc + white tick reads on light and filled buttons.
  static const String loaderSuccessLottie =
      'assets/animations/er_pmis_success.json';

  static const String chainageCoordinatesTemplate =
      'assets/templates/Chainage_wise_Coordinates_Template.xlsx';

  static const List<String> loginSlides = <String>[
    'assets/login_slides/train1.jpg',
    'assets/login_slides/train2.jpg',
    'assets/login_slides/train3.jpg',
    'assets/login_slides/train4.jpg',
    'assets/login_slides/train5.jpg',
  ];
}
