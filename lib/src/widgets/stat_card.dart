import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import 'app_panel.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.trend,
    this.status,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final double? trend;
  final String? status;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final trendText = trend == null
        ? null
        : '${trend! > 0 ? '+' : ''}${trend!.toStringAsFixed(1)}%';

    return AppPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.infoSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: iconColor ?? AppColors.primary,
                ),
              ),
              const Spacer(),
              if (trendText != null)
                Text(
                  trendText,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: trend! >= 0
                        ? AppColors.success
                        : AppColors.destructive,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (status != null)
                Text(
                  status!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
