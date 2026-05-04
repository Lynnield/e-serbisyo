import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service_model.dart';

class ServiceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance; 

  final String collection = "services";

  // create
  Future<void> addService(Service service) async {
    await _db.collection(collection).doc(service.id).set({
      'id': service.id,
      'title': service.title,
      'category': service.category,
      'description': service.description,
      'price': service.price,
      'imagePath': service.imagePath,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // read
  Stream<List<Service>> getServices() {
    return _db
        .collection(collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();

        return Service(
          id: data['id'] ?? '',
          title: data['title'] ?? '',
          category: data['category'] ?? '',
          description: data['description'] ?? '',
          price: (data['price'] ?? 0).toDouble(),
          imagePath: data['imagePath'] ?? '',
        );
      }).toList();
    });
  }

  // update
  Future<void> updateService(String id, Service service) async {
    await _db.collection(collection).doc(id).update({
      'title': service.title,
      'category': service.category,
      'description': service.description,
      'price': service.price,
      'imagePath': service.imagePath,
    });
  }

  // delete
  Future<void> deleteService(String id) async {
    await _db.collection(collection).doc(id).delete();
  }
}
