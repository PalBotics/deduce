import 'package:flutter/material.dart';
import 'package:deduce/models/clue_game.dart';
import 'package:deduce/models/suggestion.dart';
import 'package:deduce/models/card.dart';
import 'package:deduce/models/player.dart';

class SuggestionsTab extends StatefulWidget {
  final ClueGame game;
  final Function(ClueGame) onGameUpdated;

  const SuggestionsTab({
    super.key,
    required this.game,
    required this.onGameUpdated,
  });

  @override
  State<SuggestionsTab> createState() => _SuggestionsTabState();
}

class _SuggestionsTabState extends State<SuggestionsTab> {
  void _addSuggestion() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddSuggestionSheet(
        game: widget.game,
        onSuggestionAdded: (suggestion) {
          final updatedGame = widget.game.copyWith(
            suggestions: [...widget.game.suggestions, suggestion],
          );
          widget.onGameUpdated(updatedGame);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: widget.game.suggestions.isEmpty
              ? _buildEmptyState()
              : _buildSuggestionsList(),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.secondaryContainer,
            Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.chat,
                color: Theme.of(context).colorScheme.secondary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Suggestions & Accusations',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addSuggestion,
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text(
                  'Add',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Track suggestions made and responses received',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSecondaryContainer.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainer.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chat_bubble_outline,
                size: 48,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Suggestions Yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start logging suggestions and accusations made during the game',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _addSuggestion,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Add First Suggestion',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.game.suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = widget.game.suggestions.reversed.toList()[index];
        return _buildSuggestionClueCard(suggestion, index);
      },
    );
  }

  Widget _buildSuggestionClueCard(Suggestion suggestion, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: suggestion.isAccusation 
              ? Theme.of(context).colorScheme.error.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: suggestion.isAccusation 
                      ? Theme.of(context).colorScheme.errorContainer
                      : Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  suggestion.isAccusation ? 'ACCUSATION' : 'SUGGESTION',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: suggestion.isAccusation 
                        ? Theme.of(context).colorScheme.onErrorContainer
                        : Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                _formatTime(suggestion.timestamp),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${suggestion.suggestingPlayer.emoji} ${suggestion.suggestingPlayer.name}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                suggestion.isAccusation ? 'accused:' : 'suggested:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildClueCardChip(suggestion.suspect),
              const SizedBox(width: 8),
              _buildClueCardChip(suggestion.weapon),
              const SizedBox(width: 8),
              _buildClueCardChip(suggestion.room),
            ],
          ),
          if (suggestion.respondingPlayer != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.reply,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${suggestion.respondingPlayer!.emoji} ${suggestion.respondingPlayer!.name}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (suggestion.shownClueCard != null) ...[
                    Text(
                      'showed',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(width: 8),
                    _buildClueCardChip(suggestion.shownClueCard!),
                  ] else
                    Text(
                      'showed a card (unknown)',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),
          ] else if (!suggestion.isAccusation) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.block,
                    size: 16,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'No one could respond',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildClueCardChip(ClueCard card) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '${card.emoji} ${card.name}',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onTertiaryContainer,
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${dateTime.day}/${dateTime.month} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }
}

class _AddSuggestionSheet extends StatefulWidget {
  final ClueGame game;
  final Function(Suggestion) onSuggestionAdded;

  const _AddSuggestionSheet({
    required this.game,
    required this.onSuggestionAdded,
  });

  @override
  State<_AddSuggestionSheet> createState() => _AddSuggestionSheetState();
}

class _AddSuggestionSheetState extends State<_AddSuggestionSheet> {
  Player? selectedPlayer;
  ClueCard? selectedSuspect;
  ClueCard? selectedWeapon;
  ClueCard? selectedRoom;
  Player? respondingPlayer;
  ClueCard? shownClueCard;
  bool isAccusation = false;
  bool noResponse = false;

  bool get canSubmit => 
      selectedPlayer != null && 
      selectedSuspect != null && 
      selectedWeapon != null && 
      selectedRoom != null;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Add Suggestion',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text(
                        'Accusation',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(width: 8),
                      Switch(
                        value: isAccusation,
                        onChanged: (value) => setState(() => isAccusation = value),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              _buildPlayerSelector(),
              const SizedBox(height: 20),
              
              _buildClueCardSelector('Suspect', ClueCards.suspects, selectedSuspect, (card) {
                setState(() => selectedSuspect = card);
              }),
              const SizedBox(height: 16),
              
              _buildClueCardSelector('Weapon', ClueCards.weapons, selectedWeapon, (card) {
                setState(() => selectedWeapon = card);
              }),
              const SizedBox(height: 16),
              
              _buildClueCardSelector('Room', ClueCards.rooms, selectedRoom, (card) {
                setState(() => selectedRoom = card);
              }),
              
              if (!isAccusation) ...[
                const SizedBox(height: 20),
                _buildResponseSection(),
              ],
              
              const SizedBox(height: 24),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Who made the suggestion?',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: widget.game.players.map((player) => FilterChip(
            label: Text('${player.emoji} ${player.name}'),
            selected: selectedPlayer == player,
            onSelected: (_) => setState(() => selectedPlayer = player),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildClueCardSelector(String title, List<ClueCard> cards, ClueCard? selected, Function(ClueCard?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: cards.map((card) => FilterChip(
            label: Text('${card.emoji} ${card.name}'),
            selected: selected == card,
            onSelected: (_) => onChanged(selected == card ? null : card),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildResponseSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Response',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          title: const Text('No one could respond'),
          value: noResponse,
          onChanged: (value) => setState(() {
            noResponse = value!;
            if (noResponse) {
              respondingPlayer = null;
              shownClueCard = null;
            }
          }),
        ),
        if (!noResponse) ...[
          const SizedBox(height: 8),
          Text(
            'Who responded?',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: widget.game.players.where((p) => p != selectedPlayer).map((player) => FilterChip(
              label: Text('${player.emoji} ${player.name}'),
              selected: respondingPlayer == player,
              onSelected: (_) => setState(() => respondingPlayer = player),
            )).toList(),
          ),
          if (respondingPlayer != null) ...[
            const SizedBox(height: 12),
            Text(
              'Which card did they show? (optional)',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [selectedSuspect, selectedWeapon, selectedRoom]
                  .where((card) => card != null)
                  .map((card) => FilterChip(
                    label: Text('${card!.emoji} ${card.name}'),
                    selected: shownClueCard == card,
                    onSelected: (_) => setState(() => shownClueCard = shownClueCard == card ? null : card),
                  )).toList(),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: canSubmit ? _submitSuggestion : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          isAccusation ? 'Add Accusation' : 'Add Suggestion',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  void _submitSuggestion() {
    final suggestion = Suggestion(
      suggestingPlayer: selectedPlayer!,
      suspect: selectedSuspect!,
      weapon: selectedWeapon!,
      room: selectedRoom!,
      respondingPlayer: noResponse ? null : respondingPlayer,
      shownClueCard: shownClueCard,
      timestamp: DateTime.now(),
      isAccusation: isAccusation,
    );

    widget.onSuggestionAdded(suggestion);
    Navigator.pop(context);
  }
}