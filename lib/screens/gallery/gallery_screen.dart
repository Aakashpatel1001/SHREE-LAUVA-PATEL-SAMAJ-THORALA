import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/gallery_album_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/samaj_network_image.dart';
import '../../widgets/shimmer_loading.dart';

/// Screen 6: Gallery — Album grid + full-screen swipe image viewer.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;
    final service = FirestoreService(firebaseReady: firebaseReady);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.photoGallery),
        actions: const [LanguageSwitchButton()],
      ),
      body: StreamBuilder<List<GalleryAlbumModel>>(
        stream: service.watchGallery(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const ShimmerLoadingList(itemCount: 4, height: 140);
          }
          if (snapshot.hasError) {
            return EmptyStateWidget(
              icon: Icons.error_outline,
              message: snapshot.error.toString(),
            );
          }

          final albums = snapshot.data ?? const <GalleryAlbumModel>[];
          if (albums.isEmpty) {
            return const EmptyStateWidget(icon: Icons.photo_library_outlined);
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 680 ? 3 : 2;
              final textScale =
                  MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.5);
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: albums.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 206 * textScale,
                ),
                itemBuilder: (context, index) {
                  final album = albums[index];
                  final cover = album.coverUrl.isNotEmpty
                      ? album.coverUrl
                      : (album.imageUrls.isNotEmpty ? album.imageUrls.first : '');

                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AlbumPhotosScreen(album: album),
                      ),
                    ),
                    child: Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Stack(
                            children: [
                              SamajNetworkImage(
                                imageUrl: cover,
                                height: 124,
                                borderRadius: 0,
                                fallbackIcon: Icons.photo_library_rounded,
                              ),
                              Positioned(
                                right: 8,
                                bottom: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${album.imageUrls.length} ${l10n.photos}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Text(
                                album.title(isEnglish),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontSize: 15),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

/// Grid of photos inside a selected album.
class AlbumPhotosScreen extends StatelessWidget {
  const AlbumPhotosScreen({super.key, required this.album});

  final GalleryAlbumModel album;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;

    return Scaffold(
      appBar: AppBar(
        title: Text(album.title(isEnglish)),
        actions: const [LanguageSwitchButton()],
      ),
      body: album.imageUrls.isEmpty
          ? EmptyStateWidget(
              icon: Icons.add_photo_alternate_outlined,
              message: l10n.noDataYet,
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: album.imageUrls.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => FullScreenImageViewer(
                        imageUrls: album.imageUrls,
                        initialIndex: index,
                        title: album.title(isEnglish),
                      ),
                    ),
                  ),
                  child: SamajNetworkImage(
                    imageUrl: album.imageUrls[index],
                    height: double.infinity,
                    borderRadius: 14,
                  ),
                );
              },
            ),
    );
  }
}

/// Full-screen swipeable & pinch-zoomable photo viewer.
class FullScreenImageViewer extends StatefulWidget {
  const FullScreenImageViewer({
    super.key,
    required this.imageUrls,
    required this.initialIndex,
    required this.title,
  });

  final List<String> imageUrls;
  final int initialIndex;
  final String title;

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${widget.title} (${_currentIndex + 1}/${widget.imageUrls.length})',
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.imageUrls.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: Center(
                    child: SamajNetworkImage(
                      imageUrl: widget.imageUrls[index],
                      height: double.infinity,
                      width: double.infinity,
                      borderRadius: 0,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.swipeToView,
              style: const TextStyle(
                color: AppColors.creamBackground,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
