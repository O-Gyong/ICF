import 'package:equatable/equatable.dart';

/// Firestore `icf-data/lineups` 도메인 엔티티.
class LineupQuarter extends Equatable {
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
    return <String, dynamic>{'id': id, 'quarter': quarter, 'players': players};
  }

  LineupQuarter copyWith({String? id, String? quarter, String? players}) {
    return LineupQuarter(
      id: id ?? this.id,
      quarter: quarter ?? this.quarter,
      players: players ?? this.players,
    );
  }

  @override
  List<Object?> get props => [id, quarter, players];
}
