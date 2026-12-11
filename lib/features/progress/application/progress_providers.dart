import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:halden/features/progress/domain/progress_insights.dart';
import 'package:halden/features/training/application/training_controller.dart';

final progressInsightsProvider = Provider<ProgressInsights>(
  (ref) => ProgressInsights.from(ref.watch(trainingControllerProvider), ref.watch(programmeCalendarProvider)),
);
