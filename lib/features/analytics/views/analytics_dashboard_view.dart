import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../providers/analytics_provider.dart';

class AnalyticsDashboardView extends ConsumerWidget {
  const AnalyticsDashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsDataProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: analyticsAsync.when(
          loading: () => Padding(
            padding: const EdgeInsets.all(20),
            child: ShimmerLoading.list(count: 5, itemHeight: 80),
          ),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (data) {
            if (data.totalViews == 0 && data.totalClicks == 0) {
              return const EmptyStateWidget(
                icon: '📊',
                title: 'No analytics yet',
                subtitle: 'Share your profile link to start tracking visitors and clicks.',
              );
            }
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Analytics', style: AppTextStyles.h2)
                    .animate().fadeIn(duration: 400.ms),
                const SizedBox(height: 4),
                Text('Track your profile performance',
                    style: AppTextStyles.bodySmall),
                const SizedBox(height: 20),

                // Stat cards
                Row(
                  children: [
                    _MiniStat(label: 'Views', value: Helpers.formatCount(data.totalViews), icon: Icons.visibility_outlined, color: AppColors.primary),
                    const SizedBox(width: 12),
                    _MiniStat(label: 'Clicks', value: Helpers.formatCount(data.totalClicks), icon: Icons.touch_app_outlined, color: AppColors.success),
                  ],
                ).animate().fadeIn(delay: 100.ms, duration: 400.ms),

                const SizedBox(height: 24),

                // Weekly chart
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Last 7 Days', style: AppTextStyles.labelLarge),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 180,
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: 1,
                              getDrawingHorizontalLine: (_) => FlLine(
                                color: AppColors.border,
                                strokeWidth: 0.5,
                              ),
                            ),
                            titlesData: FlTitlesData(
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, _) {
                                    final i = value.toInt();
                                    if (i < 0 || i >= data.weeklyData.length) return const SizedBox();
                                    return Text(
                                      DateFormat('E').format(data.weeklyData[i].date),
                                      style: AppTextStyles.caption,
                                    );
                                  },
                                ),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: data.weeklyData.asMap().entries.map((e) =>
                                    FlSpot(e.key.toDouble(), e.value.count.toDouble())).toList(),
                                isCurved: true,
                                color: AppColors.primary,
                                barWidth: 2.5,
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                                    radius: 3,
                                    color: AppColors.primary,
                                    strokeWidth: 1.5,
                                    strokeColor: AppColors.surface,
                                  ),
                                ),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

                const SizedBox(height: 20),

                // Devices
                if (data.devices.isNotEmpty) ...[
                  Text('Devices', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 8),
                  ...data.devices.entries.map((e) => _BarItem(label: e.key, count: e.value, total: data.totalViews)),
                  const SizedBox(height: 20),
                ],

                // Countries
                if (data.countries.isNotEmpty) ...[
                  Text('Countries', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 8),
                  ...data.countries.entries.map((e) => _BarItem(label: e.key, count: e.value, total: data.totalViews)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MiniStat({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppTextStyles.h3),
                Text(label, style: AppTextStyles.caption),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  final String label;
  final int count;
  final int total;

  const _BarItem({required this.label, required this.count, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? count / total : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(label, style: AppTextStyles.bodySmall)),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct,
                backgroundColor: AppColors.surfaceVariant,
                color: AppColors.primary,
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('$count', style: AppTextStyles.labelMedium),
        ],
      ),
    );
  }
}
