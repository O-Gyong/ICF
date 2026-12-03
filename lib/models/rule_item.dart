/// Firestore `icf-data/rules` 항목 모델.
class RuleItem {
  const RuleItem({
    required this.id,
    required this.title,
    this.desc = '',
  });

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
    return <String, dynamic>{
      'id': id,
      'title': title,
      'desc': desc,
    };
  }

  RuleItem copyWith({String? id, String? title, String? desc}) {
    return RuleItem(
      id: id ?? this.id,
      title: title ?? this.title,
      desc: desc ?? this.desc,
    );
  }
}
