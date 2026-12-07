/// Firestore `icf-data/lineups` 항목 모델.
class LineupQuarter {
  const LineupQuarter({
    required this.id,
    required this.quarter,
    this.players = '',
  });

  final String id;
  final String quarter;
  final String players;

  factory LineupQuarter.fromJson(Map<String, dynamic> json) {
    return LineupQuarter(
      id: json['id']?.toString() ?? '',
      quarter: json['quarter']?.toString() ?? '',
      players: json['players']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toFirestoreJson() {
    return <String, dynamic>{
      'id': id,
      'quarter': quarter,
      'players': players,
    };
  }

  LineupQuarter copyWith({String? id, String? quarter, String? players}) {
    return LineupQuarter(
      id: id ?? this.id,
      quarter: quarter ?? this.quarter,
      players: players ?? this.players,
    );
  }
}
