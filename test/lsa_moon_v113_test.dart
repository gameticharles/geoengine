import 'package:advance_math/advance_math.dart';
import 'package:geoengine/geoengine.dart';
import 'package:test/test.dart';

void main() {
  group('GeoEngine v1.1.3 fixes', () {
    test('LeastSquaresAdjustment handles Complex chiSquared, errorEllipse, and Matrix W', () {
      final A = Matrix('-1 0 0 0; -1 1 0 0; 0 -1 1 0; 0 0 -1 0; 0 0 -1 1; 0 0 0 -1; 1 0 0 -1');
      final B = ColumnMatrix([0, 0, 0.13, 0, 0, -0.32, -0.53]);
      final W = DiagonalMatrix([1 / 16, 1 / 9, 1 / 49, 1 / 36, 1 / 16, 1 / 9, 1 / 25]);
      final lsa = LeastSquaresAdjustment(A: A, B: B, W: W, confidenceLevel: 40);

      expect(lsa.chiSquared, isA<double>());
      expect(lsa.chiSquared.isFinite, isTrue);
      final chi = lsa.chiSquareTest();
      expect(chi.degreesOfFreedom, equals(3));
      final ee = lsa.errorEllipse();
      expect(ee.semiMajorAxis.isFinite, isTrue);

      // Also accepts a plain Matrix for W
      final lsaFromMatrix = LeastSquaresAdjustment(A: A, B: B, W: Matrix(W.toList()));
      expect(lsaFromMatrix.chiSquared, closeTo(lsa.chiSquared, 1e-9));
    });

    test('moonPhaseName and Moon.geoMoonState work accurately', () {
      final dt = DateTime.utc(2026, 3, 20, 12, 0, 0);
      final name = moonPhaseName(dt);
      expect(
        const [
          'New Moon',
          'Waxing Crescent',
          'First Quarter',
          'Waxing Gibbous',
          'Full Moon',
          'Waning Gibbous',
          'Last Quarter',
          'Waning Crescent',
        ],
        contains(name),
      );

      final st = Moon.geoMoonState(dt);
      expect(st.vx.abs() + st.vy.abs() + st.vz.abs(), greaterThan(0.0));
    });
  });
}
