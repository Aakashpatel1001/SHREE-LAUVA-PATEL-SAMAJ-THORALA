import '../core/utils/bilingual_helper.dart';

/// Model for the `team` Firestore collection (Current & Past Committee members).
class TeamMemberModel {
  const TeamMemberModel({
    required this.id,
    required this.nameGu,
    required this.nameEn,
    required this.roleGu,
    required this.roleEn,
    required this.villageGu,
    required this.villageEn,
    required this.phone,
    required this.photoUrl,
    required this.order,
    required this.isCurrent,
    required this.termYear,
  });

  final String id;
  final String nameGu;
  final String nameEn;
  final String roleGu;
  final String roleEn;
  final String villageGu;
  final String villageEn;
  final String phone;
  final String photoUrl;
  final int order;
  final bool isCurrent;
  final String termYear;

  String name(bool isEnglish) =>
      BilingualHelper.pick(gu: nameGu, en: nameEn, isEnglish: isEnglish);

  String role(bool isEnglish) =>
      BilingualHelper.pick(gu: roleGu, en: roleEn, isEnglish: isEnglish);

  String village(bool isEnglish) {
    final text = BilingualHelper.pick(
      gu: villageGu,
      en: villageEn,
      isEnglish: isEnglish,
    );
    if (text.isNotEmpty) return text;
    return isEnglish ? 'Thorala' : 'થોરાળા';
  }

  factory TeamMemberModel.fromMap(Map<String, dynamic> map, String id) {
    final rawOrder = map['order'];
    return TeamMemberModel(
      id: id,
      nameGu: (map['name_gu'] ?? '').toString(),
      nameEn: (map['name_en'] ?? '').toString(),
      roleGu: (map['role_gu'] ?? '').toString(),
      roleEn: (map['role_en'] ?? '').toString(),
      villageGu: (map['village_gu'] ?? '').toString(),
      villageEn: (map['village_en'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      photoUrl: (map['photoUrl'] ?? '').toString(),
      order: rawOrder is num ? rawOrder.toInt() : 999,
      isCurrent: map['isCurrent'] == true,
      termYear: (map['termYear'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'name_gu': nameGu,
        'name_en': nameEn,
        'role_gu': roleGu,
        'role_en': roleEn,
        'village_gu': villageGu,
        'village_en': villageEn,
        'phone': phone,
        'photoUrl': photoUrl,
        'order': order,
        'isCurrent': isCurrent,
        'termYear': termYear,
      };
}
