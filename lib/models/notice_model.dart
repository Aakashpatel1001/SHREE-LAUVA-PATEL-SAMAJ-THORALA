import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/bilingual_helper.dart';

/// Model for the `notices` Firestore collection.
class NoticeModel {
  const NoticeModel({
    required this.id,
    required this.titleGu,
    required this.titleEn,
    required this.bodyGu,
    required this.bodyEn,
    required this.date,
  });

  final String id;
  final String titleGu;
  final String titleEn;
  final String bodyGu;
  final String bodyEn;
  final DateTime date;

  String title(bool isEnglish) =>
      BilingualHelper.pick(gu: titleGu, en: titleEn, isEnglish: isEnglish);

  String body(bool isEnglish) =>
      BilingualHelper.pick(gu: bodyGu, en: bodyEn, isEnglish: isEnglish);

  factory NoticeModel.fromMap(Map<String, dynamic> map, String id) {
    final rawDate = map['date'];
    DateTime parsedDate = DateTime.now();
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is DateTime) {
      parsedDate = rawDate;
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    }

    return NoticeModel(
      id: id,
      titleGu: (map['title_gu'] ?? '').toString(),
      titleEn: (map['title_en'] ?? '').toString(),
      bodyGu: (map['body_gu'] ?? '').toString(),
      bodyEn: (map['body_en'] ?? '').toString(),
      date: parsedDate,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'title_gu': titleGu,
        'title_en': titleEn,
        'body_gu': bodyGu,
        'body_en': bodyEn,
        'date': Timestamp.fromDate(date),
      };
}
