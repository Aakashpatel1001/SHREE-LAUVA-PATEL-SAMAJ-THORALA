import '../core/utils/bilingual_helper.dart';

/// One milestone in the Samaj history timeline (e.g., founding year to today).
class HistoryMilestone {
  const HistoryMilestone({
    required this.year,
    required this.titleGu,
    required this.titleEn,
    required this.detailGu,
    required this.detailEn,
  });

  final String year;
  final String titleGu;
  final String titleEn;
  final String detailGu;
  final String detailEn;

  String title(bool isEnglish) =>
      BilingualHelper.pick(gu: titleGu, en: titleEn, isEnglish: isEnglish);

  String detail(bool isEnglish) =>
      BilingualHelper.pick(gu: detailGu, en: detailEn, isEnglish: isEnglish);

  factory HistoryMilestone.fromMap(Map<String, dynamic> map) {
    return HistoryMilestone(
      year: (map['year'] ?? '').toString(),
      titleGu: (map['title_gu'] ?? '').toString(),
      titleEn: (map['title_en'] ?? '').toString(),
      detailGu: (map['detail_gu'] ?? '').toString(),
      detailEn: (map['detail_en'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'year': year,
        'title_gu': titleGu,
        'title_en': titleEn,
        'detail_gu': detailGu,
        'detail_en': detailEn,
      };
}

/// Model for the `samaj_info` Firestore collection.
class SamajInfoModel {
  const SamajInfoModel({
    required this.id,
    required this.historyGu,
    required this.historyEn,
    required this.missionGu,
    required this.missionEn,
    required this.rulesGu,
    required this.rulesEn,
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.addressGu,
    required this.addressEn,
    required this.timeline,
  });

  final String id;
  final String historyGu;
  final String historyEn;
  final String missionGu;
  final String missionEn;
  final String rulesGu;
  final String rulesEn;
  final String phone;
  final String whatsapp;
  final String email;
  final String addressGu;
  final String addressEn;
  final List<HistoryMilestone> timeline;

  String history(bool isEnglish) =>
      BilingualHelper.pick(gu: historyGu, en: historyEn, isEnglish: isEnglish);

  String mission(bool isEnglish) =>
      BilingualHelper.pick(gu: missionGu, en: missionEn, isEnglish: isEnglish);

  String rules(bool isEnglish) =>
      BilingualHelper.pick(gu: rulesGu, en: rulesEn, isEnglish: isEnglish);

  String address(bool isEnglish) =>
      BilingualHelper.pick(gu: addressGu, en: addressEn, isEnglish: isEnglish);

  factory SamajInfoModel.fromMap(Map<String, dynamic> map, String id) {
    final rawTimeline = map['timeline'];
    final milestones = <HistoryMilestone>[];
    if (rawTimeline is List) {
      for (final item in rawTimeline) {
        if (item is Map<String, dynamic>) {
          milestones.add(HistoryMilestone.fromMap(item));
        } else if (item is Map) {
          milestones.add(
            HistoryMilestone.fromMap(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return SamajInfoModel(
      id: id,
      historyGu: (map['history_gu'] ?? '').toString(),
      historyEn: (map['history_en'] ?? '').toString(),
      missionGu: (map['mission_gu'] ?? '').toString(),
      missionEn: (map['mission_en'] ?? '').toString(),
      rulesGu: (map['rules_gu'] ?? '').toString(),
      rulesEn: (map['rules_en'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      whatsapp: (map['whatsapp'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      addressGu: (map['address_gu'] ?? '').toString(),
      addressEn: (map['address_en'] ?? '').toString(),
      timeline: milestones,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'history_gu': historyGu,
        'history_en': historyEn,
        'mission_gu': missionGu,
        'mission_en': missionEn,
        'rules_gu': rulesGu,
        'rules_en': rulesEn,
        'phone': phone,
        'whatsapp': whatsapp,
        'email': email,
        'address_gu': addressGu,
        'address_en': addressEn,
        'timeline': timeline.map((e) => e.toMap()).toList(),
      };
}
