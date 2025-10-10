part of 'create_default_expense_bloc.dart';

sealed class CreateDefaultExpenseState extends Equatable {
  const CreateDefaultExpenseState();
  
  @override
  List<Object> get props => [];
}

final class CreateDefaultExpenseInitial extends CreateDefaultExpenseState {}
final class CreateDefaultExpenseFailure extends CreateDefaultExpenseState {}
final class CreateDefaultExpenseLoading extends CreateDefaultExpenseState {}
final class CreateDefaultExpenseSuccess extends CreateDefaultExpenseState {}
