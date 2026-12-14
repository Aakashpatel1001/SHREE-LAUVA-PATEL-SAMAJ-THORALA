import '../core/utils/bilingual_helper.dart';

/// Model for the `gallery` Firestore collection.
class GalleryAlbumModel {
  const GalleryAlbumModel({
    required this.id,
    required this.albumTitleGu,
    required this.albumTitleEn,
    required this.coverUrl,
    required this.imageUrls,
  });

  final String id;
  final String albumTitleGu;
  final String albumTitleEn;
  final String coverUrl;
  final List<String> imageUrls;

  String title(bool isEnglish) => BilingualHelper.pick(
        gu: albumTitleGu,
        en: albumTitleEn,
        isEnglish: isEnglish,
      );

  factory GalleryAlbumModel.fromMap(Map<String, dynamic> map, String id) {
    final rawUrls = map['imageUrls'];
    final urls = <String>[];
    if (rawUrls is List) {
      for (final item in rawUrls) {
        final s = item.toString().trim();
        if (s.isNotEmpty) urls.add(s);
      }
    }

    return GalleryAlbumModel(
      id: id,
      albumTitleGu: (map['albumTitle_gu'] ?? '').toString(),
      albumTitleEn: (map['albumTitle_en'] ?? '').toString(),
      coverUrl: (map['coverUrl'] ?? '').toString(),
      imageUrls: urls,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'albumTitle_gu': albumTitleGu,
        'albumTitle_en': albumTitleEn,
        'coverUrl': coverUrl,
        'imageUrls': imageUrls,
      };
}
