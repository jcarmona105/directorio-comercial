import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/classified.dart';

class ClassifiedsService {
  ClassifiedsService({
    FirebaseFirestore? db,
    FirebaseAuth? auth,
  })  : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  Stream<List<Classified>> watchAll() {
    return _db.collection('classifieds').snapshots().map((snapshot) {
      final items =
          snapshot.docs.map((doc) => Classified.fromDoc(doc)).toList();

      // Ordena en cliente para evitar errores por índices/faltantes de campos.
      items.sort((a, b) {
        if (a.featured != b.featured) {
          return b.featured ? 1 : -1;
        }
        final tsA = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final tsB = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return tsB.compareTo(tsA);
      });
      return items;
    });
  }

  Stream<List<Classified>> watchMine(String userId) {
    return _db
        .collection('classifieds')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final items =
          snapshot.docs.map((doc) => Classified.fromDoc(doc)).toList();
      items.sort((a, b) {
        final tsA = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final tsB = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return tsB.compareTo(tsA);
      });
      return items;
    });
  }

  Future<void> createClassified({
    required String title,
    required String description,
    required String category,
    String? price,
    String? location,
    String? contact,
    bool featured = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No hay usuario autenticado.');
    }

    await _db.collection('classifieds').add({
      'title': title.trim(),
      'description': description.trim(),
      'category': category.trim(),
      'price': price?.trim(),
      'location': location?.trim(),
      'contact': contact?.trim(),
      'featured': featured,
      'status': 'published',
      'userId': user.uid,
      'userEmail': user.email,
      'ownerType': 'user',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'views': 0,
      'reports': 0,
    });
  }
}
