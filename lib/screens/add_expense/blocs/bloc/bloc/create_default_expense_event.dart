part of 'create_default_expense_bloc.dart';

sealed class CreateDefaultExpenseEvent extends Equatable {
  const CreateDefaultExpenseEvent();

  @override
  List<Object> get props => [];
}

class CreateDefultExpense extends CreateDefaultExpenseEvent {
   final Expense expense;

  const CreateDefultExpense(this.expense);

@override
  List<Object> get props => [expense];

}
