import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/bilingual_helper.dart';

/// Model for the `events` Firestore collection.
class EventModel {
  const EventModel({
    required this.id,
    required this.titleGu,
    required this.titleEn,
    required this.descriptionGu,
    required this.descriptionEn,
    required this.placeGu,
    required this.placeEn,
    required this.date,
    required this.photoUrls,
    required this.isUpcoming,
  });

  final String id;
  final String titleGu;
  final String titleEn;
  final String descriptionGu;
  final String descriptionEn;
  final String placeGu;
  final String placeEn;
  final DateTime date;
  final List<String> photoUrls;
  final bool isUpcoming;

  String title(bool isEnglish) =>
      BilingualHelper.pick(gu: titleGu, en: titleEn, isEnglish: isEnglish);

  String description(bool isEnglish) => BilingualHelper.pick(
        gu: descriptionGu,
        en: descriptionEn,
        isEnglish: isEnglish,
      );

  String place(bool isEnglish) =>
      BilingualHelper.pick(gu: placeGu, en: placeEn, isEnglish: isEnglish);

  factory EventModel.fromMap(Map<String, dynamic> map, String id) {
    final rawDate = map['date'];
    DateTime parsedDate = DateTime.now();
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is DateTime) {
      parsedDate = rawDate;
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    }

    final rawPhotos = map['photoUrls'];
    final photos = <String>[];
    if (rawPhotos is List) {
      for (final item in rawPhotos) {
        final s = item.toString().trim();
        if (s.isNotEmpty) photos.add(s);
      }
    }

    return EventModel(
      id: id,
      titleGu: (map['title_gu'] ?? '').toString(),
      titleEn: (map['title_en'] ?? '').toString(),
      descriptionGu: (map['description_gu'] ?? '').toString(),
      descriptionEn: (map['description_en'] ?? '').toString(),
      placeGu: (map['place_gu'] ?? '').toString(),
      placeEn: (map['place_en'] ?? '').toString(),
      date: parsedDate,
      photoUrls: photos,
      isUpcoming: map['isUpcoming'] == true,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'title_gu': titleGu,
        'title_en': titleEn,
        'description_gu': descriptionGu,
        'description_en': descriptionEn,
        'place_gu': placeGu,
        'place_en': placeEn,
        'date': Timestamp.fromDate(date),
        'photoUrls': photoUrls,
        'isUpcoming': isUpcoming,
      };
}
