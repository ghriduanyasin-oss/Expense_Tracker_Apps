import 'package:flutter/cupertino.dart';
import 'package:fyp/utilities/dialog/generic_dialog.dart';

Future<bool> showLogOutDialog(BuildContext context) {
  return showGenericDialog(
    context: context, 
    title: 'Log out', 
    content: 'are you sure you want to log out?', 
    optionsBuilder: () => {
      'Cancel': false,
      'Log out': true,
    },
    ).then((value) => value ?? false,
    );
}