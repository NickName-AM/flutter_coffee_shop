import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/models/user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() => ref.watch(profileRepositoryProvider).load();

  void update({String? name, String? email}) {
    state = state.copyWith(name: name, email: email);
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
