import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halden/features/training/domain/check_in.dart';

/// Where the user is in the four-question check-in.
@immutable
class CheckInDraft {
  const CheckInDraft({this.index = 0, this.ratings = const {}});

  final int index;
  final Map<CheckInQuestion, int> ratings;

  static const questions = CheckInQuestion.values;

  CheckInQuestion get question => questions[index];
  int? get rating => ratings[question];
  bool get isFirst => index == 0;
  bool get isLast => index == questions.length - 1;
  bool get canContinue => rating != null;
  bool get isComplete => questions.every(ratings.containsKey);
  double get progress => (index + 1) / questions.length;
}

class CheckInDraftController extends Notifier<CheckInDraft> {
  @override
  CheckInDraft build() => const CheckInDraft();

  void rate(int value) {
    final v = value.clamp(CheckInScoring.minRating, CheckInScoring.maxRating);
    state = CheckInDraft(index: state.index, ratings: {...state.ratings, state.question: v});
  }

  void next() {
    if (!state.canContinue || state.isLast) return;
    state = CheckInDraft(index: state.index + 1, ratings: state.ratings);
  }

  void back() {
    if (state.isFirst) return;
    state = CheckInDraft(index: state.index - 1, ratings: state.ratings);
  }
}

final checkInDraftProvider = NotifierProvider.autoDispose<CheckInDraftController, CheckInDraft>(
  CheckInDraftController.new,
);
