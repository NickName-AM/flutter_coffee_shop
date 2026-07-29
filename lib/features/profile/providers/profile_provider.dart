import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/models/user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() => ref.watch(profileRepositoryProvider).load();

  void update({String? name, String? email, String? avatarAsset}) {
    state = state.copyWith(name: name, email: email, avatarAsset: avatarAsset);
    ref.read(profileRepositoryProvider).save(state);
  }

  /// Clears the signed-in user's details back to the app defaults (sign-out).
  void reset() {
    state = UserProfile.defaultProfile.copyWith(
      notificationsEnabled: state.notificationsEnabled,
    );
    ref.read(profileRepositoryProvider).save(state);
  }

  void setNotificationsEnabled(bool enabled) {
    state = state.copyWith(notificationsEnabled: enabled);
    ref.read(profileRepositoryProvider).save(state);
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);
