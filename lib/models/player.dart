import 'package:deduce/models/card.dart';

class Player {
  final String name;
  final String emoji;
  final Set<ClueCard> knownCards;
  final Set<ClueCard> doesNotHaveCards;

  Player({
    required this.name,
    required this.emoji,
    Set<ClueCard>? knownCards,
    Set<ClueCard>? doesNotHaveCards,
  }) : knownCards = knownCards ?? {},
       doesNotHaveCards = doesNotHaveCards ?? {};

  Player copyWith({
    String? name,
    String? emoji,
    Set<ClueCard>? knownCards,
    Set<ClueCard>? doesNotHaveCards,
  }) => Player(
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    knownCards: knownCards ?? this.knownCards,
    doesNotHaveCards: doesNotHaveCards ?? this.doesNotHaveCards,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'emoji': emoji,
    'knownCards': knownCards.map((card) => card.toJson()).toList(),
    'doesNotHaveCards': doesNotHaveCards.map((card) => card.toJson()).toList(),
  };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
    name: json['name'],
    emoji: json['emoji'],
    knownCards: (json['knownCards'] as List<dynamic>)
        .map((cardJson) => ClueCard.fromJson(cardJson))
        .toSet(),
    doesNotHaveCards: (json['doesNotHaveCards'] as List<dynamic>)
        .map((cardJson) => ClueCard.fromJson(cardJson))
        .toSet(),
  );

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is Player && runtimeType == other.runtimeType && name == other.name;

  @override
  int get hashCode => name.hashCode;
}