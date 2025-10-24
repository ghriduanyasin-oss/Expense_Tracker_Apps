import 'dart:math';


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fyp/expense_repository.dart';

class FirebaseExpenseRepo implements ExpenseRepository {
  final categoryCollection = FirebaseFirestore.instance.collection('categories');
  final expenseCollection = FirebaseFirestore.instance.collection('expenses');
  final defaultExpenseCollection = FirebaseFirestore.instance.collection('default_expenses');

  @override
  Future<void> createCategory(Category category) async {
    try {
      await categoryCollection.doc(category.categoryId).set(category.toMap());
    } catch (e) {
      log(e.toString() as num);
      rethrow;
    }
  }

  @override
  Future<List<Category>> getCategory() async {
    try {
      return await categoryCollection.get().then((value) =>
          value.docs.map((e) => Category.fromMap(e.data())).toList());
    } catch (e) {
      log(e.toString() as num);
      rethrow;
    }
  }

  @override
  Future<void> createExpense(Expense expense) async {
    try {
      await expenseCollection.doc(expense.expenseId).set(expense.toEntity().toDocument());
    } catch (e) {
      log(e.toString() as num);
      rethrow;
    }
  }

   @override
  Future<void> createDefaultExpense(Expense expense) async {
    try {
      await defaultExpenseCollection.doc(expense.expenseId).set(expense.toEntity().toDocument());
    } catch (e) {
      log(e.toString() as num);
      rethrow;
    }
  }

  @override
  Future<List<Expense>> getExpenses() async {
    try {
      List<Expense> expenses = await expenseCollection.get().then((value) =>
          value.docs.map((e) => Expense.fromDoc(e.data())).toList());

      List<Expense> defaultExpenses = await defaultExpenseCollection.get().then((value) =>
          value.docs.map((e) => Expense.fromDoc(e.data())).toList());

      // Combine both lists and add default expenses if needed
      expenses = await _addDefaultExpensesIfNeeded(expenses, defaultExpenses);
      return expenses;
    } catch (e) {
      log(e.toString() as num);
      rethrow;
    }
  }

  Future<List<Expense>> _addDefaultExpensesIfNeeded(List<Expense> expenses, List<Expense> defaultExpenses) async {
    DateTime now = DateTime.now();
    String currentMonth = '${now.year}-${now.month}';

    bool hasCurrentMonthExpenses = expenses.any((expense) =>
        '${expense.date.year}-${expense.date.month}' == currentMonth);

    if (!hasCurrentMonthExpenses) {
      for (var defaultExpense in defaultExpenses) {
        defaultExpense.date = DateTime(now.year, now.month, defaultExpense.date.day);

        // Check if this default expense already exists for the current month
        final querySnapshot = await expenseCollection
            .where('expenseId', isEqualTo: defaultExpense.expenseId)
            .where('date', isGreaterThanOrEqualTo: DateTime(now.year, now.month, 1))
            .where('date', isLessThanOrEqualTo: DateTime(now.year, now.month + 1, 0))
            .get();

        if (querySnapshot.docs.isEmpty) {
          await expenseCollection.doc(defaultExpense.expenseId).set(defaultExpense.toEntity().toDocument());
          expenses.add(defaultExpense);
        }
      }
    }

    return expenses;
  }

  Future<void> deleteExpense(String expenseId) async {
    try {
      await expenseCollection.doc(expenseId).delete();
      final defaultExpenseDoc = await defaultExpenseCollection.doc(expenseId).get();
      if (defaultExpenseDoc.exists) {
        await defaultExpenseCollection.doc(expenseId).delete();
      }
    } catch (e) {
      log(e.toString() as num);
      rethrow;
    }
  }
}