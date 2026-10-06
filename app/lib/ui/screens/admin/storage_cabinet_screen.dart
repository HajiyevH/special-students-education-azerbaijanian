import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/card.dart';
import '../../../domain/entities/grammar_variation.dart';
import '../../../domain/entities/word_type.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import 'card_editor_screen.dart';

/// Provider for all cards (including hidden) for admin storage cabinet
final storageCabinetCardsProvider = FutureProvider<List<AacCard>>((ref) async {
  return ref.watch(cardRepositoryProvider).getAll();
});

/// Admin screen for managing vocabulary across priority tiers (L1/L2/Storage).
/// Allows searching, filtering, and moving words between tiers.
class StorageCabinetScreen extends ConsumerStatefulWidget {
  const StorageCabinetScreen({super.key});

  @override
  ConsumerState<StorageCabinetScreen> createState() =>
      _StorageCabinetScreenState();
}

class _StorageCabinetScreenState extends ConsumerState<StorageCabinetScreen> {
  String _searchQuery = '';
  PriorityLevel? _filterLevel;

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(storageCabinetCardsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Söz anbarı'),
        actions: [
          PopupMenuButton<PriorityLevel?>(
            icon: Icon(
              Icons.filter_list,
              color: _filterLevel != null ? AppTheme.primaryColor : null,
            ),
            tooltip: 'Səviyyəyə görə süz',
            onSelected: (level) => setState(() => _filterLevel = level),
            itemBuilder: (context) => [
              const PopupMenuItem(value: null, child: Text('Hamısı')),
              const PopupMenuItem(
                value: PriorityLevel.level1,
                child: Text('Səviyyə 1'),
              ),
              const PopupMenuItem(
                value: PriorityLevel.level2,
                child: Text('Səviyyə 2'),
              ),
              const PopupMenuItem(
                value: PriorityLevel.storage,
                child: Text('Anbar'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Söz axtar...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          Expanded(
            child: cardsAsync.when(
              data: (cards) => _buildWordList(cards),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Xəta: $error')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordList(List<AacCard> allCards) {
    var filtered = allCards;

    if (_searchQuery.isNotEmpty) {
      final lowerQuery = _searchQuery.toLowerCase();
      filtered = filtered
          .where((c) => c.labelAz.toLowerCase().contains(lowerQuery))
          .toList();
    }

    if (_filterLevel != null) {
      filtered = filtered
          .where((c) => c.priorityLevel == _filterLevel)
          .toList();
    }

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty || _filterLevel != null
                  ? 'Nəticə tapılmadı'
                  : 'Söz yoxdur',
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) => _WordListItem(
        card: filtered[index],
        onPriorityChanged: (newLevel) =>
            _updatePriority(filtered[index], newLevel),
      ),
    );
  }

  Future<void> _updatePriority(AacCard card, PriorityLevel newLevel) async {
    final repo = ref.read(cardRepositoryProvider);
    final updated = card.copyWith(
      priorityLevel: newLevel,
      updatedAt: DateTime.now(),
    );
    await repo.update(updated);
    ref.invalidate(storageCabinetCardsProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${card.labelAz} yeniləndi'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }
}

class _WordListItem extends StatelessWidget {
  final AacCard card;
  final ValueChanged<PriorityLevel> onPriorityChanged;

  const _WordListItem({required this.card, required this.onPriorityChanged});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CardEditorScreen(
            card: card,
            categoryId: card.categoryId ?? 'core-words',
          ),
        ),
      ),
      title: Text(
        card.labelAz,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Row(
        children: [
          _GrammarRoleBadge(role: card.grammarRole),
          const SizedBox(width: 6),
          _WordTypeBadge(wordType: card.wordType),
        ],
      ),
      trailing: _PriorityDropdown(
        currentLevel: card.priorityLevel,
        onChanged: onPriorityChanged,
      ),
    );
  }
}

class _PriorityDropdown extends StatelessWidget {
  final PriorityLevel currentLevel;
  final ValueChanged<PriorityLevel> onChanged;

  const _PriorityDropdown({
    required this.currentLevel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _priorityColor(currentLevel).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: _priorityColor(currentLevel).withValues(alpha: 0.5),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<PriorityLevel>(
          value: currentLevel,
          isDense: true,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _priorityColor(currentLevel),
          ),
          items: PriorityLevel.values.map((level) {
            return DropdownMenuItem(
              value: level,
              child: Text(
                _priorityLabel(level),
                style: TextStyle(color: _priorityColor(level)),
              ),
            );
          }).toList(),
          onChanged: (level) {
            if (level != null && level != currentLevel) {
              onChanged(level);
            }
          },
        ),
      ),
    );
  }
}

class _GrammarRoleBadge extends StatelessWidget {
  final GrammarRole role;

  const _GrammarRoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _grammarRoleLabel(role),
        style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
      ),
    );
  }
}

class _WordTypeBadge extends StatelessWidget {
  final WordType wordType;

  const _WordTypeBadge({required this.wordType});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: wordType.backgroundColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: wordType.borderColor, width: 0.5),
      ),
      child: Text(
        wordType.labelAz,
        style: TextStyle(
          fontSize: 11,
          color: wordType.color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// --- Helpers ---

Color _priorityColor(PriorityLevel level) {
  switch (level) {
    case PriorityLevel.level1:
      return const Color(0xFF2E7D32); // green
    case PriorityLevel.level2:
      return const Color(0xFF1565C0); // blue
    case PriorityLevel.storage:
      return const Color(0xFF757575); // gray
  }
}

String _priorityLabel(PriorityLevel level) {
  switch (level) {
    case PriorityLevel.level1:
      return 'L1';
    case PriorityLevel.level2:
      return 'L2';
    case PriorityLevel.storage:
      return 'Anbar';
  }
}

String _grammarRoleLabel(GrammarRole role) {
  switch (role) {
    case GrammarRole.subject:
      return 'Mübtəda';
    case GrammarRole.directObject:
      return 'Tamamlıq';
    case GrammarRole.indirectObject:
      return 'Vasitəli';
    case GrammarRole.verb:
      return 'Feil';
    case GrammarRole.modifier:
      return 'Təyin';
    case GrammarRole.adverb:
      return 'Zərf';
    case GrammarRole.question:
      return 'Sual';
    case GrammarRole.negation:
      return 'İnkar';
    case GrammarRole.social:
      return 'Sosial';
  }
}
