

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:fyp/expense_repository.dart';
import 'package:fyp/screens/add_expense/blocs/bloc/bloc/create_default_expense_bloc.dart';
import 'package:fyp/screens/add_expense/blocs/bloc/create_expense_bloc.dart';
import 'package:fyp/screens/add_expense/blocs/bloc/get_category_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';



class DefaultExpense extends StatefulWidget {
  const DefaultExpense({super.key});

  @override
  State<DefaultExpense> createState() => _DefaultExpenseState();
}

class _DefaultExpenseState extends State<DefaultExpense> {
  TextEditingController expenseController = TextEditingController();
  TextEditingController noteController = TextEditingController();
  TextEditingController categoryController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  DateTime selectDate = DateTime.now();
  late Expense expense;
  bool isLoading = false;

  @override
  void initState() {
    dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    expense = Expense.empty;
    expense.expenseId = const Uuid().v1();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Default Expense'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: BlocListener<CreateExpenseBloc, CreateExpenseState>(
        listener: (context, state) {
          if (state is CreateExpenseSuccess) {
            Navigator.pop(context, expense);
          } else if (state is CreateExpenseLoading) {
            setState(() {
              isLoading = true;
            });
          }
        },
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: BlocBuilder<GetCategoryBloc, GetCategoryState>(
                builder: (context, state) {
                  if (state is GetCategorySuccess) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'Add Default Expense',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
                        ),
                        
                        
                        const SizedBox(
                          height: 32,
                        ),
                       SizedBox(
                          width: MediaQuery.of(context).size.width * 0.7,
                          child: TextFormField(
                            controller: expenseController,
                            keyboardType: TextInputType.number,
                            textAlignVertical: TextAlignVertical.center,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              prefix: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'RM',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w400,
                                  ),
                                   
                                ),
                               
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          child: TextField(
                            controller: noteController,
                            textAlignVertical: TextAlignVertical.center,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              prefixIcon: const Icon(
                                FontAwesomeIcons.noteSticky,
                                size: 16,
                                color: Colors.grey,
                              ),
                              hintText: 'Note',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance.collection('categories').snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const Center(child: CircularProgressIndicator());
                            }

                            List<Category> categories = snapshot.data!.docs.map((doc) {
                              return Category.fromMap(doc.data() as Map<String, dynamic>);
                            }).toList();

                            return Column(
                              children: [
                                TextFormField(
                                  controller: categoryController,
                                  textAlignVertical: TextAlignVertical.center,
                                  readOnly: true,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: expense.category == Category.empty ? Colors.white : Color(expense.category.color),
                                    prefixIcon: expense.category == Category.empty
                                        ? const Icon(Icons.list, size: 16, color: Colors.grey)
                                        : Icon(expense.category.getIconData()),
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        // getCategoryCreation(context);
                                        setState(() {});
                                      },
                                      icon: const Icon(
                                        FontAwesomeIcons.plus,
                                        size: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    hintText: 'Category',
                                    border: const OutlineInputBorder(
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                                Container(
                                  height: 200,
                                  width: MediaQuery.of(context).size.width,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: ListView.builder(
                                      itemCount: categories.length,
                                      itemBuilder: (context, index) {
                                        final category = categories[index];
                                        final IconData iconData = category.getIconData();

                                        return GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              expense.category = category;
                                              categoryController.text = expense.category.name;
                                            });
                                          },
                                          child: Card(
                                            child: ListTile(
                                              leading: Icon(iconData),
                                              title: Text(category.name),
                                              tileColor: Color(category.color),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: dateController,
                          textAlignVertical: TextAlignVertical.center,
                          readOnly: true,
                          onTap: () async {
                            DateTime? newDate = await showDatePicker(
                              context: context,
                              initialDate: expense.date,
                              firstDate: DateTime.now().add(const Duration(days: -365)),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (newDate != null) {
                              setState(() {
                                dateController.text = DateFormat('dd/MM/yyyy').format(newDate);
                                expense.date = newDate;
                              });
                            }
                          },
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: const Icon(FontAwesomeIcons.clock, size: 16, color: Colors.grey),
                            hintText: 'Date',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: kToolbarHeight,
                          child: isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : TextButton(
                            onPressed: () {
                              setState(() {
                                expense.amount = double.parse(expenseController.text);
                                expense.note = noteController.text;
                              });

                              // Add to default_expenses collection
                              context.read<CreateDefaultExpenseBloc>().add(CreateDefultExpense(expense));
                                // Add to expenses collection
                              context.read<CreateExpenseBloc>().add(CreateExpense(expense));

                                setState(() {
                                  isLoading = false;
                                });
                              
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Save',
                              style: TextStyle(fontSize: 22, color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Default Expenses List',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 200,
                          child: StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance.collection('default_expenses').snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return const Center(child: CircularProgressIndicator());
                              }

                              List<Expense> defaultExpenses = snapshot.data!.docs.map((doc) {
                                return Expense.fromDoc(doc.data() as Map<String, dynamic>);
                              }).toList();

                              return ListView.builder(
                                itemCount: defaultExpenses.length,
                                itemBuilder: (context, index) {
                                  final expense = defaultExpenses[index];
                                  return Card(
                                    child: ListTile(
                                      title: Text(expense.category.name),
                                      subtitle: Text(expense.note),
                                      trailing: Text('RM${expense.amount.toStringAsFixed(2)}'),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  } else {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}