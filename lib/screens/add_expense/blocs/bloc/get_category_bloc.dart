import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:fyp/expense_repository.dart';

part 'get_category_event.dart';
part 'get_category_state.dart';

class GetCategoryBloc extends Bloc<GetCategoryEvent, GetCategoryState> {
  ExpenseRepository expenseRepository;

  GetCategoryBloc(this.expenseRepository) : super(GetCategoryInitial()) {
    on<GetCategoryEvent>((event, emit) async{
      emit(GetCategoryLoading());
      try {
        List<Category> categorie = await expenseRepository.getCategory();
        emit(GetCategorySuccess(categorie));
      } catch (e) {
        emit(GetCategoryFailure());
      }
    });
  }
}
