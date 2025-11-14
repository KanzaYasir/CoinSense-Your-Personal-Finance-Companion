import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  Map<String, double> categoryTotals = {};
  bool isLoading = true;
  String selectedCurrency = "\$";
  String selectedRange = 'Monthly';
  StreamSubscription<QuerySnapshot>? _expenseSub;

  // Pie chart animation controller
  late AnimationController _animationController;
  late Animation<double> _animation;

  final List<Color> chartColors = const [
    Color(0xFF42A5F5),
    Color(0xFF66BB6A),
    Color(0xFFFFCA28),
    Color(0xFFAB47BC),
    Color(0xFFFF7043),
    Color(0xFF26C6DA),
    Color(0xFFEC407A),
    Color(0xFF9CCC65),
    Color(0xFFFFA726),
    Color(0xFF29B6F6),
  ];

  @override
  void initState() {
    super.initState();
    _animationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _animation = CurvedAnimation(
        parent: _animationController, curve: Curves.easeOutCubic);
    fetchUserCurrencyAndListen();
  }

  @override
  void dispose() {
    _expenseSub?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> fetchUserCurrencyAndListen() async {
    setState(() => isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final userDoc =
          await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final currency = userDoc.data()?['selectedCurrency'] as String?;
      if (currency != null && currency.isNotEmpty) {
        selectedCurrency = currency;
      }

      listenCategoryTotals();
    } catch (e) {
      debugPrint("Error fetching currency: $e");
      setState(() => isLoading = false);
    }
  }

  void listenCategoryTotals() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DateTime startDate;
    if (selectedRange == 'Weekly') {
      startDate = DateTime.now().subtract(const Duration(days: 7));
    } else if (selectedRange == 'Monthly') {
      startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
    } else {
      startDate = DateTime(DateTime.now().year, 1, 1);
    }

    _expenseSub?.cancel();
    _expenseSub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('expenses')
        .where('dateTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .snapshots()
        .listen((snapshot) {
      Map<String, double> totals = {};
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final category = (data['category'] as String?) ?? 'Other';
        final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
        totals[category] = (totals[category] ?? 0) + amount;
      }

      setState(() {
        categoryTotals = totals;
        isLoading = false;
      });

      _animationController.forward(from: 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalAmount = categoryTotals.values.fold(0.0, (a, b) => a + b);

    return Scaffold(

      backgroundColor: const Color(0xFFF5F5F5),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepOrange))
          : categoryTotals.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.pie_chart_outline, size: 60, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        "No expenses recorded yet.",
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Filter dropdown
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: DropdownButtonFormField<String>(
                        value: selectedRange,
                        decoration: InputDecoration(
                          labelText: "Filter",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: ['Weekly', 'Monthly', 'Yearly']
                            .map((range) => DropdownMenuItem(
                                  value: range,
                                  child: Text(range),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => selectedRange = value);
                            listenCategoryTotals();
                          }
                        },
                      ),
                    ),

                    // Pie chart card
                    if (categoryTotals.isNotEmpty)
                      Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 4,
                        child: SizedBox(
                          height: 300,
                          child: Column(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Center(
                                  child: AnimatedBuilder(
                                    animation: _animation,
                                    builder: (context, child) {
                                      return CustomPieChart(
                                        data: categoryTotals,
                                        chartColors: chartColors,
                                        animationValue: _animation.value,
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: ListView(
                                    shrinkWrap: true,
                                    children: categoryTotals.entries.map((entry) {
                                      final color = chartColors[
                                          categoryTotals.keys
                                                  .toList()
                                                  .indexOf(entry.key) %
                                              chartColors.length];
                                      final percent = totalAmount == 0
                                          ? 0
                                          : (entry.value / totalAmount) * 100;

                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 4),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 16,
                                              height: 16,
                                              decoration: BoxDecoration(
                                                color: color,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                "${entry.key} (${percent.toStringAsFixed(1)}%)",
                                                style: const TextStyle(
                                                    fontSize: 14),
                                              ),
                                            ),
                                            Text(
                                              "$selectedCurrency${entry.value.toStringAsFixed(2)}",
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),

                    // List of categories
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async => listenCategoryTotals(),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: categoryTotals.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final category = categoryTotals.keys.elementAt(index);
                            final total = categoryTotals[category]!;
                            final color = chartColors[
                                categoryTotals.keys.toList().indexOf(category) %
                                    chartColors.length];

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black12.withOpacity(0.05),
                                      blurRadius: 6,
                                      offset: const Offset(0, 4)),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 16,
                                        height: 16,
                                        decoration: BoxDecoration(
                                          color: color,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        category,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    "$selectedCurrency${total.toStringAsFixed(2)}",
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.redAccent),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

// ---------- PIE CHART ----------
class CustomPieChart extends StatelessWidget {
  final Map<String, double> data;
  final List<Color> chartColors;
  final double animationValue;

  const CustomPieChart({
    super.key,
    required this.data,
    required this.chartColors,
    this.animationValue = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final total = data.values.fold(0.0, (a, b) => a + b);
    return CustomPaint(
      size: const Size(200, 200),
      painter: PieChartPainter(data, total, chartColors, animationValue),
    );
  }
}

class PieChartPainter extends CustomPainter {
  final Map<String, double> data;
  final double total;
  final List<Color> chartColors;
  final double animationValue;

  PieChartPainter(this.data, this.total, this.chartColors, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    double startRadian = -pi / 2;
    final radius = min(size.width, size.height) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..style = PaintingStyle.fill;

    final categories = data.keys.toList();

    for (int i = 0; i < categories.length; i++) {
      final value = data[categories[i]]!;
      final sweep = total == 0 ? 0.0 : (value / total) * 2 * pi * animationValue;
      paint.color = chartColors[i % chartColors.length];

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startRadian,
        sweep,
        true,
        paint,
      );

      startRadian += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
