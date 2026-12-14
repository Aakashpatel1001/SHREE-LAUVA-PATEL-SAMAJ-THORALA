import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/bilingual_helper.dart';

/// Model for the `transactions` Firestore collection (income & expense).
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.categoryGu,
    required this.categoryEn,
    required this.noteGu,
    required this.noteEn,
  });

  final String id;
  final String type; // 'income' or 'expense'
  final double amount;
  final DateTime date;
  final String categoryGu;
  final String categoryEn;
  final String noteGu;
  final String noteEn;

  bool get isIncome => type.toLowerCase() == 'income';

  String category(bool isEnglish) => BilingualHelper.pick(
        gu: categoryGu,
        en: categoryEn,
        isEnglish: isEnglish,
      );

  String note(bool isEnglish) =>
      BilingualHelper.pick(gu: noteGu, en: noteEn, isEnglish: isEnglish);

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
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
    return TransactionModel(
      id: id,
      type: (map['type'] ?? 'expense').toString().toLowerCase(),
      amount: rawAmount is num ? rawAmount.toDouble() : 0,
      date: parsedDate,
      categoryGu: (map['category_gu'] ?? '').toString(),
      categoryEn: (map['category_en'] ?? '').toString(),
      noteGu: (map['note_gu'] ?? '').toString(),
      noteEn: (map['note_en'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'type': type,
        'amount': amount,
        'date': Timestamp.fromDate(date),
        'category_gu': categoryGu,
        'category_en': categoryEn,
        'note_gu': noteGu,
        'note_en': noteEn,
      };
}
