import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';

part 'practice_preferences.freezed.dart';
part 'practice_preferences.g.dart';

/// The preferences of the practice chapters played against the engine.
final practicePreferencesProvider = NotifierProvider<PracticePreferences, PracticePrefs>(
  PracticePreferences.new,
  name: 'PracticePreferencesProvider',
);

class PracticePreferences() extends Notifier<PracticePrefs> with PreferencesStorage<PracticePrefs> {
  @override
  @protected
  final prefCategory = PrefCategory.practice;

  @override
  PracticePrefs get defaults => PracticePrefs.defaults;

  @override
  PracticePrefs fromJson(Map<String, dynamic> json) => PracticePrefs.fromJson(json);

  @override
  PracticePrefs build() {
    return fetch();
  }

  Future<void> toggleHideBestMove() {
    return save(state.copyWith(hideBestMove: !state.hideBestMove));
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const PracticePrefs._() with _$PracticePrefs implements Serializable {
  const factory({
    /// Whether the best move is kept behind a button after a mistake, so that the player can try
    /// again without being told the answer.
    @Default(false) bool hideBestMove,
  }) = _PracticePrefs;

  static const defaults = PracticePrefs(hideBestMove: false);

  factory fromJson(Map<String, dynamic> json) {
    try {
      return _$PracticePrefsFromJson(json);
    } catch (_) {
      return defaults;
    }
  }
}
