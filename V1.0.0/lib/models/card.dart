enum CardType { suspect, weapon, room }

class ClueCard {
  final String name;
  final CardType type;
  final String emoji;

  const ClueCard({
    required this.name,
    required this.type,
    required this.emoji,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'type': type.name,
    'emoji': emoji,
  };

  factory ClueCard.fromJson(Map<String, dynamic> json) => ClueCard(
    name: json['name'],
    type: CardType.values.firstWhere((e) => e.name == json['type']),
    emoji: json['emoji'],
  );

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is ClueCard && runtimeType == other.runtimeType && name == other.name;

  @override
  int get hashCode => name.hashCode;
}

class ClueCards {
  static const List<ClueCard> suspects = [
    ClueCard(name: 'Miss Scarlet', type: CardType.suspect, emoji: '👩‍🦰'),
    ClueCard(name: 'Colonel Mustard', type: CardType.suspect, emoji: '👨‍🦳'),
    ClueCard(name: 'Mrs. White', type: CardType.suspect, emoji: '👵'),
    ClueCard(name: 'Mr. Green', type: CardType.suspect, emoji: '👨‍💼'),
    ClueCard(name: 'Mrs. Peacock', type: CardType.suspect, emoji: '👩‍💼'),
    ClueCard(name: 'Professor Plum', type: CardType.suspect, emoji: '👨‍🎓'),
  ];

  static const List<ClueCard> weapons = [
    ClueCard(name: 'Knife', type: CardType.weapon, emoji: '🔪'),
    ClueCard(name: 'Candlestick', type: CardType.weapon, emoji: '🕯️'),
    ClueCard(name: 'Revolver', type: CardType.weapon, emoji: '🔫'),
    ClueCard(name: 'Rope', type: CardType.weapon, emoji: '🪢'),
    ClueCard(name: 'Lead Pipe', type: CardType.weapon, emoji: '🔧'),
    ClueCard(name: 'Wrench', type: CardType.weapon, emoji: '🔧'),
  ];

  static const List<ClueCard> rooms = [
    ClueCard(name: 'Kitchen', type: CardType.room, emoji: '🍳'),
    ClueCard(name: 'Ballroom', type: CardType.room, emoji: '💃'),
    ClueCard(name: 'Conservatory', type: CardType.room, emoji: '🌿'),
    ClueCard(name: 'Dining Room', type: CardType.room, emoji: '🍽️'),
    ClueCard(name: 'Billiard Room', type: CardType.room, emoji: '🎱'),
    ClueCard(name: 'Library', type: CardType.room, emoji: '📚'),
    ClueCard(name: 'Lounge', type: CardType.room, emoji: '🛋️'),
    ClueCard(name: 'Hall', type: CardType.room, emoji: '🏛️'),
    ClueCard(name: 'Study', type: CardType.room, emoji: '📖'),
  ];

  static List<ClueCard> get allCards => [...suspects, ...weapons, ...rooms];
}