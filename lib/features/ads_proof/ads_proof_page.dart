import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_config.dart';
import '../../core/ads/ad_flow.dart';
import '../../core/ads/ads_init.dart';
import '../../core/ads/banner_ad_bar.dart';
import '../../core/ads/inline_ad_card.dart';

/// A proof-only screen that renders every ad placement this app ships, so a
/// device run can photograph each one actually appearing.
///
/// It is reachable only in a proof build: [AdConfig.proofMode] is false in any
/// release build, so a store build has no route to it and no test ad unit.
class AdsProofPage extends StatefulWidget {
  const AdsProofPage({super.key});

  @override
  State<AdsProofPage> createState() => _AdsProofPageState();
}

class _AdsProofPageState extends State<AdsProofPage> {
  String _last = '';

  /// The device script cannot tap reliably (Flutter draws to a canvas), so in a
  /// proof build the screen runs the placements on a fixed clock instead: the
  /// script photographs at known seconds.
  static const bool _sequence = bool.fromEnvironment('PROOF_ADS_SEQUENCE');

  @override
  void initState() {
    super.initState();
    SemanticsBinding.instance.ensureSemantics();
    if (_sequence) {
      Timer(const Duration(seconds: 14), () => _run('interstitial', AdFlow.interstitial));
      Timer(const Duration(seconds: 45), () => _run('app-open', AdFlow.onResume));
      Timer(const Duration(seconds: 76), () async {
        final earned = await AdFlow.rewarded();
        if (mounted) setState(() => _last = 'rewarded earned=$earned');
      });
    }
  }

  Future<void> _run(String name, Future<void> Function() action) async {
    setState(() => _last = name);
    await action();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Ads proof')),
      bottomNavigationBar: const BannerAdBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'AdsInit: ${AdsInit.state.name} · configured: ${AdConfig.isConfigured}',
            style: theme.textTheme.bodySmall,
          ),
          Text('Last: $_last', style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          const InlineAdCard(),
          FilledButton(
            onPressed: () => _run('interstitial', AdFlow.interstitial),
            child: const Text('Interstitial'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => _run('app-open', AdFlow.onResume),
            child: const Text('App open'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () async {
              final earned = await AdFlow.rewarded();
              if (mounted) setState(() => _last = 'rewarded earned=$earned');
            },
            child: const Text('Rewarded'),
          ),
        ],
      ),
    );
  }
}
