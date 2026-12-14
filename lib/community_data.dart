import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class CommunityEntry {
  const CommunityEntry({
    required this.id,
    required this.titleGu,
    required this.titleEn,
    required this.bodyGu,
    required this.bodyEn,
    required this.imageUrl,
    required this.phone,
    required this.mapsUrl,
    required this.amount,
    required this.date,
    required this.roleGu,
    required this.roleEn,
    required this.donorName,
    required this.term,
  });

  final String id;
  final String titleGu;
  final String titleEn;
  final String bodyGu;
  final String bodyEn;
  final String imageUrl;
  final String phone;
  final String mapsUrl;
  final double amount;
  final DateTime? date;
  final String roleGu;
  final String roleEn;
  final String donorName;
  final String term;

  String title(bool english) => english ? _or(titleEn, titleGu) : _or(titleGu, titleEn);
  String body(bool english) => english ? _or(bodyEn, bodyGu) : _or(bodyGu, bodyEn);
  String role(bool english) => english ? _or(roleEn, roleGu) : _or(roleGu, roleEn);

  static CommunityEntry fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final dateValue = data['date'];
    DateTime? date;
    if (dateValue is Timestamp) {
      date = dateValue.toDate();
    } else if (dateValue is DateTime) {
      date = dateValue;
    }

    final amountValue = data['amount'];
    return CommunityEntry(
      id: document.id,
      titleGu: _string(data['titleGu']),
      titleEn: _string(data['titleEn']),
      bodyGu: _string(data['bodyGu']),
      bodyEn: _string(data['bodyEn']),
      imageUrl: _string(data['imageUrl']),
      phone: _string(data['phone']),
      mapsUrl: _string(data['mapsUrl']),
      amount: amountValue is num ? amountValue.toDouble() : 0,
      date: date,
      roleGu: _string(data['roleGu']),
      roleEn: _string(data['roleEn']),
      donorName: _string(data['donorName']),
      term: _string(data['term']),
    );
  }

  static String _string(Object? value) => value is String ? value.trim() : '';

  static String _or(String primary, String fallback) =>
      primary.isNotEmpty ? primary : fallback;
}

class CommunityRepository {
  const CommunityRepository({required this.isConfigured});

  final bool isConfigured;

  Stream<List<CommunityEntry>> watch(String collection) {
    if (!isConfigured || Firebase.apps.isEmpty) {
      return Stream.value(const <CommunityEntry>[]);
    }

    return FirebaseFirestore.instance
        .collection(collection)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map(CommunityEntry.fromDocument)
            .toList(growable: false));
  }

  Future<void> save(
    String collection,
    String? documentId,
    Map<String, Object?> data,
  ) async {
    if (!isConfigured || Firebase.apps.isEmpty) {
      throw StateError('Firebase is not configured for this app.');
    }

    final documents = FirebaseFirestore.instance.collection(collection);
    final reference = documentId == null ? documents.doc() : documents.doc(documentId);
    await reference.set(
      <String, Object?>{
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
        if (documentId == null) 'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> verifyAdmin(String uid) async {
    if (!isConfigured || Firebase.apps.isEmpty) {
      throw StateError('Firebase is not configured for this app.');
    }

    final document =
        await FirebaseFirestore.instance.collection('admins').doc(uid).get();
    if (document.data()?['enabled'] != true) {
      throw const AdminAccessException();
    }
  }
}

class AdminAccessException implements Exception {
  const AdminAccessException();
}
