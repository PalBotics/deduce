import 'package:flutter/material.dart';
import 'package:deduce/models/clue_game.dart';
import 'package:deduce/models/card.dart';
import 'package:deduce/models/player.dart';

enum ClueCardStatus { unknown, has, doesNotHave }

class ClueTrackingGrid extends StatefulWidget {
  final ClueGame game;
  final Function(ClueGame) onGameUpdated;

  const ClueTrackingGrid({
    super.key,
    required this.game,
    required this.onGameUpdated,
  });

  @override
  State<ClueTrackingGrid> createState() => _ClueTrackingGridState();
}

class _ClueTrackingGridState extends State<ClueTrackingGrid> {
  // History stack to store up to 5 previous game states
  final List<ClueGame> _gameHistory = [];
  final int _maxHistorySize = 5;
  int _currentHistoryIndex = 0; // Track current position in history

  @override
  void initState() {
    super.initState();
    // Store the initial state as the first history entry
    _gameHistory.add(widget.game.copyWith());
    _currentHistoryIndex = 0;
  }

  @override
  void didUpdateWidget(ClueTrackingGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update history when game changes from outside
    if (oldWidget.game != widget.game) {
      _addToHistory(oldWidget.game);
    }
  }

  void _addToHistory(ClueGame gameState) {
    // If we're in the middle of history (after undoing), remove future states
    if (_currentHistoryIndex < _gameHistory.length - 1) {
      _gameHistory.removeRange(_currentHistoryIndex + 1, _gameHistory.length);
    }
    
    _gameHistory.add(gameState.copyWith());
    // Keep only the last 5 states
    if (_gameHistory.length > _maxHistorySize) {
      _gameHistory.removeAt(0);
    }
    _currentHistoryIndex = _gameHistory.length - 1;
  }

  // Check if any player has been marked as having this card
  Player? _getPlayerWithCard(ClueCard card) {
    for (final player in widget.game.players) {
      if (player.knownCards.contains(card)) {
        return player;
      }
    }
    return null;
  }

  // Check if only one card of a type remains undeduced
  bool _isLastRemainingCard(ClueCard card) {
    List<ClueCard> cardsOfType;
    switch (card.type) {
      case CardType.suspect:
        cardsOfType = ClueCards.suspects;
        break;
      case CardType.weapon:
        cardsOfType = ClueCards.weapons;
        break;
      case CardType.room:
        cardsOfType = ClueCards.rooms;
        break;
    }

    // Count how many cards of this type have been eliminated (all players marked as doesn't have)
    int eliminatedCount = 0;
    for (final cardOfType in cardsOfType) {
      bool allPlayersDoNotHave = true;
      for (final player in widget.game.players) {
        if (!player.doesNotHaveCards.contains(cardOfType)) {
          allPlayersDoNotHave = false;
          break;
        }
      }
      if (allPlayersDoNotHave) {
        eliminatedCount++;
      }
    }

    // If only one card remains (total - eliminated = 1), this is the last one
    return (cardsOfType.length - eliminatedCount) == 1;
  }

  void _toggleClueCardStatus(Player player, ClueCard card) {
    // Store current state in history before making changes
    _addToHistory(widget.game);
    
    // First determine what action we're taking with the clicked player
    final currentlyHas = player.knownCards.contains(card);
    final currentlyDoesNotHave = player.doesNotHaveCards.contains(card);
    bool willHaveCard = false;
    bool shouldRestorePreviousState = false;
    
    if (currentlyHas) {
      // Has -> Unknown
      // When undoing a "has" marking, we need to restore the previous state
      shouldRestorePreviousState = true;
    } else if (currentlyDoesNotHave) {
      // Doesn't Have -> Has
      willHaveCard = true;
    } else {
      // Unknown -> Doesn't Have (willHaveCard stays false)
    }

    final updatedPlayers = widget.game.players.map((p) {
      if (p.name == player.name) {
        // Update the clicked player
        final newKnownClueCards = Set<ClueCard>.from(p.knownCards);
        final newDoesNotHaveClueCards = Set<ClueCard>.from(p.doesNotHaveCards);
        
        if (currentlyHas) {
          // Has -> Unknown
          newKnownClueCards.remove(card);
        } else if (currentlyDoesNotHave) {
          // Doesn't Have -> Has
          newDoesNotHaveClueCards.remove(card);
          newKnownClueCards.add(card);
        } else {
          // Unknown -> Doesn't Have
          newDoesNotHaveClueCards.add(card);
        }
        
        return p.copyWith(
          knownCards: newKnownClueCards,
          doesNotHaveCards: newDoesNotHaveClueCards,
        );
      } else {
        final newKnownClueCards = Set<ClueCard>.from(p.knownCards);
        final newDoesNotHaveClueCards = Set<ClueCard>.from(p.doesNotHaveCards);
        
        if (willHaveCard) {
          // Someone else has the card, so this player doesn't have it
          newDoesNotHaveClueCards.add(card);
        } else if (shouldRestorePreviousState) {
          // Restore the previous state from history
          // Get the previous state for this player and card
          if (_gameHistory.length > 1) {
            final previousState = _gameHistory[_gameHistory.length - 2]; // Last state before current
            final previousPlayer = previousState.players.firstWhere(
              (prevP) => prevP.name == p.name,
              orElse: () => p,
            );
            
            // Restore the previous "doesn't have" status for this card
            if (previousPlayer.doesNotHaveCards.contains(card)) {
              newDoesNotHaveClueCards.add(card);
            } else {
              newDoesNotHaveClueCards.remove(card);
            }
          }
        }
        
        return p.copyWith(
          knownCards: newKnownClueCards,
          doesNotHaveCards: newDoesNotHaveClueCards,
        );
      }
    }).toList();

    final updatedGame = widget.game.copyWith(players: updatedPlayers);
    widget.onGameUpdated(updatedGame);
  }

