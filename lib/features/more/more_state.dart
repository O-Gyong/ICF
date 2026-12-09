import 'package:equatable/equatable.dart';

/// '더보기' 탭 MVI 단일 불변 UI 상태.
class MoreState extends Equatable {
  const MoreState({
    this.totalSkills = 0,
    this.completedSkills = 0,
    this.rulesCount = 0,
    this.isRemoteConnected = false,
  });

  final int totalSkills;
  final int completedSkills;
  final int rulesCount;
  final bool isRemoteConnected;

  int get skillCompletionPercent =>
      totalSkills == 0 ? 0 : ((completedSkills / totalSkills) * 100).round();

  MoreState copyWith({
    int? totalSkills,
    int? completedSkills,
    int? rulesCount,
    bool? isRemoteConnected,
  }) {
    return MoreState(
      totalSkills: totalSkills ?? this.totalSkills,
      completedSkills: completedSkills ?? this.completedSkills,
      rulesCount: rulesCount ?? this.rulesCount,
      isRemoteConnected: isRemoteConnected ?? this.isRemoteConnected,
    );
  }

  @override
  List<Object?> get props => [
    totalSkills,
    completedSkills,
    rulesCount,
    isRemoteConnected,
  ];
}
