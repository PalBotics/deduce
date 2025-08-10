import 'package:flutter/material.dart';
import 'package:deduce/models/clue_game.dart';

class NotesTab extends StatefulWidget {
  final ClueGame game;
  final Function(ClueGame) onGameUpdated;

  const NotesTab({
    super.key,
    required this.game,
    required this.onGameUpdated,
  });

  @override
  State<NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<NotesTab> {
  late TextEditingController _notesController;
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.game.notes);
    _notesController.addListener(_onNotesChanged);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _onNotesChanged() {
    if (!_hasUnsavedChanges) {
      setState(() {
        _hasUnsavedChanges = true;
      });
    }
  }

  void _saveNotes() {
    final updatedGame = widget.game.copyWith(notes: _notesController.text);
    widget.onGameUpdated(updatedGame);
    setState(() {
      _hasUnsavedChanges = false;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notes saved!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: _buildNotesSection(),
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
            Theme.of(context).colorScheme.tertiaryContainer,
            Theme.of(context).colorScheme.tertiaryContainer.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.note,
                color: Theme.of(context).colorScheme.tertiary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Detective Notes',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onTertiaryContainer,
                  ),
                ),
              ),
              if (_hasUnsavedChanges)
                ElevatedButton.icon(
                  onPressed: _saveNotes,
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: const Text(
                    'Save',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.tertiary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Jot down observations, deductions, and theories',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onTertiaryContainer.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildNotesInput(),
          const SizedBox(height: 20),
          _buildDeductionHelpers(),
        ],
      ),
    );
  }

  Widget _buildNotesInput() {
    return Expanded(
      flex: 1,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: TextField(
          controller: _notesController,
          maxLines: null,
          expands: true,
          textAlignVertical: TextAlignVertical.top,
          decoration: InputDecoration(
            hintText: 'Write your detective notes here...\n\nExample:\n• Col. Mustard showed me a room card when I suggested Kitchen\n• Mrs. Peacock denied having the Lead Pipe\n• The murder weapon might be the Candlestick...',
            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              height: 1.5,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(20),
          ),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildDeductionHelpers() {
    return Expanded(
      flex: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Deduction Helpers',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHelperCard(
                    'Process of Elimination',
                    'If you know which cards players have, you can deduce which cards they don\'t have.',
                    Icons.rule,
                    Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  _buildHelperCard(
                    'Response Patterns',
                    'Pay attention to who responds to suggestions and what they show.',
                    Icons.visibility,
                    Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 12),
                  _buildHelperCard(
                    'Card Counting',
                    'Track how many cards each player has. In standard Clue, each player should have 3 cards.',
                    Icons.calculate,
                    Theme.of(context).colorScheme.tertiary,
                  ),
                  const SizedBox(height: 12),
                  _buildHelperCard(
                    'Cross-Reference',
                    'Compare suggestions and responses to find contradictions or confirm theories.',
                    Icons.compare_arrows,
                    Theme.of(context).colorScheme.error,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelperCard(String title, String description, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}