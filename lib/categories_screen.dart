import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:fyp/data/data_category.dart';
import 'package:fyp/home_page.dart';

import 'package:fyp/services/auth/bloc/auth_bloc.dart';
import 'package:fyp/services/auth/firebase_auth_provider.dart';
import 'firestore_helper.dart'; // Import FirestoreHelper
// Import your categories list

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  _CategoriesScreenState createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  bool _isUploading = true;

  @override
  void initState() {
    super.initState();
    _uploadCategories();
  }

  Future<void> _uploadCategories() async {
    try {
      print('Uploading categories to Firestore...');
      await FirestoreHelper.uploadCategories(categories);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Categories uploaded to Firestore')),
      );

      // Wait for 2 seconds
      await Future.delayed(const Duration(seconds: 2));

      // Update state to stop the CircularProgressIndicator
      setState(() {
        _isUploading = false;
      });

      if (kDebugMode) {
        print('Categories uploaded, navigating to HomePage...');
      }

      // Navigate to HomePage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => AuthBloc(FirebaseAuthProvider()),
            child: const HomePage(),
          ),
        ),
      );
    } catch (e) {
      print('Error uploading categories: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to upload categories')),
      );
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _isUploading
            ? const CircularProgressIndicator()
            : const Text('Categories Uploaded'),
      ),
    );
  }
}