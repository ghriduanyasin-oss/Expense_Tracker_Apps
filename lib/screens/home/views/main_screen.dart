import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:fyp/enum/menu_action.dart';
// import 'package:fyp/data/data.dart';
import 'package:fyp/expense_repository.dart';
import 'package:fyp/screens/add_expense/blocs/bloc/bloc/create_default_expense_bloc.dart';
import 'package:fyp/screens/add_expense/blocs/bloc/create_expense_bloc.dart';
import 'package:fyp/screens/add_expense/blocs/bloc/get_category_bloc.dart';
import 'package:fyp/screens/add_expense/blocs/bloc_create_category/create_category_bloc.dart';
import 'package:fyp/screens/add_expense/views/default_expense.dart';
import 'package:fyp/screens/stats/list_view_today.dart';
import 'package:fyp/services/auth/bloc/auth_bloc.dart';
import 'package:fyp/services/auth/bloc/auth_event.dart';

import 'package:fyp/utilities/dialog/logout_dialog.dart';
import 'package:intl/intl.dart';
class MainScreen extends StatefulWidget {
  const MainScreen(this.expense, {super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
  final List<Expense> expense;
}

class _MainScreenState extends State<MainScreen> {
  final String _username = '';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  double _monthlyBudget = 2000.0; // Initialize with a default value

  @override
  void initState() {
    super.initState();
    // Sort the expenses by date in descending order
    widget.expense.sort((a, b) => b.date.compareTo(a.date));
    _loadMonthlyBudget();
    _addDefaultExpensesIfNeeded();
  }

  Future<void> _loadMonthlyBudget() async {
    DocumentSnapshot snapshot = await _firestore.collection('budgets').doc('monthlyBudget').get();
    if (snapshot.exists) {
      setState(() {
        _monthlyBudget = snapshot.get('amount') ?? 2000.0;
      });
    }
  }

  Future<void> _saveMonthlyBudget(double budget) async {
    await _firestore.collection('budgets').doc('monthlyBudget').set({
      'amount': budget,
    });
  }

  // Check if default expenses need to be added for the current month
  Future<void> _addDefaultExpensesIfNeeded() async {
    DateTime now = DateTime.now();
    DateTime firstDayOfMonth = DateTime(now.year, now.month, 1);

    QuerySnapshot snapshot = await _firestore
        .collection('expenses')
        .where('date', isGreaterThanOrEqualTo: firstDayOfMonth)
        .get();

    if (snapshot.docs.isEmpty) {
      QuerySnapshot defaultExpensesSnapshot = await _firestore.collection('default_expenses').get();
      for (var doc in defaultExpensesSnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['date'] = Timestamp.fromDate(DateTime(now.year, now.month, 1));
        await _firestore.collection('expenses').add(data);
      }
    }
  }

  // Filter expenses for the current month
  List<Expense> _filterExpensesByCurrentMonth(List<Expense> expenses) {
    DateTime now = DateTime.now();
    return expenses.where((expense) {
      return expense.date.month == now.month && expense.date.year == now.year;
    }).toList();
  }

  // Method to handle budget management
  Future<void> _manageBudget(BuildContext context) async {
    final TextEditingController budgetController = TextEditingController();

    return showDialog<void>(
      context: context,
      barrierDismissible: true, // user must tap button to close the dialog
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Manage Budget'),
          content: TextField(
            controller: budgetController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'Enter monthly budget',
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () async {
                double newBudget = double.tryParse(budgetController.text) ?? 2000.0;
                await _saveMonthlyBudget(newBudget);
                setState(() {
                  _monthlyBudget = newBudget;
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // Navigate to DefaultExpense screen
  void _navigateToDefaultExpense(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => CreateCategoryBloc(FirebaseExpenseRepo()),
            ),
            BlocProvider(
              create: (context) => GetCategoryBloc(FirebaseExpenseRepo())..add(GetCategory()),
            ),
            BlocProvider(
              create: (context) => CreateExpenseBloc(FirebaseExpenseRepo()),
            ),
            BlocProvider(
              create: (context) => CreateDefaultExpenseBloc(FirebaseExpenseRepo()),
            ),
          ],
          child: const DefaultExpense(),
        ),
      ),
    );
  }

  // Navigate to ListViewDaily screen for the current month
  void _navigateToListViewDaily(BuildContext context) {
    DateTime now = DateTime.now();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ListViewDaily(
          initialMonth: now.month,
          initialYear: now.year,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.yellow[700]),
                        ),
                        Icon(CupertinoIcons.person_fill,
                            color: Colors.yellow[900])
                      ],
                    ),
                    const SizedBox(
                      width: 8,
                    ),
                    Column(
                      children: [
                        Text(
                          'Welcome',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.outline),
                        ),
                        Text(
                          _username,
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.outline),
                        )
                      ],
                    ),
                  ],
                ),
                PopupMenuButton<MenuAction>(
                  onSelected: (value) async {
                    switch (value) {
                      case MenuAction.logout:
                        final shouldLogout = await showLogOutDialog(context);
                        if (shouldLogout) {
                          context.read<AuthBloc>().add(
                                const AuthEventLogOut(),
                              );
                        }
                        break;
                      case MenuAction.manageBudget:
                        await _manageBudget(context);
                        break;
                      case MenuAction.defaultExpense:
                        _navigateToDefaultExpense(context);
                        break;
                    }
                  },
                  itemBuilder: (context) {
                    return const [
                      PopupMenuItem<MenuAction>(
                        value: MenuAction.logout,
                        child: Text('Log out'),
                      ),
                      PopupMenuItem<MenuAction>(
                        value: MenuAction.manageBudget,
                        child: Text('Manage Budget'),
                      ),
                      PopupMenuItem<MenuAction>(
                        value: MenuAction.defaultExpense,
                        child: Text('Default Expense'),
                      ),
                    ];
                  },
                ),
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.width / 2,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.tertiary,
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                    transform: const GradientRotation(pi / 4),
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                        blurRadius: 7,
                        color: Colors.grey.shade400,
                        offset: const Offset(5, 5))
                  ]),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Budget Balance',
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<QuerySnapshot>(
                    stream: _firestore.collection('expenses').snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }

                      List<Expense> expenses = snapshot.data!.docs.map((doc) {
                        return Expense.fromDoc(doc.data() as Map<String, dynamic>);
                      }).toList();

                      // Filter expenses by current month
                      List<Expense> currentMonthExpenses =
                          _filterExpensesByCurrentMonth(expenses);

                      double totalExpenses = currentMonthExpenses.fold(
                          0.0, (sum, item) => sum + item.amount);

                      double budgetBalance = _monthlyBudget - totalExpenses;

                      return Text(
                        'RM ${budgetBalance.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 40,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 25,
                              height: 25,
                              decoration: const BoxDecoration(
                                  color: Colors.white30,
                                  shape: BoxShape.circle),
                              child: const Center(
                                child: Icon(
                                  CupertinoIcons.arrow_up,
                                  size: 12,
                                  color: Colors.greenAccent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              children: [
                                const Text(
                                  'Monthly Budget',
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w400),
                                ),
                                Text(
                                  'RM ${_monthlyBudget.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            )
                          ],
                        ),
                        Row(
                          children: [
                            Container(
                              width: 25,
                              height: 25,
                              decoration: const BoxDecoration(
                                  color: Colors.white30,
                                  shape: BoxShape.circle),
                              child: const Center(
                                child: Icon(
                                  CupertinoIcons.arrow_down,
                                  size: 12,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            StreamBuilder<QuerySnapshot>(
                                stream: _firestore
                                    .collection('expenses')
                                    .snapshots(),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) {
                                    return const Center(
                                        child: CircularProgressIndicator());
                                  }

                                  List<Expense> expenses =
                                      snapshot.data!.docs.map((doc) {
                                    return Expense.fromDoc(
                                        doc.data() as Map<String, dynamic>);
                                  }).toList();

                                  // Filter expenses by current month
                                  List<Expense> currentMonthExpenses =
                                      _filterExpensesByCurrentMonth(expenses);

                                  double totalAmount = currentMonthExpenses.fold(
                                      0.0, (sum, item) => sum + item.amount);

                                  return Column(
                                    children: [
                                      const Text(
                                        'Expense',
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w400),
                                      ),
                                      Text(
                                        'RM${totalAmount.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  );
                                })
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Transaction',
                  style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold),
                ),
                ElevatedButton(
                  onPressed: () {
                    _navigateToListViewDaily(context); // Update to navigate to ListViewDaily with current month
                  },
                  child: Text(
                    'View All',
                    style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.outline,
                        fontWeight: FontWeight.w400),
                  ),
                )
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('expenses').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  List<Expense> expenses =
                      snapshot.data!.docs.map((doc) {
                    return Expense.fromDoc(
                        doc.data() as Map<String, dynamic>);
                  }).toList();

                  // Sort expenses by date in descending order
                  expenses.sort((a, b) => b.date.compareTo(a.date));

                  return ListView.builder(
                    itemCount: expenses.length,
                    itemBuilder: (context, int i) {
                      return Dismissible(
                        key: Key(expenses[i].expenseId),
                        direction: DismissDirection.endToStart,
                        onDismissed: (direction) async {
                          await FirebaseExpenseRepo().deleteExpense(expenses[i].expenseId);
                          setState(() {
                            expenses.removeAt(i);
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Expense deleted")),
                          );
                        },
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Container(
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            width: 50,
                                            height: 50,
                                            decoration: BoxDecoration(
                                              color: Color(
                                                  expenses[i].category.color),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          Icon(expenses[i].category
                                              .getIconData()),
                                        ],
                                      ),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            expenses[i].category.name,
                                            style: TextStyle(
                                                fontSize: 18,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurface,
                                                fontWeight: FontWeight.w500),
                                          ),
                                          Text(
                                        expenses[i].note,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                                
                                            fontWeight: FontWeight.w500),
                                      ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        "RM${expenses[i].amount.toStringAsFixed(2)}",
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                            fontWeight: FontWeight.w400),
                                      ),
                                      Text(
                                        DateFormat('dd/MM/yyyy')
                                            .format(expenses[i].date),
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                            fontWeight: FontWeight.w400),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}