import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fyp/expense_repository.dart';
import 'package:intl/intl.dart';

class BarChartMonthly extends StatefulWidget {
  const BarChartMonthly({super.key});

  @override
  _BarChartMonthlyState createState() => _BarChartMonthlyState();
}

class _BarChartMonthlyState extends State<BarChartMonthly> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Map<String, double> monthlyData = {};

  @override
  void initState() {
    super.initState();
    _fetchMonthlyExpenses();
  }

  Future<void> _fetchMonthlyExpenses() async {
    final snapshot = await _firestore.collection('expenses').get();
    List<Expense> expenses = snapshot.docs.map((doc) {
      return Expense.fromDoc(doc.data() as Map<String, dynamic>);
    }).toList();

    Map<String, double> monthlyExpenses = _calculateMonthlyExpenses(expenses);

    setState(() {
      monthlyData = monthlyExpenses;
    });
  }

  Map<String, double> _calculateMonthlyExpenses(List<Expense> expenses) {
    Map<String, double> monthlyExpenses = {};

    for (var expense in expenses) {
      String month = DateFormat('yyyy-MM').format(expense.date);
      if (monthlyExpenses.containsKey(month)) {
        monthlyExpenses[month] = monthlyExpenses[month]! + expense.amount;
      } else {
        monthlyExpenses[month] = expense.amount;
      }
    }

    // Sort the map by month in ascending order
    var sortedEntries = monthlyExpenses.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Map<String, double>.fromEntries(sortedEntries);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Expenses'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: monthlyData.isNotEmpty
            ? _buildBarChart(context)
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildBarChart(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height * 0.7, // Increased height for a longer container
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: monthlyData.values.reduce((a, b) => a > b ? a : b) + 10,
            gridData: const FlGridData(
              show: false,
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                tooltipPadding: const EdgeInsets.all(8),
                tooltipMargin: 8,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    '${monthlyData.keys.elementAt(group.x.toInt())}\n',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: 'RM ${rod.toY.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.yellow,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final date = DateFormat('yyyy-MM').parse(monthlyData.keys.elementAt(value.toInt()));
                    final month = DateFormat('MMM').format(date);
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        month,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    );
                  },
                  reservedSize: 28,
                ),
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: const Border(
                bottom: BorderSide(color: Colors.grey, width: 1),
              ),
            ),
            barGroups: monthlyData.entries.map((entry) {
              int index = monthlyData.keys.toList().indexOf(entry.key);
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: entry.value,
                    gradient: const LinearGradient(
                      colors: [Colors.blue, Colors.lightBlueAccent],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                    width: 30, // Increase the width of the bars
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ), // Add circular shape only to the top of the bars
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: monthlyData.values.reduce((a, b) => a > b ? a : b) + 10,
                      color: Colors.grey[200]!,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}