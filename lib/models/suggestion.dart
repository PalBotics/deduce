import 'package:deduce/models/card.dart';
import 'package:deduce/models/player.dart';

class Suggestion {
  final Player suggestingPlayer;
  final ClueCard suspect;
  final ClueCard weapon;
  final ClueCard room;
  final Player? respondingPlayer;
  final ClueCard? shownClueCard;
  final DateTime timestamp;
  final bool isAccusation;

  Suggestion({
    required this.suggestingPlayer,
    required this.suspect,
    required this.weapon,
    required this.room,
    this.respondingPlayer,
    this.shownClueCard,
    required this.timestamp,
    this.isAccusation = false,
  });

  Map<String, dynamic> toJson() => {
    'suggestingPlayer': suggestingPlayer.toJson(),
    'suspect': suspect.toJson(),
    'weapon': weapon.toJson(),
    'room': room.toJson(),
    'respondingPlayer': respondingPlayer?.toJson(),
    'shownClueCard': shownClueCard?.toJson(),
    'timestamp': timestamp.toIso8601String(),
    'isAccusation': isAccusation,
  };

  factory Suggestion.fromJson(Map<String, dynamic> json) => Suggestion(
    suggestingPlayer: Player.fromJson(json['suggestingPlayer']),
    suspect: ClueCard.fromJson(json['suspect']),
    weapon: ClueCard.fromJson(json['weapon']),
    room: ClueCard.fromJson(json['room']),
    respondingPlayer: json['respondingPlayer'] != null 
        ? Player.fromJson(json['respondingPlayer']) 
        : null,
    shownClueCard: json['shownClueCard'] != null 
        ? ClueCard.fromJson(json['shownClueCard']) 
        : null,
    timestamp: DateTime.parse(json['timestamp']),
    isAccusation: json['isAccusation'] ?? false,
  );
}