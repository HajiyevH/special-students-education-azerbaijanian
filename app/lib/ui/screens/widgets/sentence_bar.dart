import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Sentence bar widget for phrase building
class SentenceBar extends StatelessWidget {
  final int selectedBasePhrase;
  final List<String> tokens;
  final ValueChanged<int> onBasePhraseChanged;
  final VoidCallback onSpeak;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  const SentenceBar({
    super.key,
    required this.selectedBasePhrase,
    required this.tokens,
    required this.onBasePhraseChanged,
    required this.onSpeak,
    required this.onClear,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.sentenceBarBackground,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Base phrase selector and action buttons
          Row(
            children: [
              // Base phrase dropdown
              Expanded(
                child: _BasePhraseSelector(
                  selectedIndex: selectedBasePhrase,
                  onChanged: onBasePhraseChanged,
                ),
              ),
              const SizedBox(width: 8),
              // Action buttons
              _ActionButton(
                icon: Icons.volume_up,
                label: 'Danış',
                onPressed: onSpeak,
                isPrimary: true,
              ),
              const SizedBox(width: 8),
              _ActionButton(
                icon: Icons.backspace,
                label: 'Sil',
                onPressed: onBackspace,
              ),
              const SizedBox(width: 8),
              _ActionButton(
                icon: Icons.clear_all,
                label: 'Təmizlə',
                onPressed: onClear,
              ),
            ],
          ),
          if (tokens.isNotEmpty) ...[
            const SizedBox(height: 12),
            // Token chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: tokens.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return _TokenChip(label: tokens[index]);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BasePhraseSelector extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _BasePhraseSelector({
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final phrases = ['İstəyirəm', 'Mənə kömək et'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: selectedIndex,
          isExpanded: true,
          items: phrases.asMap().entries.map((entry) {
            return DropdownMenuItem(
              value: entry.key,
              child: Text(
                entry.value,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? AppTheme.primaryColor : Colors.white,
          foregroundColor: isPrimary ? Colors.white : AppTheme.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: isPrimary
                ? BorderSide.none
                : const BorderSide(color: AppTheme.cardBorder),
          ),
        ),
        child: Icon(icon, size: 24),
      ),
    );
  }
}

class _TokenChip extends StatelessWidget {
  final String label;

  const _TokenChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryColor),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppTheme.primaryColor,
            ),
      ),
    );
  }
}
