import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/coastal_data_provider.dart';
import '../models/erosion_statistics.dart';
import '../widgets/risk_indicator.dart';

/// Screen displaying erosion statistics and analytics
/// Shows charts for daily, weekly, and monthly data
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  /// Currently selected time period
  StatisticsPeriod _selectedPeriod = StatisticsPeriod.daily;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics & Analytics'),
        actions: [
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<CoastalDataProvider>().refreshData();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<CoastalDataProvider>(
        builder: (context, provider, child) {
          final statistics = provider.getStatistics(_selectedPeriod);
          final siteStatistics = provider.getSiteStatistics();

          if (statistics == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Period selector
                _buildPeriodSelector(context),

                const SizedBox(height: 24),

                // Summary cards
                _buildSummaryCards(context, statistics),

                const SizedBox(height: 24),

                // Erosion rate chart
                _buildErosionRateChart(context, statistics),

                const SizedBox(height: 24),

                // Most at-risk area
                _buildMostAtRiskArea(context, statistics),

                const SizedBox(height: 24),

                // Site statistics list
                _buildSiteStatisticsList(context, siteStatistics),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Builds the period selector widget
  Widget _buildPeriodSelector(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildPeriodOption(
              context,
              period: StatisticsPeriod.daily,
              isSelected: _selectedPeriod == StatisticsPeriod.daily,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildPeriodOption(
              context,
              period: StatisticsPeriod.weekly,
              isSelected: _selectedPeriod == StatisticsPeriod.weekly,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildPeriodOption(
              context,
              period: StatisticsPeriod.monthly,
              isSelected: _selectedPeriod == StatisticsPeriod.monthly,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a period option widget
  Widget _buildPeriodOption(
    BuildContext context, {
    required StatisticsPeriod period,
    required bool isSelected,
  }) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = period;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            period.displayName,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  /// Builds summary statistics cards
  Widget _buildSummaryCards(
    BuildContext context,
    ErosionStatistics statistics,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            context,
            icon: Icons.trending_up,
            label: 'Avg Erosion',
            value: '${statistics.averageErosionRate.toStringAsFixed(2)} m/yr',
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            context,
            icon: Icons.warning,
            label: 'Max Rate',
            value: '${statistics.maxErosionRate.toStringAsFixed(2)} m/yr',
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            context,
            icon: Icons.straighten,
            label: 'Total Erosion',
            value: '${statistics.totalErosion.toStringAsFixed(1)} m',
            color: Colors.red,
          ),
        ),
      ],
    );
  }

  /// Builds a single summary card
  Widget _buildSummaryCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the erosion rate line chart
  Widget _buildErosionRateChart(
    BuildContext context,
    ErosionStatistics statistics,
  ) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Erosion Rate Over Time',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Shows erosion rate trends for the ${statistics.period.displayName.toLowerCase()} period',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
                  height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: statistics.dataPoints
                          .asMap()
                          .entries
                          .map(
                            (entry) => FlSpot(
                              entry.key.toDouble(),
                              entry.value.erosionRate,
                            ),
                          )
                          .toList(),
                      isCurved: true,
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary.withOpacity(0.8),
                          theme.colorScheme.primary,
                        ],
                      ),
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4,
                            color: theme.colorScheme.primary,
                            strokeWidth: 2,
                            strokeColor: theme.colorScheme.surface,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            theme.colorScheme.primary.withOpacity(0.3),
                            theme.colorScheme.primary.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                  minX: 0,
                  maxX: (statistics.dataPoints.length - 1).toDouble(),
                  minY: 0,
                  maxY: statistics.maxErosionRate * 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the most at-risk area card
  Widget _buildMostAtRiskArea(
    BuildContext context,
    ErosionStatistics statistics,
  ) {
    final theme = Theme.of(context);

    return Card(
      color: Colors.red.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.warning, color: Colors.red, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Most At-Risk Area',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statistics.mostAtRiskSiteName ?? 'No data',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This site requires immediate attention due to high erosion rates',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the site statistics list
  Widget _buildSiteStatisticsList(
    BuildContext context,
    List<SiteStatistics> siteStatistics,
  ) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Site Statistics',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...siteStatistics.map((stat) => _buildSiteStatItem(context, stat)),
          ],
        ),
      ),
    );
  }

  /// Builds a single site statistics item
  Widget _buildSiteStatItem(BuildContext context, SiteStatistics stat) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatRow(
                  context,
                  label: 'Erosion Trend',
                  value: '${stat.erosionTrend.toStringAsFixed(2)} m/yr',
                  icon: Icons.trending_up,
                  color: stat.erosionTrend > 0 ? Colors.red : Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatRow(
                  context,
                  label: 'Change',
                  value:
                      '${stat.percentageChange > 0 ? '+' : ''}${stat.percentageChange.toStringAsFixed(0)}%',
                  icon: stat.percentageChange > 0
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  color: stat.percentageChange > 0 ? Colors.red : Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatRow(
                  context,
                  label: 'Alerts',
                  value: '${stat.alertCount}',
                  icon: Icons.notifications,
                  color: stat.alertCount > 0 ? Colors.orange : Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              RiskBadge(riskLevel: stat.riskLevel),
              const Spacer(),
              Text(
                stat.siteName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds a statistics row widget
  Widget _buildStatRow(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
