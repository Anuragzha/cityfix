import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  const service = OfflineIndiaPinLookupService();

  group('OfflineIndiaPinLookupService', () {
    test(
      'contains all 28 States and 8 Union Territories within India bounds',
      () {
        const states = OfflineIndiaPinLookupService.allStates;
        expect(states.length, 36);

        final stateCount = states
            .where((s) => s.regionType == IndiaRegionType.state)
            .length;
        final utCount = states
            .where((s) => s.regionType == IndiaRegionType.unionTerritory)
            .length;
        expect(stateCount, 28);
        expect(utCount, 8);

        for (final state in states) {
          expect(
            service.isWithinIndia(state.center),
            isTrue,
            reason: '${state.name} center must be inside India',
          );
        }

        for (final city in OfflineIndiaPinLookupService.majorCities) {
          expect(
            service.isWithinIndia(city.coordinates),
            isTrue,
            reason: '${city.name} coordinates must be inside India',
          );
        }
      },
    );

    test('resolves exact major Indian PIN codes deterministically', () async {
      final cases = <String, (String city, String stateCode)>{
        '110001': ('New Delhi', 'DL'),
        '160001': ('Chandigarh', 'CH'),
        '173205': ('Baddi', 'HP'),
        '194101': ('Leh', 'LA'),
        '248001': ('Dehradun', 'UK'),
        '396210': ('Daman', 'DH'),
        '400001': ('Mumbai', 'MH'),
        '403001': ('Panaji', 'GA'),
        '500001': ('Hyderabad', 'TS'),
        '560001': ('Bengaluru', 'KA'),
        '605001': ('Puducherry', 'PY'),
        '682001': ('Kochi', 'KL'),
        '682555': ('Kavaratti', 'LD'),
        '700001': ('Kolkata', 'WB'),
        '737101': ('Gangtok', 'SK'),
        '744101': ('Sri Vijaya Puram', 'AN'),
        '781001': ('Guwahati', 'AS'),
        '791111': ('Itanagar', 'AR'),
        '834001': ('Ranchi', 'JH'),
      };

      for (final entry in cases.entries) {
        final resolved = await service.lookupPinCode(entry.key);
        expect(resolved, isNotNull, reason: 'Failed for PIN ${entry.key}');
        expect(resolved!.city, entry.value.$1);
        expect(resolved.state.code, entry.value.$2);
        expect(resolved.precision, PinResolutionPrecision.exactPin);
        expect(service.isWithinIndia(resolved.coordinates), isTrue);
      }
    });

    test(
      'falls back cleanly to 3-digit district and 2-digit circle prefixes',
      () async {
        final baddiDistrict = await service.lookupPinCode('173999');
        expect(baddiDistrict, isNotNull);
        expect(baddiDistrict!.state.code, 'HP');
        expect(baddiDistrict.precision, PinResolutionPrecision.districtPrefix);

        final manipurPrefix = await service.lookupPinCode('795112');
        expect(manipurPrefix, isNotNull);
        expect(manipurPrefix!.state.code, 'MN');

        final telanganaFallback = await service.lookupPinCode('505001');
        expect(telanganaFallback, isNotNull);
        expect(telanganaFallback!.state.code, 'TS');
        expect(
          telanganaFallback.precision,
          PinResolutionPrecision.postalSubRegion,
        );
      },
    );

    test('rejects malformed or non-civilian PIN codes', () async {
      expect(service.isValidPinFormat('000000'), isFalse);
      expect(service.isValidPinFormat('900001'), isFalse);
      expect(service.isValidPinFormat('12345'), isFalse);
      expect(service.isValidPinFormat('abc123'), isFalse);
      expect(await service.lookupPinCode('000000'), isNull);
      expect(await service.lookupPinCode('1234'), isNull);
    });

    test('searches cities and finds nearest Indian state', () async {
      final hpCities = await service.searchCities('baddi');
      expect(hpCities.length, 1);
      expect(hpCities.first.stateCode, 'HP');
      expect(hpCities.first.primaryPinCode, '173205');

      final nearest = await service.findNearestState(
        const LatLng(12.97, 77.59),
      );
      expect(nearest?.code, 'KA');

      final baddiState = await service.findNearestState(
        const LatLng(30.9578, 76.7914),
      );
      expect(baddiState?.code, 'HP');

      final outsideIndia = await service.findNearestState(
        const LatLng(51.5074, -0.1278),
      );
      expect(outsideIndia, isNull);
    });
  });
}
