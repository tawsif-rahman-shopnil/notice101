import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_switches.freezed.dart';
part 'debug_switches.g.dart';

/// Switches that make the mock API misbehave on purpose.
///
/// The brief asks for no random errors: a failure happens only when one of
/// these is on, and the "next ..." switches turn themselves off after one use.
@freezed
abstract class DebugSwitchesState with _$DebugSwitchesState {
  const factory DebugSwitchesState({
    @Default(false) bool failNextLoad,
    @Default(false) bool failNextSave,
    @Default(false) bool serveEmpty,
  }) = _DebugSwitchesState;
}

@Riverpod(keepAlive: true)
class DebugSwitches extends _$DebugSwitches {
  @override
  DebugSwitchesState build() => const DebugSwitchesState();

  void setFailNextLoad(bool value) =>
      state = state.copyWith(failNextLoad: value);

  void setFailNextSave(bool value) =>
      state = state.copyWith(failNextSave: value);

  void setServeEmpty(bool value) => state = state.copyWith(serveEmpty: value);

  /// Returns true once if the next load should fail, then clears the switch.
  bool consumeLoadFailure() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  /// Returns true once if the next save should fail, then clears the switch.
  bool consumeSaveFailure() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }
}
