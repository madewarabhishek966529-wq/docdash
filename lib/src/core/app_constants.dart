class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = "Doctor's Point";
  static const String appTagline = 'Your Health, Our Priority';

  // Route names
  static const String routeSplash = '/';
  static const String routeLogin = '/login';
  static const String routeHome = '/home';
  static const String routeSearch = '/search';
  static const String routeDoctorDetail = '/doctor/:id';
  static const String routeAppointments = '/appointments';
  static const String routeBookingConfirm = '/booking-confirm';
  static const String routeNotifications = '/notifications';
  static const String routeMessages = '/messages';
  static const String routeChat = '/chat/:doctorId';
  static const String routeProfile = '/profile';
  static const String routeSettings = '/settings';

  // Durations
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 350);
  static const Duration animationSlow = Duration(milliseconds: 500);
  static const Duration searchDebounce = Duration(milliseconds: 400);

  // UI
  static const double cardRadius = 16.0;
  static const double chipRadius = 24.0;
  static const double buttonRadius = 12.0;
  static const double fieldRadius = 12.0;
  static const double pagePadding = 20.0;
}
