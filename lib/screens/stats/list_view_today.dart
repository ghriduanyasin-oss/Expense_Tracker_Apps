import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fyp/expense_repository.dart';
import 'package:fyp/screens/stats/chart.dart';
import 'package:intl/intl.dart';

class ListViewDaily extends StatefulWidget {
  final int initialMonth;
  final int initialYear;

  const ListViewDaily({super.key, required this.initialMonth, required this.initialYear});

  @override
  _ListViewDailyState createState() => _ListViewDailyState();
}

class _ListViewDailyState extends State<ListViewDaily> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  TabController? _tabController;
  List<String> months = [];

  @override
  void initState() {
    super.initState();
    _fetchExpenses();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _fetchExpenses() async {
    final snapshot = await _firestore.collection('expenses').get();
    List<Expense> expenses = snapshot.docs.map((doc) {
      return Expense.fromDoc(doc.data() as Map<String, dynamic>);
    }).toList();

    Map<String, List<Expense>> monthlyExpenses = _groupExpensesByMonth(expenses);

    setState(() {
      months = monthlyExpenses.keys.toList();
      _tabController = TabController(length: months.length, vsync: this);

      // Set initial tab to the current month
      String currentMonth = DateFormat('yyyy-MM').format(DateTime(widget.initialYear, widget.initialMonth));
      int initialIndex = months.indexOf(currentMonth);
      if (initialIndex != -1) {
        _tabController?.animateTo(initialIndex);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Total Expenses'),
        bottom: months.isNotEmpty
            ? TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: months.map((month) => Tab(text: DateFormat('MMMM yyyy').format(DateTime.parse('$month-01')))).toList(),
              )
            : null,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: months.isNotEmpty
            ? TabBarView(
                controller: _tabController,
                children: months.map((month) {
                  return StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection('expenses')
                        .where('date', isGreaterThanOrEqualTo: DateTime.parse('$month-01'))
                        .where('date', isLessThan: DateTime.parse('$month-01').add(Duration(days: DateTime(DateTime.parse('$month-01').year, DateTime.parse('$month-01').month + 1, 0).day)))
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      List<Expense> expenses = snapshot.data!.docs.map((doc) {
                        return Expense.fromDoc(doc.data() as Map<String, dynamic>);
                      }).toList();

                      Map<String, double> dailyExpenses = _calculateDailyExpenses(expenses);
                      Map<String, double> categoryExpenses = _calculateCategoryExpenses(expenses);

                      return Column(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              itemCount: dailyExpenses.length,
                              itemBuilder: (context, index) {
                                String date = dailyExpenses.keys.elementAt(index);
                                double totalAmount = dailyExpenses[date]!;
                                return ListTile(
                                  title: Text('Date: $date'),
                                  subtitle: Text('Total: RM ${totalAmount.toStringAsFixed(2)}'),
                                );
                              },
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BarChartScreen(
                                    dailyData: dailyExpenses,
                                    categoryData: categoryExpenses,
                                    monthLabel: DateFormat('MMMM yyyy').format(DateTime.parse('$month-01')),
                                  ),
                                ),
                              );
                            },
                            child: const Text('View Bar Chart'),
                          ),
                        ],
                      );
                    },
                  );
                }).toList(),
              )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Map<String, List<Expense>> _groupExpensesByMonth(List<Expense> expenses) {
    Map<String, List<Expense>> monthlyExpenses = {};

    for (var expense in expenses) {
      String month = DateFormat('yyyy-MM').format(expense.date);
      if (monthlyExpenses.containsKey(month)) {
        monthlyExpenses[month]!.add(expense);
      } else {
        monthlyExpenses[month] = [expense];
      }
    }

    // Sort the map by month in ascending order
    var sortedEntries = monthlyExpenses.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Map<String, List<Expense>>.fromEntries(sortedEntries);
  }

  Map<String, double> _calculateDailyExpenses(List<Expense> expenses) {
    Map<String, double> dailyExpenses = {};

    for (var expense in expenses) {
      String date = DateFormat('yyyy-MM-dd').format(expense.date);
      if (dailyExpenses.containsKey(date)) {
        dailyExpenses[date] = dailyExpenses[date]! + expense.amount;
      } else {
        dailyExpenses[date] = expense.amount;
      }
    }

    // Sort the map by date in ascending order
    var sortedEntries = dailyExpenses.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Map<String, double>.fromEntries(sortedEntries);
  }

  Map<String, double> _calculateCategoryExpenses(List<Expense> expenses) {
    Map<String, double> categoryExpenses = {};

    for (var expense in expenses) {
      String category = expense.category.name;
      if (categoryExpenses.containsKey(category)) {
        categoryExpenses[category] = categoryExpenses[category]! + expense.amount;
      } else {
        categoryExpenses[category] = expense.amount;
      }
    }

    return categoryExpenses;
  }
}