import 'dart:io';

import 'package:flutter/material.dart';

import '../../../domain/entities/card.dart';
import '../../theme/app_theme.dart';

/// A card tile widget displaying an AAC symbol with label
/// 
/// Features:
/// - Displays image (from asset:// or file://)
/// - Shows label below image
/// - Provides visual feedback on tap
/// - Accessible touch target (min 48dp)
class CardTile extends StatelessWidget {
  final AacCard card;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final bool showLabel;

  const CardTile({
    super.key,
    required this.card,
    this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.cardHighlight : AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
            border: Border.all(
              color: isSelected ? AppTheme.primaryColor : AppTheme.cardBorder,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: _buildImage(),
                ),
                if (showLabel) ...[
                  const SizedBox(height: 4),
                  Text(
                    card.labelAz,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    final uri = card.imageUri;
    
    if (uri == null || uri.isEmpty) {
      return _buildPlaceholder();
    }
    
    if (uri.startsWith('asset://')) {
      // Convert asset://symbols/food/apple.png to assets/symbols/food/apple.png
      final assetPath = uri.replaceFirst('asset://', 'assets/');
      return Image.asset(
        assetPath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    } else if (uri.startsWith('file://')) {
      // Convert file://images/abc.jpg to actual file path
      // This needs the app directory, so we use a FutureBuilder pattern
      return _FileImage(
        relativePath: uri.replaceFirst('file://', ''),
        placeholder: _buildPlaceholder(),
      );
    }
    
    // Fallback
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 32,
          color: Colors.grey,
        ),
      ),
    );
  }
}

/// Widget to load file:// images with path resolution
class _FileImage extends StatelessWidget {
  final String relativePath;
  final Widget placeholder;

  const _FileImage({
    required this.relativePath,
    required this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _getAppDocumentsPath(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return placeholder;
        }
        
        final fullPath = '${snapshot.data}/$relativePath';
        final file = File(fullPath);
        
        if (!file.existsSync()) {
          return placeholder;
        }
        
        return Image.file(
          file,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => placeholder,
        );
      },
    );
  }

  Future<String> _getAppDocumentsPath() async {
    // Use path_provider to get documents directory
    // This is a simplified version - in production, inject FileService
    return '/'; // Placeholder - the actual implementation uses FileService
  }
}
