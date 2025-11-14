import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  // Example category expense data
  final List<Map<String, dynamic>> categories = const [
    {"name": "Food", "total": 300},
    {"name": "Transport", "total": 150},
    {"name": "Entertainment", "total": 100},
    {"name": "Shopping", "total": 80},
    {"name": "Other", "total": 50},
  ];

  // Example weekly expense data
  final Map<String, double> weeklyExpenses = const {
    "Mon": 50,
    "Tue": 70,
    "Wed": 40,
    "Thu": 90,
    "Fri": 60,
    "Sat": 100,
    "Sun": 50,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Analytics", style: TextStyle(color: Colors.white),),
        backgroundColor: Colors.black87,
          iconTheme: const IconThemeData(
    color: Colors.white, // sets back arrow color
  ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Spending by Category Chart
            const Text(
              "Spending by Category",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Container(
              height: 400, // Bigger container
              decoration: BoxDecoration(
                color: Colors.black12.withOpacity(0.03),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(16),
              child: PieChart(
                PieChartData(
                  sections: categories.map((category) {
                    final color = _getColor(category["name"]);
                    return PieChartSectionData(
                      value: category["total"].toDouble(),
                      title:
                          "${category["name"]}\n\$${category["total"].toInt()}",
                      color: color,
                      radius: 120, // Much larger radius
                      titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    );
                  }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 0, // Full pie (not donut)
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Weekly Expenses Bar Chart
            const Text(
              "Expenses per Week",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Container(
              height: 250,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black12.withOpacity(0.03),
                borderRadius: BorderRadius.circular(12),
              ),
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          final days = weeklyExpenses.keys.toList();
                          if (index >= 0 && index < days.length) {
                            return Text(days[index],
                                style: const TextStyle(fontSize: 12));
                          }
                          return const Text("");
                        },
                        reservedSize: 28,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 20,
                      ),
                    ),
                  ),
                  barGroups: weeklyExpenses.entries
                      .mapIndexed((index, entry) => BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: entry.value,
                                color: Colors.black87,
                                width: 18,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ],
                          ))
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Color mapping for categories
  Color _getColor(String category) {
    switch (category) {
      case "Food":
        return Colors.orange;
      case "Transport":
        return Colors.blue;
      case "Entertainment":
        return Colors.purple;
      case "Shopping":
        return Colors.green;
      case "Other":
        return Colors.grey;
      default:
        return Colors.black87;
    }
  }
}

// Helper extension for map iteration with index
extension MapIndexed<E> on Iterable<E> {
  Iterable<T> mapIndexed<T>(T Function(int index, E e) f) {
    int index = 0;
    return map((e) => f(index++, e));
  }
}
