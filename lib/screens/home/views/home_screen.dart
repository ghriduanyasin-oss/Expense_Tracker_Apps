import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fyp/expense_repository.dart';
import 'package:fyp/screens/add_expense/blocs/bloc/create_expense_bloc.dart';
import 'package:fyp/screens/add_expense/blocs/bloc/get_category_bloc.dart';
import 'package:fyp/screens/add_expense/blocs/bloc_create_category/create_category_bloc.dart';
import 'package:fyp/screens/add_expense/views/add_expense.dart';
import 'package:fyp/screens/home/bloc/bloc/get_expenses_bloc.dart';

import 'package:fyp/screens/home/views/main_screen.dart';
import 'package:fyp/screens/stats/category_divide.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  late Color selectedItem = Theme.of(context).colorScheme.primary;
  Color unselectedItem = Colors.grey;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetExpensesBloc, GetExpensesState>(
      builder: (context, state) {
        if (state is GetExpensesSuccess) {
          return Scaffold(
              bottomNavigationBar: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(30)),
                child: BottomNavigationBar(
                  onTap: (value) {
                    setState(() {
                      index = value;
                    });
                  },
                  showSelectedLabels: false,
                  showUnselectedLabels: false,
                  elevation: 3,
                  items: [
                    BottomNavigationBarItem(
                        icon: Icon(CupertinoIcons.home,
                            color: index == 0 ? selectedItem : unselectedItem),
                        label: 'Home'),
                    BottomNavigationBarItem(
                        icon: Icon(CupertinoIcons.graph_square_fill,
                            color: index == 1 ? selectedItem : unselectedItem),
                        label: 'Stats')
                  ],
                ),
              ),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerDocked,
              floatingActionButton: FloatingActionButton(
                onPressed: () async {
                  Expense? newExpense = await Navigator.push(
                    context,
                    MaterialPageRoute<Expense>(
                      builder: (BuildContext context) => MultiBlocProvider(
                        providers: [
                          BlocProvider(
                            create: (context) =>
                                CreateCategoryBloc(FirebaseExpenseRepo()),
                          ),
                          BlocProvider(
                              create: (context) =>
                                  GetCategoryBloc(FirebaseExpenseRepo())
                                    ..add(GetCategory())),
                          BlocProvider(
                            create: (context) =>
                                CreateExpenseBloc(FirebaseExpenseRepo()),
                          ),
                        ],
                        child: const AddExpense(),
                      ),
                    ),
                  );

                  if (newExpense != null) {
                    setState(() {
                      state.expense.add(newExpense);
                    });
                  }
                },
                shape: const CircleBorder(),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.secondary,
                        Theme.of(context).colorScheme.tertiary,
                      ],
                      transform: const GradientRotation(pi / 4),
                    ),
                  ),
                  child: const Icon(CupertinoIcons.add),
                ),
              ),
              body: index == 0
                  ? MainScreen(state.expense)
                  // : StatScreen(dailyExpenses: state.dailyExpenses))
                  : const BarChartMonthly());
        } else {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
      },
    );
  }
}