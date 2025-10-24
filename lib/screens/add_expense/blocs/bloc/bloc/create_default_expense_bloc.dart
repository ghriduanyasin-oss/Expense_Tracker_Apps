import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:fyp/expense_repository.dart';

part 'create_default_expense_event.dart';
part 'create_default_expense_state.dart';

class CreateDefaultExpenseBloc extends Bloc<CreateDefaultExpenseEvent, CreateDefaultExpenseState> {
  final ExpenseRepository expenseRepository;

  CreateDefaultExpenseBloc(this.expenseRepository) : super(CreateDefaultExpenseInitial()) {
    
       on<CreateDefultExpense>((event, emit) async {
      emit(CreateDefaultExpenseLoading());
      try {
        await expenseRepository.createDefaultExpense(event.expense);
        emit(CreateDefaultExpenseSuccess());
      } catch (e) {
        emit(CreateDefaultExpenseFailure());
      }
    
    });
    
  }
}
