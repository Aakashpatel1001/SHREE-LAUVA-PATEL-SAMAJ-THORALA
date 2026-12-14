import '../core/utils/bilingual_helper.dart';

/// Model for the `vadi` Firestore collection.
class VadiModel {
  const VadiModel({
    required this.id,
    required this.descriptionGu,
    required this.descriptionEn,
    required this.addressGu,
    required this.addressEn,
    required this.mapLink,
    required this.rulesGu,
    required this.rulesEn,
    required this.chargesGu,
    required this.chargesEn,
    required this.photoUrls,
    required this.contactNameGu,
    required this.contactNameEn,
    required this.contactPhone,
  });

  final String id;
  final String descriptionGu;
  final String descriptionEn;
  final String addressGu;
  final String addressEn;
  final String mapLink;
  final String rulesGu;
  final String rulesEn;
  final String chargesGu;
  final String chargesEn;
  final List<String> photoUrls;
  final String contactNameGu;
  final String contactNameEn;
  final String contactPhone;

  String description(bool isEnglish) => BilingualHelper.pick(
        gu: descriptionGu,
        en: descriptionEn,
        isEnglish: isEnglish,
      );

  String address(bool isEnglish) => BilingualHelper.pick(
        gu: addressGu,
        en: addressEn,
        isEnglish: isEnglish,
      );

  String rules(bool isEnglish) =>
      BilingualHelper.pick(gu: rulesGu, en: rulesEn, isEnglish: isEnglish);

  String charges(bool isEnglish) =>
      BilingualHelper.pick(gu: chargesGu, en: chargesEn, isEnglish: isEnglish);

  String contactName(bool isEnglish) => BilingualHelper.pick(
        gu: contactNameGu,
        en: contactNameEn,
        isEnglish: isEnglish,
      );

  factory VadiModel.fromMap(Map<String, dynamic> map, String id) {
    final rawPhotos = map['photoUrls'];
    final photos = <String>[];
    if (rawPhotos is List) {
      for (final item in rawPhotos) {
        final s = item.toString().trim();
        if (s.isNotEmpty) photos.add(s);
      }
    }

    // Support both single-field (`address`, `charges`, `contact`) and bilingual fields.
    final fallbackAddress = (map['address'] ?? '').toString();
    final fallbackCharges = (map['charges'] ?? '').toString();
    final fallbackContact = (map['contact'] ?? '').toString();

    return VadiModel(
      id: id,
      descriptionGu: (map['description_gu'] ?? '').toString(),
      descriptionEn: (map['description_en'] ?? '').toString(),
      addressGu: (map['address_gu'] ?? fallbackAddress).toString(),
      addressEn: (map['address_en'] ?? fallbackAddress).toString(),
      mapLink: (map['mapLink'] ?? '').toString(),
      rulesGu: (map['rules_gu'] ?? '').toString(),
      rulesEn: (map['rules_en'] ?? '').toString(),
      chargesGu: (map['charges_gu'] ?? fallbackCharges).toString(),
      chargesEn: (map['charges_en'] ?? fallbackCharges).toString(),
      photoUrls: photos,
      contactNameGu: (map['contact_gu'] ?? fallbackContact).toString(),
      contactNameEn: (map['contact_en'] ?? fallbackContact).toString(),
      contactPhone: (map['contactPhone'] ?? fallbackContact).toString(),
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'description_gu': descriptionGu,
        'description_en': descriptionEn,
        'address': addressGu,
        'address_gu': addressGu,
        'address_en': addressEn,
        'mapLink': mapLink,
        'rules_gu': rulesGu,
        'rules_en': rulesEn,
        'charges': chargesGu,
        'charges_gu': chargesGu,
        'charges_en': chargesEn,
        'photoUrls': photoUrls,
        'contact': contactPhone,
        'contact_gu': contactNameGu,
        'contact_en': contactNameEn,
        'contactPhone': contactPhone,
      };
}
