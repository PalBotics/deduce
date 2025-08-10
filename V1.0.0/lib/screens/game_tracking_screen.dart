import 'package:flutter/material.dart';
import 'package:deduce/models/clue_game.dart';
import 'package:deduce/services/storage_service.dart';
import 'package:deduce/widgets/clue_tracking_grid.dart';
import 'package:deduce/widgets/suggestions_tab.dart';
import 'package:deduce/widgets/notes_tab.dart';

class GameTrackingScreen extends StatefulWidget {
  final ClueGame game;

  const GameTrackingScreen({super.key, required this.game});

  @override
  State<GameTrackingScreen> createState() => _GameTrackingScreenState();
}

class _GameTrackingScreenState extends State<GameTrackingScreen>
    with TickerProviderStateMixin {
  late ClueGame currentGame;
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    currentGame = widget.game;
    _tabController = TabController(length: 3, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _updateGame(ClueGame updatedGame) {
    setState(() {
      currentGame = updatedGame;
    });
    StorageService.saveCurrentGame(updatedGame);
  }

  Future<void> _endGame() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Game'),
        content: const Text('Are you sure you want to end this game? It will be saved to your history.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text(
              'End Game',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (result == true) {
      final completedGame = currentGame.copyWith(
        endTime: DateTime.now(),
      );
      await StorageService.saveGameToHistory(completedGame);
      await StorageService.clearCurrentGame();
      
      if (mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Clue Game'),
            Text(
              '${currentGame.players.length} players • ${currentGame.suggestions.length} suggestions',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _endGame,
            icon: const Icon(Icons.stop_circle_outlined),
            tooltip: 'End Game',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.grid_on), text: 'Tracking'),
            Tab(icon: Icon(Icons.chat), text: 'Suggestions'),
            Tab(icon: Icon(Icons.note), text: 'Notes'),
          ],
          labelStyle: const TextStyle(fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: TabBarView(
          controller: _tabController,
          children: [
            ClueTrackingGrid(
              game: currentGame,
              onGameUpdated: _updateGame,
            ),
            SuggestionsTab(
              game: currentGame,
              onGameUpdated: _updateGame,
            ),
            NotesTab(
              game: currentGame,
              onGameUpdated: _updateGame,
            ),
          ],
        ),
      ),
    );
  }
}