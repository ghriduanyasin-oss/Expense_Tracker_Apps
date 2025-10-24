import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:fyp/expense_repository.dart';
import 'package:intl/intl.dart';  // Import intl package for date formatting

part 'get_expenses_event.dart';
part 'get_expenses_state.dart';

class GetExpensesBloc extends Bloc<GetExpensesEvent, GetExpensesState> {
  final ExpenseRepository expenseRepository;

  GetExpensesBloc(this.expenseRepository) : super(GetExpensesInitial()) {
    on<GetExpensesEvent>((event, emit) async {
      emit(GetExpensesLoading());
      try {
        List<Expense> expense = await expenseRepository.getExpenses();
        
        Map<String, double> dailyExpenses = calculateDailyExpenses(expense);

        emit(GetExpensesSuccess(expense, dailyExpenses));
      } catch (e) {
        emit(GetExpensesFailure());
      }
    });
  }

  Map<String, double> calculateDailyExpenses(List<Expense> expenses) {
    Map<String, double> dailyExpenses = {};

    for (var expense in expenses) {
      // ignore: unnecessary_null_comparison
      if (expense.date == null) continue;  // Skip invalid expenses

      // Format the date to "yyyy-MM-dd" to avoid discrepancies between dates
      String dateKey = DateFormat('yyyy-MM-dd').format(expense.date);

      if (dailyExpenses.containsKey(dateKey)) {
        dailyExpenses[dateKey] = dailyExpenses[dateKey]! + expense.amount;
      } else {
        dailyExpenses[dateKey] = expense.amount.toDouble();
      }
    }

    return dailyExpenses;
  }
}