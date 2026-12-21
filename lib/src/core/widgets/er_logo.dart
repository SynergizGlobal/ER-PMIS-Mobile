import 'package:flutter/material.dart';
import 'package:er_pmis_mobile/src/core/constants/app_assets.dart';

enum ErLogoVariant {
  /// ER PMIS train app mark.
  full,

  /// Compact app-bar mark.
  mark,

  /// Official Eastern Railway seal.
  railway,
}

class ErLogo extends StatelessWidget {
  const ErLogo({
    super.key,
    this.size = 72,
    this.circular = false,
    this.variant = ErLogoVariant.full,
  });

  final double size;

  /// Circular crop for the round railway seal on the login card.
  final bool circular;

  final ErLogoVariant variant;

  @override
  Widget build(BuildContext context) {
    final String asset = switch (variant) {
      ErLogoVariant.mark => AppAssets.markLogo,
      ErLogoVariant.railway => AppAssets.railwayLogo,
      ErLogoVariant.full => AppAssets.logo,
    };
    final Widget image = Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Icon(
        Icons.account_balance_rounded,
        size: size * 0.55,
        color: Theme.of(context).colorScheme.primary,
      ),
    );

    if (circular) {
      return ClipOval(child: image);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: image,
    );
  }
}
