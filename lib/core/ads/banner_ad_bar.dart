import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../billing/billing.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// The banner that sits above the bottom bar. Renders nothing at all unless
/// consent allowed ads, the SDK initialised and the user is not on Pro: no
/// empty grey box, no reserved space, no layout shift.
class BannerAdBar extends StatefulWidget {
  const BannerAdBar({super.key});

  @override
  State<BannerAdBar> createState() => _BannerAdBarState();
}

class _BannerAdBarState extends State<BannerAdBar> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    BillingConfig.isPro.addListener(_onChange);
    AdsInit.adsReady.addListener(_onReady);
    _onReady();
  }

  @override
  void dispose() {
    BillingConfig.isPro.removeListener(_onChange);
    AdsInit.adsReady.removeListener(_onReady);
    _ad?.dispose();
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  void _onReady() {
    if (!mounted) return;
    if (!AdsInit.adsReady.value || BillingConfig.isPro.value || _ad != null) {
      return;
    }
    if (!AdConfig.placementOn(AdConfig.bannerUnitId)) return;
    final ad = BannerAd(
      size: AdSize.banner,
      adUnitId: AdConfig.bannerUnitId,
      request: AdConfig.nonPersonalized,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          debugPrint('Ads: banner loaded');
          if (!mounted) return;
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _ad = null;
            _loaded = false;
          });
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded || BillingConfig.isPro.value) {
      return const SizedBox.shrink();
    }
    return SafeArea(
      top: false,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
