import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Settings state provider.
final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});

class SettingsState {
  final bool notificationsEnabled;
  final bool profilePublic;

  const SettingsState({
    this.notificationsEnabled = true,
    this.profilePublic = true,
  });

  SettingsState copyWith({
    bool? notificationsEnabled,
    bool? profilePublic,
  }) {
    return SettingsState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      profilePublic: profilePublic ?? this.profilePublic,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState());

  void toggleNotifications(bool value) {
    state = state.copyWith(notificationsEnabled: value);
  }

  void toggleProfilePublic(bool value) {
    state = state.copyWith(profilePublic: value);
  }
}
