import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// The AdMob identifiers this app is wired to.
///
/// Real ids are injected at build time from CI secrets (--dart-define=ADMOB_*),
/// never committed. Empty or malformed ids turn that format off rather than
/// shipping a build that looks wired and earns nothing. Google's test units are
/// accepted only in a proof build (ADMOB_PROOF=true on a non-release build), so
/// a store build can never serve test ads.
class AdConfig {
  AdConfig._();

  static const String testPublisher = 'ca-app-pub-3940256099942544';

  /// Proof builds may serve Google's public test ads so a device can prove the
  /// ad path end to end. A release build serves no test ads at all: the flag is
  /// ANDed with !kReleaseMode, so in a release build the test units are compiled
  /// out and there is no second door.
  static const bool proofMode =
      bool.fromEnvironment('ADMOB_PROOF') && !kReleaseMode;

  /// Every placement asks for non-personalised ads: the store listing declares
  /// no tracking and the app shows no ATT prompt.
  static const AdRequest nonPersonalized =
      AdRequest(nonPersonalizedAds: true);

  /// Capture builds run with ads off: a store screenshot may not carry an ad.
  static const bool captureMode = bool.fromEnvironment('CAPTURE_MODE');

  static const String _androidAppId =
      String.fromEnvironment('ADMOB_APP_ID_ANDROID');
  static const String _iosAppId = String.fromEnvironment('ADMOB_APP_ID_IOS');
  static const String _androidBanner =
      String.fromEnvironment('ADMOB_BANNER_ANDROID');
  static const String _iosBanner = String.fromEnvironment('ADMOB_BANNER_IOS');
  static const String _androidInterstitial =
      String.fromEnvironment('ADMOB_INTERSTITIAL_ANDROID');
  static const String _iosInterstitial =
      String.fromEnvironment('ADMOB_INTERSTITIAL_IOS');
  static const String _androidAppOpen =
      String.fromEnvironment('ADMOB_APP_OPEN_ANDROID');
  static const String _iosAppOpen = String.fromEnvironment('ADMOB_APP_OPEN_IOS');
  static const String _androidNative =
      String.fromEnvironment('ADMOB_NATIVE_ANDROID');
  static const String _iosNative = String.fromEnvironment('ADMOB_NATIVE_IOS');
  static const String _androidRewarded =
      String.fromEnvironment('ADMOB_REWARDED_ANDROID');
  static const String _iosRewarded =
      String.fromEnvironment('ADMOB_REWARDED_IOS');

  static const String _proofBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _proofBannerIos =
      'ca-app-pub-3940256099942544/2934735716';
  static const String _proofInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _proofInterstitialIos =
      'ca-app-pub-3940256099942544/4411468910';
  static const String _proofAppOpenAndroid =
      'ca-app-pub-3940256099942544/9257395921';
  static const String _proofAppOpenIos =
      'ca-app-pub-3940256099942544/5662855259';
  // Google's "Native Advanced Video" test unit. The plain Native Advanced test
  // unit (2247696110) is refused by the SDK on some emulators with
  // "Incorrect native ad response. Click actions were not properly specified"
  // (error 0), which is a server-side rejection of that test unit, not app code.
  static const String _proofNativeAndroid =
      'ca-app-pub-3940256099942544/1044960115';
  static const String _proofNativeIos =
      'ca-app-pub-3940256099942544/3986624511';
  static const String _proofRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _proofRewardedIos =
      'ca-app-pub-3940256099942544/1712485313';

  /// A real id when there is one, otherwise the proof unit in a proof build,
  /// otherwise empty, which disables the placement. No other fallback exists.
  static String _unit(String real, String proof) =>
      real.isNotEmpty ? real : (proofMode ? proof : '');

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get appId => isIos ? _iosAppId : _androidAppId;
  static String get bannerUnitId => _unit(
      isIos ? _iosBanner : _androidBanner,
      isIos ? _proofBannerIos : _proofBannerAndroid);
  static String get interstitialUnitId => _unit(
      isIos ? _iosInterstitial : _androidInterstitial,
      isIos ? _proofInterstitialIos : _proofInterstitialAndroid);
  static String get appOpenUnitId => _unit(
      isIos ? _iosAppOpen : _androidAppOpen,
      isIos ? _proofAppOpenIos : _proofAppOpenAndroid);
  static String get nativeUnitId => _unit(
      isIos ? _iosNative : _androidNative,
      isIos ? _proofNativeIos : _proofNativeAndroid);
  static String get rewardedUnitId => _unit(
      isIos ? _iosRewarded : _androidRewarded,
      isIos ? _proofRewardedIos : _proofRewardedAndroid);

  static final RegExp _shape = RegExp(r'^ca-app-pub-\d{16}[~/]\d+$');

  /// A usable id: right shape, and not Google's test publisher unless this is an
  /// explicit proof build.
  static bool isUsable(String id) =>
      _shape.hasMatch(id) && (proofMode || !id.startsWith(testPublisher));

  static bool get isConfigured =>
      !captureMode && isUsable(appId) && isUsable(bannerUnitId);

  static bool placementOn(String unitId) =>
      !captureMode && isUsable(appId) && isUsable(unitId);
}
