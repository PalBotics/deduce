import 'package:deduce/models/player.dart';
import 'package:deduce/models/suggestion.dart';
import 'package:deduce/models/card.dart';

class ClueGame {
  final String id;
  final List<Player> players;
  final List<Suggestion> suggestions;
  final DateTime startTime;
  final DateTime? endTime;
  final String notes;
  final Player? winner;

  ClueGame({
    required this.id,
    required this.players,
    List<Suggestion>? suggestions,
    required this.startTime,
    this.endTime,
    this.notes = '',
    this.winner,
  }) : suggestions = suggestions ?? [];

  ClueGame copyWith({
    String? id,
    List<Player>? players,
    List<Suggestion>? suggestions,
    DateTime? startTime,
    DateTime? endTime,
    String? notes,
    Player? winner,
  }) => ClueGame(
    id: id ?? this.id,
    players: players ?? this.players,
    suggestions: suggestions ?? this.suggestions,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    notes: notes ?? this.notes,
    winner: winner ?? this.winner,
  );

  bool get isComplete => endTime != null;

  Duration get gameDuration => (endTime ?? DateTime.now()).difference(startTime);

  Map<String, dynamic> toJson() => {
    'id': id,
    'players': players.map((player) => player.toJson()).toList(),
    'suggestions': suggestions.map((suggestion) => suggestion.toJson()).toList(),
    'startTime': startTime.toIso8601String(),
    'endTime': endTime?.toIso8601String(),
    'notes': notes,
    'winner': winner?.toJson(),
  };

  factory ClueGame.fromJson(Map<String, dynamic> json) => ClueGame(
    id: json['id'],
    players: (json['players'] as List<dynamic>)
        .map((playerJson) => Player.fromJson(playerJson))
        .toList(),
    suggestions: (json['suggestions'] as List<dynamic>)
        .map((suggestionJson) => Suggestion.fromJson(suggestionJson))
        .toList(),
    startTime: DateTime.parse(json['startTime']),
    endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
    notes: json['notes'] ?? '',
    winner: json['winner'] != null ? Player.fromJson(json['winner']) : null,
  );
}