import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:fyp/expense_repository.dart';



part 'get_expenses_event.dart';
part 'get_expenses_state.dart';


class GetExpensesBloc extends Bloc<GetExpensesEvent, GetExpensesState> {
  ExpenseRepository expenseRepository;

  GetExpensesBloc(this.expenseRepository) : super(GetExpensesInitial()) {
    on<GetExpensesEvent>((event, emit)  async {
      emit(GetExpensesLoading());
      try{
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
      String dateKey = expense.date.toString(); // You need to convert date to string or use some other suitable key
      if (dailyExpenses.containsKey(dateKey)) {
        dailyExpenses[dateKey] = dailyExpenses[dateKey]! + expense.amount;
      } else {
        dailyExpenses[dateKey] = expense.amount.toDouble();
      }
    }

    return dailyExpenses;
  }
}