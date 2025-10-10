// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:fyp/data/data_category.dart';
// import 'package:fyp/expense_repository.dart';
// import 'package:fyp/screens/add_expense/blocs/bloc_create_category/create_category_bloc.dart';
// import 'package:uuid/uuid.dart';

// getCategoryCreation(BuildContext context) {
//   return showDialog(
//     context: context,
//     builder: (ctx) {
//       return BlocProvider.value(
//         value: context.read<CreateCategoryBloc>(),
//         child: BlocListener<CreateCategoryBloc, CreateCategoryState>(
//           listener: (context, state) {
//             if (state is CreateCategorySuccess) {
//               Navigator.pop(ctx);
//             } else {

//             }
//           },
//           child: AlertDialog(
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const SizedBox(height: 12),
//                 Container(
//                   width:
//                       MediaQuery.of(context).size.width,
//                   height: 200,
//                   decoration: const BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.vertical(
//                         top: Radius.circular(12),
//                         bottom: Radius.circular(12)),
//                   ),
//                   child: ListView.builder(
//                       itemCount: categories.length,
                         
//                       itemBuilder: (context, int i) {
//                         return TextButton(
//                           onPressed: () {
//                             Category category =
//                                 Category.empty;
//                             category.categoryId =
//                                 const Uuid().v1();
//                             category.name =
//                                 categories[i]
//                                     ['name'];
//                             category.icon =
//                                 categories[i]
//                                         ['icon']
//                                     ;
//                             category.color =
//                                 categories[i]
//                                         ['color']
//                                     ;
//                             context
//                                 .read<
//                                     CreateCategoryBloc>()
//                                 .add(CreateCategory(
//                                     category));
//                           },
//                           child: Row(
//                             children: [
//                               Stack(
//                                 alignment:
//                                     Alignment.center,
//                                 children: [
//                                   Container(
//                                     width: 50,
//                                     height: 50,
//                                     decoration:
//                                         BoxDecoration(
//                                       color:
//                                           categories[i]['color'],
                                                  
                                              
//                                       shape: BoxShape
//                                           .circle,
//                                     ),
//                                   ),
//                                   categories[i]
//                                       ['icon'],
//                                 ],
//                               ),
//                               const SizedBox(width: 12),
//                               Text(
//                                 categories[i]
//                                     ['name'],
//                                 style: TextStyle(
//                                     fontSize: 14,
//                                     color: Theme.of(
//                                             context)
//                                         .colorScheme
//                                         .onBackground,
//                                     fontWeight:
//                                         FontWeight
//                                             .w500),
//                               ),
//                             ],
//                           ),
//                         );
//                       }),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     });
// }