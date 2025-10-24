import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreHelper {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> uploadCategories(List<Map<String, dynamic>> categories) async {
    final CollectionReference categoriesCollection = _db.collection('categories');
    
    for (var category in categories) {
      await categoriesCollection.doc(category['categoryId']).set(category);
    }
  }
}