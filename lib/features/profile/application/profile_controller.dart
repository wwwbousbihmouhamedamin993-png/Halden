import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halden/features/exercises/domain/exercise.dart';
import 'package:halden/features/profile/data/profile_repository.dart';
import 'package:halden/features/profile/domain/user_profile.dart';
import 'package:halden/features/training/domain/training_goal.dart';

class ProfileController extends Notifier<UserProfile> {
  ProfileRepository get _repo => ref.read(profileRepositoryProvider);

  @override
  UserProfile build() => _repo.load();

  void _update(UserProfile next) {
    state = next;
    unawaited(_repo.save(next));
  }

  void setName(String name) {
    final clean = name.replaceAll('\n', ' ').trim();
    _update(state.copyWith(name: String.fromCharCodes(clean.runes.take(32))));
  }

  void setAvatarPreset(AvatarPreset preset) => _update(state.copyWith(avatarPreset: preset, avatarPath: () => null));

  Future<void> setAvatarPhoto(String pickedPath) async {
    final stored = await _repo.storeAvatar(pickedPath);
    _update(state.copyWith(avatarPath: () => stored));
  }

  Future<void> removeAvatarPhoto() async {
    await _repo.deleteAvatars();
    _update(state.copyWith(avatarPath: () => null));
  }

  /// Toggles one of the two primary goals; at least one stays selected.
  void toggleGoal(TrainingGoal goal) {
    final next = {...state.goals};
    if (next.contains(goal)) {
      if (next.length > 1) next.remove(goal);
    } else {
      next.add(goal);
    }
    _update(state.copyWith(goals: next));
  }

  /// Sets the resolved goal directly (Profile goal picker).
  void setGoal(TrainingGoal goal) => _update(
    state.copyWith(
      goals: goal == TrainingGoal.both ? {TrainingGoal.lastLonger, TrainingGoal.strongerErections} : {goal},
    ),
  );

  void setStartingLevel(ExerciseLevel level) => _update(state.copyWith(startingLevel: level));

  void togglePriority(String priority) {
    final next = {...state.priorities};
    if (next.contains(priority)) {
      if (next.length > 1) next.remove(priority);
    } else {
      next.add(priority);
    }
    _update(state.copyWith(priorities: next));
  }

  void setDoctorAdvisoryNoted({required bool noted}) => _update(state.copyWith(doctorAdvisoryNoted: noted));

  Future<void> clear() async {
    state = const UserProfile();
    await _repo.clear();
  }
}

final profileControllerProvider = NotifierProvider<ProfileController, UserProfile>(ProfileController.new);
