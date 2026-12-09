import 'package:equatable/equatable.dart';

/// Firestore `icf-data/rules` 도메인 엔티티.
class RuleItem extends Equatable {
  const RuleItem({required this.id, required this.title, this.desc = ''});

  final String id;
  final String title;
  final String desc;

  factory RuleItem.fromJson(Map<String, dynamic> json) {
    return RuleItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      desc: json['desc']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toFirestoreJson() {
    return <String, dynamic>{'id': id, 'title': title, 'desc': desc};
  }

  RuleItem copyWith({String? id, String? title, String? desc}) {
    return RuleItem(
      id: id ?? this.id,
      title: title ?? this.title,
      desc: desc ?? this.desc,
    );
  }

  @override
  List<Object?> get props => [id, title, desc];
}
