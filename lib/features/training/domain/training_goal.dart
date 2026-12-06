enum TrainingGoal {
  lastLonger('Last longer', 'Build control and better timing'),
  strongerErections('Stronger erections', 'Build strength and firmness'),
  both('Both goals', 'Balanced release and strength work');

  const TrainingGoal(this.label, this.subtitle);
  final String label;
  final String subtitle;

  /// Resolves a multi-select of the two primary goals into one programme goal.
  static TrainingGoal resolve(Set<TrainingGoal> selected) {
    final longer = selected.contains(lastLonger) || selected.contains(both);
    final stronger = selected.contains(strongerErections) || selected.contains(both);
    if (longer && stronger) return both;
    if (stronger) return strongerErections;
    return lastLonger;
  }

  /// Release / Strength / Control split in percent.
  TrainingMix get mix => switch (this) {
    lastLonger => const TrainingMix(release: 50, strength: 20, control: 30),
    strongerErections => const TrainingMix(release: 25, strength: 50, control: 25),
    both => const TrainingMix(release: 40, strength: 35, control: 25),
  };

  String get sessionTitle => switch (this) {
    lastLonger => 'Release and steady control',
    strongerErections => 'Activate and build support',
    both => 'Release and activate',
  };
}

class TrainingMix {
  const TrainingMix({required this.release, required this.strength, required this.control});

  final int release;
  final int strength;
  final int control;
}
