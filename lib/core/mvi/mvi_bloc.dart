import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// 단방향 MVI 패턴 표준 베이스 Bloc.
///
/// - [Intent]: 사용자 액션 또는 시스템 입력 (`sealed class`)
/// - [State]: 화면을 렌더링하는 단일 불변 상태 (`Equatable`)
/// - [Effect]: 스낵바·다이얼로그·화면 이동 등 일회성 사이드 이펙트 (`sealed class`)
abstract class MviBloc<Intent, State, Effect> extends Bloc<Intent, State> {
  MviBloc(super.initialState);

  final StreamController<Effect> _effectController =
      StreamController<Effect>.broadcast();

  /// 일회성 사이드 이펙트 스트림.
  Stream<Effect> get effects => _effectController.stream;

  /// View에서 사용자 액션을 전달할 때 사용하는 MVI 표준 진입점.
  void dispatch(Intent intent) => add(intent);

  /// Bloc 내부에서 일회성 사이드 이펙트를 발행합니다.
  @protected
  void emitEffect(Effect effect) {
    if (!_effectController.isClosed) {
      _effectController.add(effect);
    }
  }

  @override
  Future<void> close() async {
    await _effectController.close();
    return super.close();
  }
}
