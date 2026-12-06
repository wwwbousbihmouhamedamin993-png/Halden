import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:halden/core/widgets/halden_lottie.dart';
import 'package:lottie/lottie.dart';

void main() {
  group('HaldenAnimation assets', () {
    for (final animation in HaldenAnimation.values) {
      test('${animation.name} parses as a small, square 30 fps comp', () async {
        final file = File(animation.assetPath);
        expect(file.existsSync(), isTrue, reason: '${file.path} is missing');

        final bytes = file.readAsBytesSync();
        expect(bytes.length, lessThan(30 * 1024));

        final composition = await LottieComposition.fromBytes(bytes);
        expect(composition.bounds.width, composition.bounds.height);
        expect(composition.bounds.width, greaterThan(0));
        expect(composition.frameRate, 30);
        final ms = composition.duration.inMilliseconds;
        expect(ms, inInclusiveRange(1400, 4100));
        expect(composition.layers, isNotEmpty);
      });
    }
  });
}
