import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fyp/expense_repository.dart';

class ExpenseEntities {
  String expenseId;
  String note;
  Category category;
  DateTime date;
  double amount;

  ExpenseEntities ({
   required this.expenseId,
    required this.note,
    required this.category,
    required this.date,
    required this.amount,
});

Map<String, Object?> toDocument() {
  return {
    'expenseId': expenseId,
      'note': note,
      'category': category.toMap(),
      'date': date,
      'amount': amount,
  };
}

static ExpenseEntities fromDocument(Map<String, dynamic> doc) {
  return ExpenseEntities(
    expenseId: doc['expenseId'],
      note: doc['note'] ,
      category: Category.fromMap((doc['category']) as Map<String, dynamic>),
      date: (doc['date'] as Timestamp).toDate(),
      amount: doc['amount'].toDouble(),
    );
}

}