/// Single source of truth for bundled asset paths.
class AppAssets {
  const AppAssets._();

  /// Branded ArogyaPath splash video (720x1280, 6.2s).
  ///
  /// Trimmed from the original ten seconds: the pin lands at 3.4s and the van
  /// finishes its drive at 6.0s, so everything past that was a held frame
  /// nobody gains anything from waiting through. The last frame is unchanged,
  /// which is what [SplashGeometry] is measured against.
  static const String splashVideo = 'assets/arogyapath_splash.mp4';

  /// Van, route and pin lifted from the splash video and retinted to sit on
  /// [AppColors.canvas]. Used as the home screen's hero.
  static const String heroVan = 'assets/hero_van.png';

  /// The mobile healthcare van on its own, background cut out so it sits on
  /// the sign-in sheet rather than in a white box. Faces left, which is what
  /// lets it drive in from the right.
  static const String illustrationVan = 'assets/illus_van.png';

  /// The AIIMS emblem, our blood bank partner's mark.
  ///
  /// Rasterised from the institute's own `assets/aims.svg` rather than drawn
  /// again: the seal carries the Sanskrit motto in Devanagari, and a partner's
  /// mark is the one thing in the app that must not be approximated. The PNG
  /// also means the motto looks the same on a phone with no Devanagari font
  /// as on one that has it.
  ///
  /// [aiimsSeal] is the circular seal alone, for badges and avatars;
  /// [aiimsLogo] is the full lockup with the motto beneath it.
  static const String aiimsSeal = 'assets/aims_seal.png';
  static const String aiimsLogo = 'assets/aims.png';

  /// The blood bank mark: a drop with a cross, held in an open hand.
  static const String bloodBankLogo = 'assets/bloodbank_logo.png';

  /// The same mark knocked out in white on transparency, for the docked
  /// button.
  ///
  /// [bloodBankLogo] is red artwork on an opaque white square, which on a red
  /// button is a white box with something in it. Here the ink is white and
  /// the paper is gone, so the button's own red shows through the cross and
  /// the lines of the palm — which is how the mark is drawn to work.
  ///
  /// Derived from [bloodBankLogo]; regenerate from that file if it changes.
  static const String bloodBankMark = 'assets/bloodbank_mark.png';
}
