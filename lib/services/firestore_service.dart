import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../data/sample_samaj_data.dart';
import '../models/donation_model.dart';
import '../models/event_model.dart';
import '../models/gallery_album_model.dart';
import '../models/notice_model.dart';
import '../models/samaj_info_model.dart';
import '../models/team_member_model.dart';
import '../models/transaction_model.dart';
import '../models/vadi_model.dart';

/// Handles Firestore reads/writes and falls back to sample data when Firebase
/// is not yet configured (Step 2 skipped).
class FirestoreService {
  FirestoreService({required this.firebaseReady});

  final bool firebaseReady;

  bool get _canQueryFirestore => firebaseReady && Firebase.apps.isNotEmpty;

  /// Streams `samaj_info` (`main` document or first document).
  Stream<SamajInfoModel> watchSamajInfo() {
    if (!_canQueryFirestore) {
      return Stream<SamajInfoModel>.value(SampleSamajData.samajInfo);
    }

    return FirebaseFirestore.instance
        .collection('samaj_info')
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return SampleSamajData.samajInfo;
      }
      final doc = snapshot.docs.first;
      return SamajInfoModel.fromMap(doc.data(), doc.id);
    });
  }

  /// Streams `team` ordered by `order` ascending.
  Stream<List<TeamMemberModel>> watchTeam() {
    if (!_canQueryFirestore) {
      return Stream<List<TeamMemberModel>>.value(SampleSamajData.teamMembers);
    }

    return FirebaseFirestore.instance
        .collection('team')
        .orderBy('order')
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return SampleSamajData.teamMembers;
      }
      return snapshot.docs
          .map((doc) => TeamMemberModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  /// Streams `events` ordered by `date` descending.
  Stream<List<EventModel>> watchEvents() {
    if (!_canQueryFirestore) {
      return Stream<List<EventModel>>.value(SampleSamajData.events);
    }

    return FirebaseFirestore.instance
        .collection('events')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return SampleSamajData.events;
      }
      return snapshot.docs
          .map((doc) => EventModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  /// Streams `gallery` albums.
  Stream<List<GalleryAlbumModel>> watchGallery() {
    if (!_canQueryFirestore) {
      return Stream<List<GalleryAlbumModel>>.value(
        SampleSamajData.galleryAlbums,
      );
    }

    return FirebaseFirestore.instance
        .collection('gallery')
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return SampleSamajData.galleryAlbums;
      }
      return snapshot.docs
          .map((doc) => GalleryAlbumModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  /// Streams `vadi` details.
  Stream<VadiModel> watchVadi() {
    if (!_canQueryFirestore) {
      return Stream<VadiModel>.value(SampleSamajData.vadiInfo);
    }

    return FirebaseFirestore.instance
        .collection('vadi')
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return SampleSamajData.vadiInfo;
      }
      final doc = snapshot.docs.first;
      return VadiModel.fromMap(doc.data(), doc.id);
    });
  }

  /// Streams `donations` ordered by `date` descending.
  Stream<List<DonationModel>> watchDonations() {
    if (!_canQueryFirestore) {
      return Stream<List<DonationModel>>.value(SampleSamajData.donations);
    }

    return FirebaseFirestore.instance
        .collection('donations')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return SampleSamajData.donations;
      }
      return snapshot.docs
          .map((doc) => DonationModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  /// Streams `transactions` ordered by `date` descending.
  Stream<List<TransactionModel>> watchTransactions() {
    if (!_canQueryFirestore) {
      return Stream<List<TransactionModel>>.value(
        SampleSamajData.transactions,
      );
    }

    return FirebaseFirestore.instance
        .collection('transactions')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return SampleSamajData.transactions;
      }
      return snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  /// Streams `notices` ordered newest first.
  Stream<List<NoticeModel>> watchNotices() {
    if (!_canQueryFirestore) {
      return Stream<List<NoticeModel>>.value(SampleSamajData.notices);
    }

    return FirebaseFirestore.instance
        .collection('notices')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return SampleSamajData.notices;
      }
      return snapshot.docs
          .map((doc) => NoticeModel.fromMap(doc.data(), doc.id))
          .toList(growable: false);
    });
  }

  /// Creates or updates `samaj_info` (used by Admin in Step 6).
  Future<void> saveSamajInfo(SamajInfoModel info) async {
    if (!_canQueryFirestore) {
      throw StateError('Firebase is not configured yet.');
    }
    await FirebaseFirestore.instance
        .collection('samaj_info')
        .doc(info.id.isEmpty ? 'main' : info.id)
        .set(info.toMap(), SetOptions(merge: true));
  }

  /// Creates or updates a document in any collection (used by Admin in Step 6).
  Future<void> saveDocument(
    String collection,
    String? docId,
    Map<String, dynamic> data,
  ) async {
    if (!_canQueryFirestore) {
      throw StateError('Firebase is not configured yet.');
    }
    final ref = FirebaseFirestore.instance.collection(collection);
    if (docId == null || docId.isEmpty) {
      await ref.add(data);
    } else {
      await ref.doc(docId).set(data, SetOptions(merge: true));
    }
  }

  /// Deletes a document by ID (used by Admin in Step 6).
  Future<void> deleteDocument(String collection, String docId) async {
    if (!_canQueryFirestore) {
      throw StateError('Firebase is not configured yet.');
    }
    await FirebaseFirestore.instance.collection(collection).doc(docId).delete();
  }
}
