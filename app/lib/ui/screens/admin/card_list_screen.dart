import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/card.dart';
import '../../providers/app_providers.dart';
import '../../utils/responsive_utils.dart';
import 'card_editor_screen.dart';

/// Provider to get all cards (including hidden) for a category
final adminCategoryCardsProvider =
    StreamProvider.family<List<AacCard>, String>((ref, categoryId) {
  final repo = ref.watch(cardRepositoryProvider);
  // For admin, show all cards including hidden ones
  return repo.watchByCategory(categoryId, visibleOnly: false);
});

/// Screen for managing cards within a category
class CardListScreen extends ConsumerWidget {
  final String categoryId;
  final String categoryName;

  const CardListScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardsAsync = ref.watch(adminCategoryCardsProvider(categoryId));

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
      ),
      body: cardsAsync.when(
        data: (cards) {
          if (cards.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.grid_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Bu kateqoriyada kart yoxdur',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: ResponsiveUtils.getScreenPadding(context),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: ResponsiveUtils.getAdminCardGridColumns(context),
              childAspectRatio: 0.85,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: cards.length,
            itemBuilder: (context, index) {
              return _CardGridItem(
                card: cards[index],
                categoryId: categoryId,
                onEdit: () => _navigateToEditor(context, cards[index]),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Xəta: $error'),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToEditor(context, null),
        tooltip: 'Yeni kart',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _navigateToEditor(BuildContext context, AacCard? card) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CardEditorScreen(
          card: card,
          categoryId: categoryId,
        ),
      ),
    );
  }
}

/// Individual card grid item widget
class _CardGridItem extends ConsumerWidget {
  final AacCard card;
  final String categoryId;
  final VoidCallback onEdit;

  const _CardGridItem({
    required this.card,
    required this.categoryId,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onEdit,
      child: Card(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Card image or placeholder
            Container(
              color: Colors.grey[200],
              child: _buildCardImage(),
            ),
            // Label overlay at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.black54,
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 4,
                ),
                child: Text(
                  card.labelAz,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            // Audio icon badge (if has audio)
            if (card.hasAudio)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 4,
                      )
                    ],
                  ),
                  padding: const EdgeInsets.all(4),
                  child: const Icon(
                    Icons.volume_up,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            // Trailing actions (visibility + delete)
            Positioned(
              top: 4,
              left: 4,
              child: PopupMenuButton<String>(
                onSelected: (value) async {
                  final cardRepo = ref.read(cardRepositoryProvider);
                  if (value == 'toggle_visibility') {
                    final updated = card.copyWith(
                      isHidden: !card.isHidden,
                      updatedAt: DateTime.now(),
                    );
                    await cardRepo.update(updated);
                  } else if (value == 'delete') {
                    if (!context.mounted) return;
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Kartı sil'),
                        content: Text('${card.labelAz} silinəcəkdir. Əminsiniz?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Ləğv et'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Sil'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed ?? false) {
                      await cardRepo.delete(card.id);
                    }
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'toggle_visibility',
                    child: Row(
                      children: [
                        Icon(
                          card.isHidden
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          card.isHidden ? 'Göstər' : 'Gizlət',
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(Icons.delete, color: Colors.red),
                        const SizedBox(width: 8),
                        const Text('Sil'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardImage() {
    if (card.imageUri == null || card.imageUri!.isEmpty) {
      return Container(
        color: Colors.grey[300],
        child: const Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
      );
    }

    try {
      if (card.imageUri!.startsWith('asset://')) {
        final assetPath = card.imageUri!.replaceFirst('asset://', '');
        return Image.asset(
          assetPath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: Colors.grey[300],
            child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
          ),
        );
      } else if (card.imageUri!.startsWith('file://')) {
        final filePath = card.imageUri!.replaceFirst('file://', '');
        return Image.file(
          File(filePath),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: Colors.grey[300],
            child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
          ),
        );
      }
    } catch (e) {
      return Container(
        color: Colors.grey[300],
        child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
      );
    }

    return Container(
      color: Colors.grey[300],
      child: const Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
    );
  }
}
