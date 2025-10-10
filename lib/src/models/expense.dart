import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fyp/expense_repository.dart';

class Expense {
  String expenseId;
  String note;
  Category category;
  DateTime date;
  double amount;

  Expense ({
    required this.expenseId,
    required this.note,
    required this.category,
    required this.date,
    required this.amount,
  });

  static final empty = Expense(
  expenseId: '', 
  note: '', 
  category: Category.empty, 
  date: DateTime.now(), 
  amount: 0
  );

  ExpenseEntities toEntity() {
    return ExpenseEntities(
      expenseId: expenseId,
      note: note,
      category: category,
      date: date,
      amount: amount,
    );
  }

  static Expense formEntity(ExpenseEntities entity) {
    return Expense(
      expenseId: entity.expenseId,
      note: entity.note,
      category: entity.category,
      date: entity.date,
      amount: entity.amount,
    );
  }

  factory Expense.fromDoc(Map<String, dynamic> doc) {
    return Expense(
      expenseId: doc['expenseId'],
      note: doc['note'],
      category: Category.fromMap((doc['category']) as Map<String, dynamic>),
      date: (doc['date'] as Timestamp).toDate(),
      amount: doc['amount'].toDouble(),
    );
  }

  Map<String, dynamic> toDoc() {
    return {
      'expenseId': expenseId,
      'note': note,
      'category': category.toMap(),
      'date': date,
      'amount': amount,
    };
  }
}



