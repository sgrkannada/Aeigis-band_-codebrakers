import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

/// Acceleration Chart Widget
/// Displays real-time accelerometer data for X, Y, Z axes
class AccelerationChart extends StatelessWidget {
  final List<double> axData;
  final List<double> ayData;
  final List<double> azData;

  const AccelerationChart({
    super.key,
    required this.axData,
    required this.ayData,
    required this.azData,
  });

  @override
  Widget build(BuildContext context) {
    if (axData.isEmpty || ayData.isEmpty || azData.isEmpty) {
      return Center(
        child: Text(
          'Waiting for accelerometer data...',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      );
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: 5,
          verticalInterval: 10,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: Colors.grey.shade300, strokeWidth: 0.5);
          },
          getDrawingVerticalLine: (value) {
            return FlLine(color: Colors.grey.shade300, strokeWidth: 0.5);
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 20,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}s',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 5,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toStringAsFixed(1),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey.shade300),
        ),
        minX: 0,
        maxX: axData.length.toDouble() - 1,
        minY: -15,
        maxY: 15,
        lineBarsData: [
          // X-axis data
          LineChartBarData(
            spots: axData.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value);
            }).toList(),
            isCurved: true,
            color: Colors.orange,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          ),
          // Y-axis data
          LineChartBarData(
            spots: ayData.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value);
            }).toList(),
            isCurved: true,
            color: Colors.purple,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          ),
          // Z-axis data
          LineChartBarData(
            spots: azData.asMap().entries.map((e) {
              return FlSpot(e.key.toDouble(), e.value);
            }).toList(),
            isCurved: true,
            color: Colors.teal,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          ),
        ],
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            tooltipBgColor: Colors.black87,
            getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
              return touchedBarSpots.map((barSpot) {
                String axis = '';
                Color color = Colors.white;

                if (barSpot.barIndex == 0) {
                  axis = 'X';
                  color = Colors.orange;
                } else if (barSpot.barIndex == 1) {
                  axis = 'Y';
                  color = Colors.purple;
                } else if (barSpot.barIndex == 2) {
                  axis = 'Z';
                  color = Colors.teal;
                }

                return LineTooltipItem(
                  '$axis: ${barSpot.y.toStringAsFixed(2)} m/s²',
                  TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}
