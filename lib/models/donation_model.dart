import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/bilingual_helper.dart';

/// Model for the `donations` Firestore collection.
class DonationModel {
  const DonationModel({
    required this.id,
    required this.donorNameGu,
    required this.donorNameEn,
    required this.purposeGu,
    required this.purposeEn,
    required this.amount,
    required this.date,
  });

  final String id;
  final String donorNameGu;
  final String donorNameEn;
  final String purposeGu;
  final String purposeEn;
  final double amount;
  final DateTime date;

  String donorName(bool isEnglish) => BilingualHelper.pick(
        gu: donorNameGu,
        en: donorNameEn,
        isEnglish: isEnglish,
      );

  String purpose(bool isEnglish) => BilingualHelper.pick(
        gu: purposeGu,
        en: purposeEn,
        isEnglish: isEnglish,
      );

  factory DonationModel.fromMap(Map<String, dynamic> map, String id) {
    final rawDate = map['date'];
    DateTime parsedDate = DateTime.now();
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is DateTime) {
      parsedDate = rawDate;
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    }

    final rawAmount = map['amount'];
    return DonationModel(
      id: id,
      donorNameGu: (map['donorName_gu'] ?? '').toString(),
      donorNameEn: (map['donorName_en'] ?? '').toString(),
      purposeGu: (map['purpose_gu'] ?? '').toString(),
      purposeEn: (map['purpose_en'] ?? '').toString(),
      amount: rawAmount is num ? rawAmount.toDouble() : 0,
      date: parsedDate,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'donorName_gu': donorNameGu,
        'donorName_en': donorNameEn,
        'purpose_gu': purposeGu,
        'purpose_en': purposeEn,
        'amount': amount,
        'date': Timestamp.fromDate(date),
      };
}
