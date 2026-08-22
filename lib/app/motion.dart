/// Central motion timings — paced enough to read, short enough for demos.
class AppMotion {
  AppMotion._();

  static const splashEnter = Duration(milliseconds: 900);
  static const splashPulse = Duration(milliseconds: 1400);

  /// Long enough to see the brand beat; short enough not to feel stuck.
  static const splashMinVisible = Duration(milliseconds: 1600);

  static const pagePush = Duration(milliseconds: 420);
  static const pagePop = Duration(milliseconds: 320);

  static const fadeSlideIn = Duration(milliseconds: 480);
  static const staggerStep = Duration(milliseconds: 55);

  static const press = Duration(milliseconds: 140);
  static const moneyCount = Duration(milliseconds: 700);
  static const confirmEnter = Duration(milliseconds: 720);

  /// Tick flash stays short — stretching it under a live feed reads as lag.
  static const priceFlash = Duration(milliseconds: 280);
}
