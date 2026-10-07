import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../../domain/entities/card.dart';
import '../../theme/app_theme.dart';
import '../../theme/grammar_colors.dart';

/// A card tile widget displaying an AAC symbol with label
///
/// Features:
/// - Displays image (from asset:// or file://)
/// - Shows label below image
/// - Provides visual tap feedback with animation (200ms border glow)
/// - Autism-friendly: immediate, brief feedback on tap
/// - Accessible touch target (min 48dp)
class CardTile extends StatefulWidget {
  final AacCard card;
  final String? displayLabel;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final bool showLabel;
  final bool hasVariations;
  final bool animationsEnabled;

  const CardTile({
    super.key,
    required this.card,
    this.displayLabel,
    this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.showLabel = true,
    this.hasVariations = false,
    this.animationsEnabled = true,
  });

  @override
  State<CardTile> createState() => _CardTileState();
}

class _CardTileState extends State<CardTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _tapController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _tapController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );

    // Scale animation: 1.0 -> 1.05 -> 1.0 (subtle pulse)
    _scaleAnimation = TweenSequence<double>(
      [
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.02), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 1.02, end: 1.0), weight: 1),
      ],
    ).animate(CurvedAnimation(parent: _tapController, curve: Curves.easeInOut));

    // Glow animation: border width expands for feedback
    _glowAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 2.0, end: 4.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 4.0, end: 2.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _tapController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  void _handleTap() {
    // Play visual feedback animation
    if (widget.animationsEnabled && !MediaQuery.disableAnimationsOf(context)) {
      _tapController.forward(from: 0.0);
    }
    // Execute the tap callback immediately (non-blocking)
    widget.onTap?.call();
  }

  void _handleLongPress() {
    // Play visual feedback animation
    if (widget.animationsEnabled && !MediaQuery.disableAnimationsOf(context)) {
      _tapController.forward(from: 0.0);
    }
    // Execute the long press callback immediately (non-blocking)
    widget.onLongPress?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.displayLabel ?? widget.card.labelAz,
      button: true,
      hint: widget.onLongPress == null
          ? null
          : 'Başqa forma üçün basılı saxlayın',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handleTap,
          onLongPress: _handleLongPress,
          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          child: AnimatedBuilder(
            animation: Listenable.merge([_scaleAnimation, _glowAnimation]),
            builder: (context, child) {
              return Transform.scale(
                scale: widget.animationsEnabled ? _scaleAnimation.value : 1.0,
                child: AnimatedContainer(
                  duration: widget.animationsEnabled
                      ? const Duration(milliseconds: 150)
                      : Duration.zero,
                  decoration: BoxDecoration(
                    color: widget.isSelected
                        ? AppTheme.cardHighlight
                        : AppTheme.cardBackground,
                    borderRadius: BorderRadius.circular(
                      AppTheme.cardBorderRadius,
                    ),
                    border: Border.all(
                      color: widget.isSelected
                          ? AppTheme.primaryColor
                          : GrammarColors.forRole(widget.card.grammarRole),
                      width: widget.isSelected || !widget.animationsEnabled
                          ? 2
                          : _glowAnimation.value,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                      // Tap feedback glow shadow
                      if (_glowAnimation.value > 1.0)
                        BoxShadow(
                          color: AppTheme.primaryColor.withValues(
                            alpha: ((_glowAnimation.value - 1.0) / 3.0) * 0.3,
                          ),
                          blurRadius: 8 * (_glowAnimation.value - 1.0),
                          spreadRadius: 2 * (_glowAnimation.value - 1.0),
                        ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(flex: 3, child: _buildImage()),
                            if (widget.showLabel || !widget.card.hasImage) ...[
                              const SizedBox(height: 4),
                              _buildLabel(),
                            ],
                          ],
                        ),
                      ),
                      if (widget.hasVariations)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: CustomPaint(
                            size: const Size(16, 16),
                            painter: _TrianglePainter(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLabel() {
    final label = widget.displayLabel ?? widget.card.labelAz;
    final singleWord = !label.contains(' ');
    final text = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: singleWord ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppTheme.textPrimary,
      ),
    );
    return singleWord ? FittedBox(fit: BoxFit.scaleDown, child: text) : text;
  }

  Widget _buildImage() {
    final uri = widget.card.imageUri;

    if (uri == null || uri.isEmpty) {
      return _buildPlaceholder();
    }

    if (uri.startsWith('asset://')) {
      // Convert asset://symbols/food/apple.png to assets/symbols/food/apple.png
      final assetPath = uri.replaceFirst('asset://', 'assets/');
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        ),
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
        child: Icon(Icons.image_outlined, size: 32, color: Colors.grey),
      ),
    );
  }
}

/// Widget to load file:// images with path resolution
class _FileImage extends StatelessWidget {
  final String relativePath;
  final Widget placeholder;

  const _FileImage({required this.relativePath, required this.placeholder});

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
    return (await getApplicationDocumentsDirectory()).path;
  }
}

/// Paints a small triangle in the top-right corner to indicate grammar variations
class _TrianglePainter extends CustomPainter {
  final Color color;

  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TrianglePainter oldDelegate) =>
      color != oldDelegate.color;
}
