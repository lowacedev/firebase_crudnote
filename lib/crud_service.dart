
import 'package:cloud_firestore/cloud_firestore.dart';

class CrudService {
  final CollectionReference items = 
  FirebaseFirestore.instance.collection('items');

  Future<void> addItem(String name, int quantity){
    return items.add({
      'name': name,
      'quantity': quantity,
      'isFavorite': false,
      'createdAt': Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getItems(){
    return items.orderBy('createdAt', descending: true).snapshots();
  }

  Stream<QuerySnapshot> getFavoriteItems(){
    return items
        .where('isFavorite', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> updateItem(String id, String name, int quantity){
    return items.doc(id).update({
      'name': name,
      'quantity': quantity,
    });
  }

  Future<void> toggleFavorite(String id, bool currentStatus){
    return items.doc(id).update({
      'isFavorite': !currentStatus,
    });
  }

  Future<void> deleteItem(String id){
    return items.doc(id).delete();
  }

  // Initialize existing documents with isFavorite field
  Future<void> initializeFavoriteField() async {
    try {
      final snapshot = await items.get();
      for (var doc in snapshot.docs) {
        if (!doc['isFavorite'] != null) {
          await items.doc(doc.id).update({'isFavorite': false});
        }
      }
    } catch (e) {
      print('Error initializing favorite field: $e');
    }
  }
}