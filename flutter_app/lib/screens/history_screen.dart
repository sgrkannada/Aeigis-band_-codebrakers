import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/app_provider.dart';
import '../models/sensor_data.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  // int _selectedTimeRange = 0; // 0: Last hour, 1: Last 6 hours, 2: Last 24 hours

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detection History'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(FontAwesomeIcons.chartLine),
            onPressed: () => _showDetailedAnalytics(context),
            tooltip: 'Detailed Analytics',
          ),
          PopupMenuButton<int>(
            icon: const Icon(FontAwesomeIcons.clock),
            onSelected: (value) {
              setState(() {
                // _selectedTimeRange = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 0,
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.clock, size: 16),
                    SizedBox(width: 8),
                    Text('Last Hour'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 1,
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.history, size: 16),
                    SizedBox(width: 8),
                    Text('Last 6 Hours'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 2,
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.calendarDay, size: 16),
                    SizedBox(width: 8),
                    Text('Last 24 Hours'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(FontAwesomeIcons.listUl),
              text: 'Timeline',
            ),
            Tab(
              icon: Icon(FontAwesomeIcons.chartLine),
              text: 'Charts',
            ),
            Tab(
              icon: Icon(FontAwesomeIcons.exclamationTriangle),
              text: 'Alerts',
            ),
          ],
        ),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildTimelineTab(provider, theme),
              _buildChartsTab(provider, theme),
              _buildAlertsTab(provider, theme),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTimelineTab(AppProvider provider, ThemeData theme) {
    final history = provider.dataHistory;

    if (history.isEmpty) {
      return _buildEmptyState(
        icon: FontAwesomeIcons.clockRotateLeft,
        title: 'No History Available',
        subtitle: 'Start monitoring to see detection history',
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        // Refresh history data
        await Future.delayed(const Duration(seconds: 1));
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: history.length,
        itemBuilder: (context, index) {
          final data = history[index];
          return _buildTimelineItem(data, theme, index == 0);
        },
      ),
    );
  }

  Widget _buildTimelineItem(SensorData data, ThemeData theme, bool isLatest) {
    final isSeizure = data.isSeizureDetected;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isSeizure
              ? Colors.red.withOpacity(0.1)
              : Colors.green.withOpacity(0.1),
          child: Icon(
            isSeizure
                ? FontAwesomeIcons.exclamationTriangle
                : FontAwesomeIcons.check,
            color: isSeizure ? Colors.red : Colors.green,
            size: 16,
          ),
        ),
        title: Row(
          children: [
            Text(
              isSeizure ? 'Seizure Detected' : 'Normal Activity',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSeizure ? Colors.red : Colors.green,
              ),
            ),
            if (isLatest) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.primaryColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'LATEST',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  FontAwesomeIcons.heartPulse,
                  size: 12,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text('ECG: ${data.ecg} BPM'),
                const SizedBox(width: 16),
                Icon(
                  FontAwesomeIcons.arrowsUpDownLeftRight,
                  size: 12,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                    'Motion: ${data.accelerationMagnitude.toStringAsFixed(1)}'),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(
                  FontAwesomeIcons.brain,
                  size: 12,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text('Confidence: ${data.confidencePercent}'),
                const Spacer(),
                Text(
                  _formatTime(data.timestamp),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: isSeizure
            ? Icon(
                FontAwesomeIcons.bell,
                color: Colors.red,
                size: 16,
              )
            : null,
        onTap: () => _showDetailDialog(data),
      ),
    );
  }

  Widget _buildChartsTab(AppProvider provider, ThemeData theme) {
    final ecgData = provider.ecgChartData;
    final motionData = provider.axChartData;

    if (ecgData.isEmpty && motionData.isEmpty) {
      return _buildEmptyState(
        icon: FontAwesomeIcons.chartLine,
        title: 'No Chart Data',
        subtitle: 'Start monitoring to see sensor data charts',
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildChartCard(
            title: 'ECG Data (BPM)',
            data: ecgData,
            color: Colors.red,
            icon: FontAwesomeIcons.heartPulse,
          ),
          const SizedBox(height: 16),
          _buildChartCard(
            title: 'Acceleration (m/s²)',
            data: motionData,
            color: Colors.blue,
            icon: FontAwesomeIcons.arrowsUpDownLeftRight,
          ),
          const SizedBox(height: 16),
          _buildStatisticsCard(provider, theme),
        ],
      ),
    );
  }

  Widget _buildChartCard({
    required String title,
    required List<double> data,
    required Color color,
    required IconData icon,
  }) {
    if (data.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('No data available'),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: true, reservedSize: 40),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: true, reservedSize: 22),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: data
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value))
                          .toList(),
                      isCurved: true,
                      color: color,
                      barWidth: 2,
                      isStrokeCapRound: true,
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withOpacity(0.1),
                      ),
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCard(AppProvider provider, ThemeData theme) {
    final history = provider.dataHistory;
    if (history.isEmpty) return const SizedBox.shrink();

    final seizureCount = history.where((d) => d.isSeizureDetected).length;
    final averageEcg =
        history.map((d) => d.ecg).reduce((a, b) => a + b) / history.length;
    final averageMotion =
        history.map((d) => d.accelerationMagnitude).reduce((a, b) => a + b) /
            history.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(FontAwesomeIcons.chartBar, color: theme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Statistics',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Seizure Events',
                    seizureCount.toString(),
                    FontAwesomeIcons.exclamationTriangle,
                    Colors.red,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Avg ECG',
                    '${averageEcg.toStringAsFixed(1)} BPM',
                    FontAwesomeIcons.heartPulse,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Total Readings',
                    history.length.toString(),
                    FontAwesomeIcons.listUl,
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Avg Motion',
                    averageMotion.toStringAsFixed(2),
                    FontAwesomeIcons.arrowsUpDownLeftRight,
                    Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAlertsTab(AppProvider provider, ThemeData theme) {
    final alerts =
        provider.dataHistory.where((d) => d.isSeizureDetected).toList();

    if (alerts.isEmpty) {
      return _buildEmptyState(
        icon: FontAwesomeIcons.shieldHeart,
        title: 'No Alerts',
        subtitle: 'Great! No seizure alerts have been triggered',
        color: Colors.green,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        final alert = alerts[index];
        return _buildAlertItem(alert, theme);
      },
    );
  }

  Widget _buildAlertItem(SensorData alert, ThemeData theme) {
    return Card(
      color: Colors.red.withOpacity(0.05),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            FontAwesomeIcons.triangleExclamation,
            color: Colors.red,
            size: 16,
          ),
        ),
        title: const Text(
          'Seizure Alert',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Confidence: ${alert.confidencePercent}'),
            Text('Status: ${alert.status}'),
            Text('Time: ${_formatTime(alert.timestamp)}'),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(FontAwesomeIcons.eye, size: 16),
          onPressed: () => _showDetailDialog(alert),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    Color? color,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: color ?? Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else {
        return '${difference.inDays}d ago';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  void _showDetailDialog(SensorData data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              data.isSeizureDetected
                  ? FontAwesomeIcons.triangleExclamation
                  : FontAwesomeIcons.check,
              color: data.isSeizureDetected ? Colors.red : Colors.green,
            ),
            const SizedBox(width: 8),
            Text(data.isSeizureDetected ? 'Seizure Event' : 'Normal Reading'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Status', data.status),
            _buildDetailRow('ECG', '${data.ecg} BPM'),
            _buildDetailRow(
                'Acceleration X', '${data.ax.toStringAsFixed(2)} m/s²'),
            _buildDetailRow(
                'Acceleration Y', '${data.ay.toStringAsFixed(2)} m/s²'),
            _buildDetailRow(
                'Acceleration Z', '${data.az.toStringAsFixed(2)} m/s²'),
            _buildDetailRow('Confidence', data.confidencePercent),
            _buildDetailRow('Timestamp', _formatTime(data.timestamp)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(value),
        ],
      ),
    );
  }

  void _showDetailedAnalytics(BuildContext context) {
    // Placeholder for detailed analytics screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Detailed analytics coming soon!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
