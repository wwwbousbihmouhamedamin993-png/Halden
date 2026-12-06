/// The 2-minute check-in: four 1–5 ratings, two per score.
///
/// NOTE: placeholder wording. Licensing for standard instruments (IIEF-5,
/// PEDT) is still open; until then these neutral items drive the scores.
enum CheckInQuestion {
  calmDelay('Ability to stay calm and delay finishing', CheckInArea.control),
  releaseTension('Releasing lower-body tension on demand', CheckInArea.control),
  firmness('Overall satisfaction with firmness', CheckInArea.strength),
  holdContractions('Consistency holding contractions cleanly', CheckInArea.strength);

  const CheckInQuestion(this.prompt, this.area);
  final String prompt;
  final CheckInArea area;
}

enum CheckInArea { control, strength }

abstract final class CheckInScoring {
  static const minRating = 1;
  static const maxRating = 5;

  /// Converts ratings (1–5 per question) into 0–100 Control and Strength
  /// scores, clamped to 25–98 so a single answer never reads as 0 or 100.
  static ({int control, int strength}) score(Map<CheckInQuestion, int> ratings) {
    int area(CheckInArea a) {
      final values = [
        for (final q in CheckInQuestion.values)
          if (q.area == a) ratings[q] ?? 3,
      ];
      final total = values.fold(0, (s, v) => s + v);
      return (total / (values.length * maxRating) * 100).round().clamp(25, 98);
    }

    return (control: area(CheckInArea.control), strength: area(CheckInArea.strength));
  }
}

/// Onboarding baseline questions. Each option maps to a starting score.
enum ControlBaseline {
  underOne('Under 1 minute', 28),
  oneToTwo('1 to 2 minutes', 38),
  twoToFive('2 to 5 minutes', 48),
  fiveToTen('5 to 10 minutes', 64),
  overTen('Over 10 minutes', 78);

  const ControlBaseline(this.label, this.score);
  final String label;
  final int score;
}

enum FirmnessBaseline {
  rarely('Rarely (under 20% of the time)', 30),
  sometimes('Sometimes (20–49%)', 44),
  often('Often (50–79%)', 56),
  usually('Usually (80–95%)', 72),
  almostAlways('Almost always (over 95%)', 84);

  const FirmnessBaseline(this.label, this.score);
  final String label;
  final int score;
}
