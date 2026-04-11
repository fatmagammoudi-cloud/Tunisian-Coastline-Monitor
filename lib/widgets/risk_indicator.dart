import 'package:flutter/material.dart';
import '../models/coastal_site.dart';

/// Reusable widget for displaying risk level indicators
/// Shows color-coded badges with icons and labels
class RiskIndicator extends StatelessWidget {
  /// The risk level to display
  final RiskLevel riskLevel;

  /// Size of indicator
  final double size;

  /// Whether to show the label text
  final bool showLabel;

  /// Whether to show the icon
  final bool showIcon;

  const RiskIndicator({
    super.key,
    required this.riskLevel,
    this.size = 24.0,
    this.showLabel = true,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = riskLevel.color;
    final icon = riskLevel.icon;
    final label = riskLevel.displayName;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showIcon) ...[
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: size * 0.6),
          ),
          if (showLabel) const SizedBox(width: 8),
        ],
        if (showLabel)
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: size * 0.5,
            ),
          ),
      ],
    );
  }
}

/// Widget for displaying a risk level badge
class RiskBadge extends StatelessWidget {
  /// The risk level to display
  final RiskLevel riskLevel;

  /// Padding around the badge
  final EdgeInsetsGeometry padding;

  const RiskBadge({
    super.key,
    required this.riskLevel,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    final color = riskLevel.color;
    final label = riskLevel.displayName;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(riskLevel.icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget for displaying a risk level chip
class RiskChip extends StatelessWidget {
  /// The risk level to display
  final RiskLevel riskLevel;

  /// Whether the chip is selected
  final bool isSelected;

  /// Callback when chip is tapped
  final VoidCallback? onTap;

  const RiskChip({
    super.key,
    required this.riskLevel,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = riskLevel.color;
    final label = riskLevel.displayName;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => onTap?.call(),
      selectedColor: color.withOpacity(0.3),
      checkmarkColor: color,
      labelStyle: TextStyle(
        color: isSelected ? color : null,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(
        color: isSelected ? color : Colors.grey.withOpacity(0.5),
      ),
    );
  }
}