  void _undo() {
    if (_canUndo()) {
      _currentHistoryIndex--;
      final previousState = _gameHistory[_currentHistoryIndex];
      widget.onGameUpdated(previousState);
    }
  }

  bool _canUndo() {
    return _currentHistoryIndex > 0;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildClueCardTypeSection('Suspects', ClueCards.suspects),
          const SizedBox(height: 24),
          _buildClueCardTypeSection('Weapons', ClueCards.weapons),
          const SizedBox(height: 24),
          _buildClueCardTypeSection('Rooms', ClueCards.rooms),
          const SizedBox(height: 24),
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.grid_on,
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Clue Tracking Grid',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'First tap: mark as "doesn\'t have". Second tap: mark as "has" and lock row. Uncheck a "has" marking to restore the row to its previous state.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildClueCardTypeSection(String title, List<ClueCard> cards) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: [
              _buildTableHeader(),
              ...cards.map((card) => _buildClueCardRow(card)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer.withValues(alpha: 0.3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 100),
          ...widget.game.players.map((player) => Expanded(
            child: Text(
              player.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildClueCardRow(ClueCard card) {
    final isLastRemaining = _isLastRemainingCard(card);
    
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: isLastRemaining 
            ? Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1)
            : null,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
          left: isLastRemaining 
              ? BorderSide(
                  color: Theme.of(context).colorScheme.secondary,
                  width: 3,
                )
              : BorderSide.none,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Row(
              children: [
                Text(
                  card.emoji,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          card.name,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: _isLastRemainingCard(card) 
                                ? FontWeight.bold 
                                : FontWeight.w500,
                            color: _isLastRemainingCard(card)
                                ? Theme.of(context).colorScheme.secondary
                                : null,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (_isLastRemainingCard(card)) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.star,
                          size: 14,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          ...widget.game.players.map((player) => Expanded(
            child: _buildClueCardStatusButton(player, card),
          )),
        ],
      ),
    );
  }

  Widget _buildClueCardStatusButton(Player player, ClueCard card) {
    final hasClueCard = player.knownCards.contains(card);
    final doesNotHave = player.doesNotHaveCards.contains(card);
    final playerWithCard = _getPlayerWithCard(card);
    
    // Determine if this button should be disabled
    // It's disabled if: another player has the card AND this player doesn't have it
    final isDisabled = playerWithCard != null && playerWithCard.name != player.name;
    
    Color? backgroundColor;
    Color? iconColor;
    IconData icon;
    
    if (hasClueCard) {
      backgroundColor = const Color(0xFF2E7D32); // Forest green
      iconColor = Colors.white;
      icon = Icons.check_circle;
    } else if (doesNotHave) {
      backgroundColor = Theme.of(context).colorScheme.error.withValues(alpha: 0.2);
      iconColor = Theme.of(context).colorScheme.error;
      icon = Icons.cancel;
    } else if (isDisabled) {
      // Locked state - another player has this card
      backgroundColor = Theme.of(context).colorScheme.surfaceContainer.withValues(alpha: 0.1);
      iconColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2);
      icon = Icons.lock_outline;
    } else {
      backgroundColor = Theme.of(context).colorScheme.surfaceContainer.withValues(alpha: 0.3);
      iconColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5);
      icon = Icons.help_outline;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: isDisabled ? null : () => _toggleClueCardStatus(player, card),
          child: Container(
            height: 36,
            child: Icon(
              icon,
              size: 20,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Legend',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildLegendItem(
                Icons.check_circle,
                'Has Card',
                Theme.of(context).colorScheme.primary,
              )),
              Expanded(child: _buildLegendItem(
                Icons.cancel,
                'Doesn\'t Have',
                Theme.of(context).colorScheme.error,
              )),
              Expanded(child: _buildLegendItem(
                Icons.help_outline,
                'Unknown',
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              )),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildLegendItem(
                Icons.lock_outline,
                'Locked',
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
              )),
              Expanded(child: _buildLegendItem(
                Icons.star,
                'Last Remaining',
                Theme.of(context).colorScheme.secondary,
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}