import 'package:flutter/material.dart';
import '../../../../core/theme/app_brand_colors.dart';
import '../../../../core/widgets/brand_image.dart';

/// One real-data chip under a KPI value (e.g. a green check + "Healthy: 45").
class KpiFooterItem {
  const KpiFooterItem({required this.icon, required this.color, required this.text});
  final IconData icon;
  final Color color;
  final String text;
}

/// A single headline figure: small muted label, big number, one quiet line of
/// context. Neutral surface with a hairline border; only the small icon tile
/// carries the metric's colour, so a row of four reads as one calm system.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.isLoading = false,
    this.footer,
    this.trend,
    this.subtitle,
    this.imageFile,
    this.risingIsGood = true,
  });

  /// Whether an increase is good news (income) or bad news (expenses) — only
  /// decides the trend arrow's color (green vs red), never the figure itself.
  final bool risingIsGood;

  final String label;
  final String value;
  final IconData icon;

  /// The metric's accent: used only for the small icon tile.
  final Color color;
  final bool isLoading;

  /// Real-data chips under the value (e.g. Healthy / Attention).
  final List<KpiFooterItem>? footer;

  /// A real percent change vs. the previous period, e.g. "+12%" / "-4%".
  /// Null when there isn't enough history to compute one — never fabricated.
  final String? trend;

  /// A short real line under the value (e.g. "Growing").
  final String? subtitle;

  /// A picture slot (see BrandSlot) shown instead of the icon tile once the
  /// owner uploads one in Settings -> Logo & pictures.
  final String? imageFile;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrandColors.of(context);
    final theme = Theme.of(context);
    final outlined = brand.kpiSurface != null && brand.kpiBorder != null;
    final isDark = theme.brightness == Brightness.dark;
    final valueColor = theme.textTheme.bodyLarge!.color!;
    final mutedColor = theme.textTheme.bodyMedium!.color!;
    final trendUp = trend != null && !trend!.startsWith('-');
    final trendColor = trendUp == risingIsGood ? const Color(0xFF1BAF7A) : const Color(0xFFE34948);

    final iconTile = Container(
      decoration: BoxDecoration(color: color.withValues(alpha: isDark ? 0.22 : 0.12), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: color, size: 20),
    );

    final context1 = <Widget>[
      if (trend != null)
        Text('${trendUp ? '↑' : '↓'} ${trend!.replaceFirst('-', '')}', style: TextStyle(color: trendColor, fontSize: 12.5, fontWeight: FontWeight.w700)),
      if (subtitle != null) Text(subtitle!, style: TextStyle(color: mutedColor, fontSize: 12.5)),
      for (final item in footer ?? const <KpiFooterItem>[])
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, color: item.color, size: 14),
            const SizedBox(width: 4),
            Text(item.text, style: TextStyle(color: mutedColor, fontSize: 12.5)),
          ],
        ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: outlined ? brand.kpiSurface! : theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: outlined ? brand.kpiBorder! : theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(width: 36, height: 36, child: imageFile == null ? iconTile : BrandImage(imageFile!, fallback: iconTile)),
              ),
              const SizedBox(width: 8),
              // 12 px so a single long word such as "Agriculture" fits the half-width card instead of breaking mid-word on a 360 dp phone.
              Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: mutedColor, fontSize: 12, fontWeight: FontWeight.w600, height: 1.2))),
            ],
          ),
          isLoading
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: TextStyle(color: valueColor, fontSize: 28, fontWeight: FontWeight.w800, height: 1.1, fontFamily: outlined ? theme.textTheme.headlineSmall?.fontFamily : null),
                  ),
                ),
          Wrap(spacing: 12, runSpacing: 2, children: context1.isEmpty ? [const SizedBox(height: 16)] : context1),
        ],
      ),
    );
  }
}
