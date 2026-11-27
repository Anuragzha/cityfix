import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

/// Administrative classification within India.
enum IndiaRegionType {
  state('State'),
  unionTerritory('Union Territory');

  const IndiaRegionType(this.label);
  final String label;
}

/// Precision level achieved when resolving an Indian 6-digit PIN code offline.
enum PinResolutionPrecision {
  exactPin('Exact PIN'),
  districtPrefix('Sorting District'),
  postalSubRegion('Postal Circle');

  const PinResolutionPrecision(this.label);
  final String label;
}

/// Immutable metadata for one of India's 28 States or 8 Union Territories.
@immutable
class IndiaState {
  const IndiaState({
    required this.code,
    required this.name,
    required this.capital,
    required this.regionType,
    required this.center,
    required this.pinPrefixes,
  });

  final String code;
  final String name;
  final String capital;
  final IndiaRegionType regionType;
  final LatLng center;
  final List<String> pinPrefixes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is IndiaState && other.code == code);

  @override
  int get hashCode => code.hashCode;
}

/// Immutable metadata for an Indian city or municipal hub.
@immutable
class IndiaCity {
  const IndiaCity({
    required this.name,
    required this.stateCode,
    required this.stateName,
    required this.primaryPinCode,
    required this.coordinates,
    this.isCapital = false,
  });

  final String name;
  final String stateCode;
  final String stateName;
  final String primaryPinCode;
  final LatLng coordinates;
  final bool isCapital;

  String get displayLabel => '$name, $stateCode';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IndiaCity &&
          other.name == name &&
          other.stateCode == stateCode &&
          other.primaryPinCode == primaryPinCode);

  @override
  int get hashCode => Object.hash(name, stateCode, primaryPinCode);
}

/// Deterministic offline or geocoded resolution of an Indian 6-digit PIN code.
@immutable
class PinCodeResolution {
  const PinCodeResolution({
    required this.pinCode,
    required this.city,
    required this.district,
    required this.state,
    required this.coordinates,
    required this.precision,
  });

  final String pinCode;
  final String city;
  final String district;
  final IndiaState state;
  final LatLng coordinates;
  final PinResolutionPrecision precision;

  String get formattedLocation => '$city, ${state.name} ($pinCode)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PinCodeResolution &&
          other.pinCode == pinCode &&
          other.city == city &&
          other.district == district &&
          other.state == state &&
          other.coordinates == coordinates &&
          other.precision == precision);

  @override
  int get hashCode =>
      Object.hash(pinCode, city, district, state, coordinates, precision);
}

/// Service interface for Indian PIN code lookup, city search, and bounds checks.
abstract interface class LocationLookupService {
  Future<PinCodeResolution?> lookupPinCode(String pinCode);
  Future<List<IndiaCity>> searchCities(String query, {String? stateCode});
  Future<IndiaState?> findNearestState(LatLng coordinates);
  bool isValidPinFormat(String pinCode);
  bool isWithinIndia(LatLng coordinates);
}

@immutable
class _PinPrefixTarget {
  const _PinPrefixTarget({
    required this.city,
    required this.district,
    required this.stateCode,
    required this.coordinates,
  });

  final String city;
  final String district;
  final String stateCode;
  final LatLng coordinates;
}

/// Deterministic offline Indian PIN code and municipal directory covering all
/// 28 States, 8 Union Territories, and major cities with strictly India-only coordinates.
class OfflineIndiaPinLookupService implements LocationLookupService {
  const OfflineIndiaPinLookupService();

  static const double minLatitude = 6.4;
  static const double maxLatitude = 37.2;
  static const double minLongitude = 68.0;
  static const double maxLongitude = 97.5;

  static final RegExp _indiaPinPattern = RegExp(r'^[1-8]\d{5}$');

  /// All 28 Indian States and 8 Union Territories (36 total).
  static const List<IndiaState> allStates = <IndiaState>[
    // 28 States
    IndiaState(
      code: 'AP',
      name: 'Andhra Pradesh',
      capital: 'Amaravati',
      regionType: IndiaRegionType.state,
      center: LatLng(15.9129, 79.7400),
      pinPrefixes: <String>['51', '52', '53'],
    ),
    IndiaState(
      code: 'AR',
      name: 'Arunachal Pradesh',
      capital: 'Itanagar',
      regionType: IndiaRegionType.state,
      center: LatLng(28.2180, 94.7278),
      pinPrefixes: <String>['790', '791', '792'],
    ),
    IndiaState(
      code: 'AS',
      name: 'Assam',
      capital: 'Dispur',
      regionType: IndiaRegionType.state,
      center: LatLng(26.2006, 92.9376),
      pinPrefixes: <String>['78'],
    ),
    IndiaState(
      code: 'BR',
      name: 'Bihar',
      capital: 'Patna',
      regionType: IndiaRegionType.state,
      center: LatLng(25.5941, 85.1376),
      pinPrefixes: <String>['80', '81', '82', '84', '85'],
    ),
    IndiaState(
      code: 'CG',
      name: 'Chhattisgarh',
      capital: 'Raipur',
      regionType: IndiaRegionType.state,
      center: LatLng(21.2787, 81.8661),
      pinPrefixes: <String>['49'],
    ),
    IndiaState(
      code: 'GA',
      name: 'Goa',
      capital: 'Panaji',
      regionType: IndiaRegionType.state,
      center: LatLng(15.2993, 74.1240),
      pinPrefixes: <String>['403'],
    ),
    IndiaState(
      code: 'GJ',
      name: 'Gujarat',
      capital: 'Gandhinagar',
      regionType: IndiaRegionType.state,
      center: LatLng(22.2587, 71.1924),
      pinPrefixes: <String>['36', '37', '38', '39'],
    ),
    IndiaState(
      code: 'HR',
      name: 'Haryana',
      capital: 'Chandigarh',
      regionType: IndiaRegionType.state,
      center: LatLng(29.0588, 76.0856),
      pinPrefixes: <String>['12', '13'],
    ),
    IndiaState(
      code: 'HP',
      name: 'Himachal Pradesh',
      capital: 'Shimla',
      regionType: IndiaRegionType.state,
      center: LatLng(31.1048, 77.1734),
      pinPrefixes: <String>['17'],
    ),
    IndiaState(
      code: 'JH',
      name: 'Jharkhand',
      capital: 'Ranchi',
      regionType: IndiaRegionType.state,
      center: LatLng(23.6102, 85.2799),
      pinPrefixes: <String>[
        '814',
        '815',
        '816',
        '825',
        '826',
        '827',
        '828',
        '829',
        '83',
      ],
    ),
    IndiaState(
      code: 'KA',
      name: 'Karnataka',
      capital: 'Bengaluru',
      regionType: IndiaRegionType.state,
      center: LatLng(15.3173, 75.7139),
      pinPrefixes: <String>['56', '57', '58', '59'],
    ),
    IndiaState(
      code: 'KL',
      name: 'Kerala',
      capital: 'Thiruvananthapuram',
      regionType: IndiaRegionType.state,
      center: LatLng(10.8505, 76.2711),
      pinPrefixes: <String>['67', '68', '69'],
    ),
    IndiaState(
      code: 'MP',
      name: 'Madhya Pradesh',
      capital: 'Bhopal',
      regionType: IndiaRegionType.state,
      center: LatLng(23.2599, 77.4126),
      pinPrefixes: <String>['45', '46', '47', '48'],
    ),
    IndiaState(
      code: 'MH',
      name: 'Maharashtra',
      capital: 'Mumbai',
      regionType: IndiaRegionType.state,
      center: LatLng(19.7515, 75.7139),
      pinPrefixes: <String>['40', '41', '42', '43', '44'],
    ),
    IndiaState(
      code: 'MN',
      name: 'Manipur',
      capital: 'Imphal',
      regionType: IndiaRegionType.state,
      center: LatLng(24.6637, 93.9063),
      pinPrefixes: <String>['795'],
    ),
    IndiaState(
      code: 'ML',
      name: 'Meghalaya',
      capital: 'Shillong',
      regionType: IndiaRegionType.state,
      center: LatLng(25.4670, 91.3662),
      pinPrefixes: <String>['793', '794'],
    ),
    IndiaState(
      code: 'MZ',
      name: 'Mizoram',
      capital: 'Aizawl',
      regionType: IndiaRegionType.state,
      center: LatLng(23.1645, 92.9376),
      pinPrefixes: <String>['796'],
    ),
    IndiaState(
      code: 'NL',
      name: 'Nagaland',
      capital: 'Kohima',
      regionType: IndiaRegionType.state,
      center: LatLng(26.1584, 94.5624),
      pinPrefixes: <String>['797', '798'],
    ),
    IndiaState(
      code: 'OD',
      name: 'Odisha',
      capital: 'Bhubaneswar',
      regionType: IndiaRegionType.state,
      center: LatLng(20.9517, 85.0985),
      pinPrefixes: <String>['75', '76', '77'],
    ),
    IndiaState(
      code: 'PB',
      name: 'Punjab',
      capital: 'Chandigarh',
      regionType: IndiaRegionType.state,
      center: LatLng(31.1471, 75.3412),
      pinPrefixes: <String>['14', '15', '16'],
    ),
    IndiaState(
      code: 'RJ',
      name: 'Rajasthan',
      capital: 'Jaipur',
      regionType: IndiaRegionType.state,
      center: LatLng(27.0238, 74.2179),
      pinPrefixes: <String>['30', '31', '32', '33', '34'],
    ),
    IndiaState(
      code: 'SK',
      name: 'Sikkim',
      capital: 'Gangtok',
      regionType: IndiaRegionType.state,
      center: LatLng(27.5330, 88.5122),
      pinPrefixes: <String>['737'],
    ),
    IndiaState(
      code: 'TN',
      name: 'Tamil Nadu',
      capital: 'Chennai',
      regionType: IndiaRegionType.state,
      center: LatLng(11.1271, 78.6569),
      pinPrefixes: <String>['60', '61', '62', '63', '64'],
    ),
    IndiaState(
      code: 'TS',
      name: 'Telangana',
      capital: 'Hyderabad',
      regionType: IndiaRegionType.state,
      center: LatLng(18.1124, 79.0193),
      pinPrefixes: <String>['50'],
    ),
    IndiaState(
      code: 'TR',
      name: 'Tripura',
      capital: 'Agartala',
      regionType: IndiaRegionType.state,
      center: LatLng(23.9408, 91.9882),
      pinPrefixes: <String>['799'],
    ),
    IndiaState(
      code: 'UP',
      name: 'Uttar Pradesh',
      capital: 'Lucknow',
      regionType: IndiaRegionType.state,
      center: LatLng(26.8467, 80.9462),
      pinPrefixes: <String>[
        '20',
        '21',
        '22',
        '23',
        '24',
        '25',
        '26',
        '27',
        '28',
      ],
    ),
    IndiaState(
      code: 'UK',
      name: 'Uttarakhand',
      capital: 'Dehradun',
      regionType: IndiaRegionType.state,
      center: LatLng(30.0668, 79.0193),
      pinPrefixes: <String>['246', '248', '249', '262', '263'],
    ),
    IndiaState(
      code: 'WB',
      name: 'West Bengal',
      capital: 'Kolkata',
      regionType: IndiaRegionType.state,
      center: LatLng(22.9868, 87.8550),
      pinPrefixes: <String>['70', '71', '72', '73', '74'],
    ),

    // 8 Union Territories
    IndiaState(
      code: 'AN',
      name: 'Andaman and Nicobar Islands',
      capital: 'Sri Vijaya Puram',
      regionType: IndiaRegionType.unionTerritory,
      center: LatLng(11.6234, 92.7265),
      pinPrefixes: <String>['744'],
    ),
    IndiaState(
      code: 'CH',
      name: 'Chandigarh',
      capital: 'Chandigarh',
      regionType: IndiaRegionType.unionTerritory,
      center: LatLng(30.7333, 76.7794),
      pinPrefixes: <String>['160'],
    ),
    IndiaState(
      code: 'DH',
      name: 'Dadra and Nagar Haveli and Daman and Diu',
      capital: 'Daman',
      regionType: IndiaRegionType.unionTerritory,
      center: LatLng(20.3974, 72.8328),
      pinPrefixes: <String>['396'],
    ),
    IndiaState(
      code: 'DL',
      name: 'Delhi',
      capital: 'New Delhi',
      regionType: IndiaRegionType.unionTerritory,
      center: LatLng(28.6139, 77.2090),
      pinPrefixes: <String>['11'],
    ),
    IndiaState(
      code: 'JK',
      name: 'Jammu and Kashmir',
      capital: 'Srinagar',
      regionType: IndiaRegionType.unionTerritory,
      center: LatLng(33.7782, 76.5762),
      pinPrefixes: <String>['18', '19'],
    ),
    IndiaState(
      code: 'LA',
      name: 'Ladakh',
      capital: 'Leh',
      regionType: IndiaRegionType.unionTerritory,
      center: LatLng(34.1526, 77.5771),
      pinPrefixes: <String>['194'],
    ),
    IndiaState(
      code: 'LD',
      name: 'Lakshadweep',
      capital: 'Kavaratti',
      regionType: IndiaRegionType.unionTerritory,
      center: LatLng(10.5667, 72.6417),
      pinPrefixes: <String>['682'],
    ),
    IndiaState(
      code: 'PY',
      name: 'Puducherry',
      capital: 'Puducherry',
      regionType: IndiaRegionType.unionTerritory,
      center: LatLng(11.9416, 79.8083),
      pinPrefixes: <String>['605'],
    ),
  ];

  /// Major cities and municipal hubs across every Indian state & UT.
  static const List<IndiaCity> majorCities = <IndiaCity>[
    IndiaCity(
      name: 'New Delhi',
      stateCode: 'DL',
      stateName: 'Delhi',
      primaryPinCode: '110001',
      coordinates: LatLng(28.6139, 77.2090),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Gurugram',
      stateCode: 'HR',
      stateName: 'Haryana',
      primaryPinCode: '122001',
      coordinates: LatLng(28.4595, 77.0266),
    ),
    IndiaCity(
      name: 'Faridabad',
      stateCode: 'HR',
      stateName: 'Haryana',
      primaryPinCode: '121001',
      coordinates: LatLng(28.4089, 77.3178),
    ),
    IndiaCity(
      name: 'Ambala',
      stateCode: 'HR',
      stateName: 'Haryana',
      primaryPinCode: '134003',
      coordinates: LatLng(30.3782, 76.7767),
    ),
    IndiaCity(
      name: 'Chandigarh',
      stateCode: 'CH',
      stateName: 'Chandigarh',
      primaryPinCode: '160001',
      coordinates: LatLng(30.7333, 76.7794),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Ludhiana',
      stateCode: 'PB',
      stateName: 'Punjab',
      primaryPinCode: '141001',
      coordinates: LatLng(30.9010, 75.8573),
    ),
    IndiaCity(
      name: 'Amritsar',
      stateCode: 'PB',
      stateName: 'Punjab',
      primaryPinCode: '143001',
      coordinates: LatLng(31.6340, 74.8723),
    ),
    IndiaCity(
      name: 'Jalandhar',
      stateCode: 'PB',
      stateName: 'Punjab',
      primaryPinCode: '144001',
      coordinates: LatLng(31.3260, 75.5762),
    ),
    IndiaCity(
      name: 'Shimla',
      stateCode: 'HP',
      stateName: 'Himachal Pradesh',
      primaryPinCode: '171001',
      coordinates: LatLng(31.1048, 77.1734),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Baddi',
      stateCode: 'HP',
      stateName: 'Himachal Pradesh',
      primaryPinCode: '173205',
      coordinates: LatLng(30.9578, 76.7914),
    ),
    IndiaCity(
      name: 'Solan',
      stateCode: 'HP',
      stateName: 'Himachal Pradesh',
      primaryPinCode: '173212',
      coordinates: LatLng(30.9084, 77.0999),
    ),
    IndiaCity(
      name: 'Dharamshala',
      stateCode: 'HP',
      stateName: 'Himachal Pradesh',
      primaryPinCode: '176215',
      coordinates: LatLng(32.2190, 76.3234),
    ),
    IndiaCity(
      name: 'Jammu',
      stateCode: 'JK',
      stateName: 'Jammu and Kashmir',
      primaryPinCode: '180001',
      coordinates: LatLng(32.7266, 74.8570),
    ),
    IndiaCity(
      name: 'Srinagar',
      stateCode: 'JK',
      stateName: 'Jammu and Kashmir',
      primaryPinCode: '190001',
      coordinates: LatLng(34.0837, 74.7973),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Leh',
      stateCode: 'LA',
      stateName: 'Ladakh',
      primaryPinCode: '194101',
      coordinates: LatLng(34.1526, 77.5771),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Noida',
      stateCode: 'UP',
      stateName: 'Uttar Pradesh',
      primaryPinCode: '201301',
      coordinates: LatLng(28.5355, 77.3910),
    ),
    IndiaCity(
      name: 'Kanpur',
      stateCode: 'UP',
      stateName: 'Uttar Pradesh',
      primaryPinCode: '208001',
      coordinates: LatLng(26.4499, 80.3319),
    ),
    IndiaCity(
      name: 'Prayagraj',
      stateCode: 'UP',
      stateName: 'Uttar Pradesh',
      primaryPinCode: '211001',
      coordinates: LatLng(25.4358, 81.8463),
    ),
    IndiaCity(
      name: 'Varanasi',
      stateCode: 'UP',
      stateName: 'Uttar Pradesh',
      primaryPinCode: '221001',
      coordinates: LatLng(25.3176, 82.9739),
    ),
    IndiaCity(
      name: 'Lucknow',
      stateCode: 'UP',
      stateName: 'Uttar Pradesh',
      primaryPinCode: '226001',
      coordinates: LatLng(26.8467, 80.9462),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Agra',
      stateCode: 'UP',
      stateName: 'Uttar Pradesh',
      primaryPinCode: '282001',
      coordinates: LatLng(27.1767, 78.0081),
    ),
    IndiaCity(
      name: 'Dehradun',
      stateCode: 'UK',
      stateName: 'Uttarakhand',
      primaryPinCode: '248001',
      coordinates: LatLng(30.3165, 78.0322),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Haridwar',
      stateCode: 'UK',
      stateName: 'Uttarakhand',
      primaryPinCode: '249401',
      coordinates: LatLng(29.9457, 78.1642),
    ),
    IndiaCity(
      name: 'Jaipur',
      stateCode: 'RJ',
      stateName: 'Rajasthan',
      primaryPinCode: '302001',
      coordinates: LatLng(26.9124, 75.7873),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Udaipur',
      stateCode: 'RJ',
      stateName: 'Rajasthan',
      primaryPinCode: '313001',
      coordinates: LatLng(24.5854, 73.7125),
    ),
    IndiaCity(
      name: 'Jodhpur',
      stateCode: 'RJ',
      stateName: 'Rajasthan',
      primaryPinCode: '342001',
      coordinates: LatLng(26.2389, 73.0243),
    ),
    IndiaCity(
      name: 'Rajkot',
      stateCode: 'GJ',
      stateName: 'Gujarat',
      primaryPinCode: '360001',
      coordinates: LatLng(22.3039, 70.8022),
    ),
    IndiaCity(
      name: 'Ahmedabad',
      stateCode: 'GJ',
      stateName: 'Gujarat',
      primaryPinCode: '380001',
      coordinates: LatLng(23.0225, 72.5714),
    ),
    IndiaCity(
      name: 'Gandhinagar',
      stateCode: 'GJ',
      stateName: 'Gujarat',
      primaryPinCode: '382010',
      coordinates: LatLng(23.2156, 72.6369),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Vadodara',
      stateCode: 'GJ',
      stateName: 'Gujarat',
      primaryPinCode: '390001',
      coordinates: LatLng(22.3072, 73.1812),
    ),
    IndiaCity(
      name: 'Surat',
      stateCode: 'GJ',
      stateName: 'Gujarat',
      primaryPinCode: '395003',
      coordinates: LatLng(21.1702, 72.8311),
    ),
    IndiaCity(
      name: 'Daman',
      stateCode: 'DH',
      stateName: 'Dadra and Nagar Haveli and Daman and Diu',
      primaryPinCode: '396210',
      coordinates: LatLng(20.3974, 72.8328),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Silvassa',
      stateCode: 'DH',
      stateName: 'Dadra and Nagar Haveli and Daman and Diu',
      primaryPinCode: '396230',
      coordinates: LatLng(20.2739, 73.0196),
    ),
    IndiaCity(
      name: 'Mumbai',
      stateCode: 'MH',
      stateName: 'Maharashtra',
      primaryPinCode: '400001',
      coordinates: LatLng(19.0760, 72.8777),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Panaji',
      stateCode: 'GA',
      stateName: 'Goa',
      primaryPinCode: '403001',
      coordinates: LatLng(15.4909, 73.8278),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Pune',
      stateCode: 'MH',
      stateName: 'Maharashtra',
      primaryPinCode: '411001',
      coordinates: LatLng(18.5204, 73.8567),
    ),
    IndiaCity(
      name: 'Nashik',
      stateCode: 'MH',
      stateName: 'Maharashtra',
      primaryPinCode: '422001',
      coordinates: LatLng(19.9975, 73.7898),
    ),
    IndiaCity(
      name: 'Nagpur',
      stateCode: 'MH',
      stateName: 'Maharashtra',
      primaryPinCode: '440001',
      coordinates: LatLng(21.1458, 79.0882),
    ),
    IndiaCity(
      name: 'Indore',
      stateCode: 'MP',
      stateName: 'Madhya Pradesh',
      primaryPinCode: '452001',
      coordinates: LatLng(22.7196, 75.8577),
    ),
    IndiaCity(
      name: 'Bhopal',
      stateCode: 'MP',
      stateName: 'Madhya Pradesh',
      primaryPinCode: '462001',
      coordinates: LatLng(23.2599, 77.4126),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Jabalpur',
      stateCode: 'MP',
      stateName: 'Madhya Pradesh',
      primaryPinCode: '482001',
      coordinates: LatLng(23.1815, 79.9864),
    ),
    IndiaCity(
      name: 'Raipur',
      stateCode: 'CG',
      stateName: 'Chhattisgarh',
      primaryPinCode: '492001',
      coordinates: LatLng(21.2514, 81.6296),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Hyderabad',
      stateCode: 'TS',
      stateName: 'Telangana',
      primaryPinCode: '500001',
      coordinates: LatLng(17.3850, 78.4867),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Vijayawada',
      stateCode: 'AP',
      stateName: 'Andhra Pradesh',
      primaryPinCode: '520001',
      coordinates: LatLng(16.5062, 80.6480),
    ),
    IndiaCity(
      name: 'Visakhapatnam',
      stateCode: 'AP',
      stateName: 'Andhra Pradesh',
      primaryPinCode: '530001',
      coordinates: LatLng(17.6868, 83.2185),
    ),
    IndiaCity(
      name: 'Amaravati',
      stateCode: 'AP',
      stateName: 'Andhra Pradesh',
      primaryPinCode: '522020',
      coordinates: LatLng(16.5151, 80.5186),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Bengaluru',
      stateCode: 'KA',
      stateName: 'Karnataka',
      primaryPinCode: '560001',
      coordinates: LatLng(12.9716, 77.5946),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Mysuru',
      stateCode: 'KA',
      stateName: 'Karnataka',
      primaryPinCode: '570001',
      coordinates: LatLng(12.2958, 76.6394),
    ),
    IndiaCity(
      name: 'Hubballi',
      stateCode: 'KA',
      stateName: 'Karnataka',
      primaryPinCode: '580020',
      coordinates: LatLng(15.3647, 75.1240),
    ),
    IndiaCity(
      name: 'Chennai',
      stateCode: 'TN',
      stateName: 'Tamil Nadu',
      primaryPinCode: '600001',
      coordinates: LatLng(13.0827, 80.2707),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Puducherry',
      stateCode: 'PY',
      stateName: 'Puducherry',
      primaryPinCode: '605001',
      coordinates: LatLng(11.9416, 79.8083),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Madurai',
      stateCode: 'TN',
      stateName: 'Tamil Nadu',
      primaryPinCode: '625001',
      coordinates: LatLng(9.9252, 78.1198),
    ),
    IndiaCity(
      name: 'Coimbatore',
      stateCode: 'TN',
      stateName: 'Tamil Nadu',
      primaryPinCode: '641001',
      coordinates: LatLng(11.0168, 76.9558),
    ),
    IndiaCity(
      name: 'Kozhikode',
      stateCode: 'KL',
      stateName: 'Kerala',
      primaryPinCode: '673001',
      coordinates: LatLng(11.2588, 75.7804),
    ),
    IndiaCity(
      name: 'Kochi',
      stateCode: 'KL',
      stateName: 'Kerala',
      primaryPinCode: '682001',
      coordinates: LatLng(9.9312, 76.2673),
    ),
    IndiaCity(
      name: 'Kavaratti',
      stateCode: 'LD',
      stateName: 'Lakshadweep',
      primaryPinCode: '682555',
      coordinates: LatLng(10.5667, 72.6417),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Thiruvananthapuram',
      stateCode: 'KL',
      stateName: 'Kerala',
      primaryPinCode: '695001',
      coordinates: LatLng(8.5241, 76.9366),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Kolkata',
      stateCode: 'WB',
      stateName: 'West Bengal',
      primaryPinCode: '700001',
      coordinates: LatLng(22.5726, 88.3639),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Siliguri',
      stateCode: 'WB',
      stateName: 'West Bengal',
      primaryPinCode: '734001',
      coordinates: LatLng(26.7271, 88.3953),
    ),
    IndiaCity(
      name: 'Gangtok',
      stateCode: 'SK',
      stateName: 'Sikkim',
      primaryPinCode: '737101',
      coordinates: LatLng(27.3389, 88.6065),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Sri Vijaya Puram',
      stateCode: 'AN',
      stateName: 'Andaman and Nicobar Islands',
      primaryPinCode: '744101',
      coordinates: LatLng(11.6234, 92.7265),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Bhubaneswar',
      stateCode: 'OD',
      stateName: 'Odisha',
      primaryPinCode: '751001',
      coordinates: LatLng(20.2961, 85.8245),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Cuttack',
      stateCode: 'OD',
      stateName: 'Odisha',
      primaryPinCode: '753001',
      coordinates: LatLng(20.4625, 85.8830),
    ),
    IndiaCity(
      name: 'Guwahati',
      stateCode: 'AS',
      stateName: 'Assam',
      primaryPinCode: '781001',
      coordinates: LatLng(26.1445, 91.7362),
    ),
    IndiaCity(
      name: 'Dispur',
      stateCode: 'AS',
      stateName: 'Assam',
      primaryPinCode: '781006',
      coordinates: LatLng(26.1433, 91.7898),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Itanagar',
      stateCode: 'AR',
      stateName: 'Arunachal Pradesh',
      primaryPinCode: '791111',
      coordinates: LatLng(27.0844, 93.6053),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Shillong',
      stateCode: 'ML',
      stateName: 'Meghalaya',
      primaryPinCode: '793001',
      coordinates: LatLng(25.5788, 91.8933),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Imphal',
      stateCode: 'MN',
      stateName: 'Manipur',
      primaryPinCode: '795001',
      coordinates: LatLng(24.8170, 93.9368),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Aizawl',
      stateCode: 'MZ',
      stateName: 'Mizoram',
      primaryPinCode: '796001',
      coordinates: LatLng(23.7271, 92.7176),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Kohima',
      stateCode: 'NL',
      stateName: 'Nagaland',
      primaryPinCode: '797001',
      coordinates: LatLng(25.6751, 94.1086),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Agartala',
      stateCode: 'TR',
      stateName: 'Tripura',
      primaryPinCode: '799001',
      coordinates: LatLng(23.8315, 91.2868),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Patna',
      stateCode: 'BR',
      stateName: 'Bihar',
      primaryPinCode: '800001',
      coordinates: LatLng(25.5941, 85.1376),
      isCapital: true,
    ),
    IndiaCity(
      name: 'Gaya',
      stateCode: 'BR',
      stateName: 'Bihar',
      primaryPinCode: '823001',
      coordinates: LatLng(24.7914, 85.0002),
    ),
    IndiaCity(
      name: 'Jamshedpur',
      stateCode: 'JH',
      stateName: 'Jharkhand',
      primaryPinCode: '831001',
      coordinates: LatLng(22.8046, 86.2029),
    ),
    IndiaCity(
      name: 'Ranchi',
      stateCode: 'JH',
      stateName: 'Jharkhand',
      primaryPinCode: '834001',
      coordinates: LatLng(23.3441, 85.3096),
      isCapital: true,
    ),
  ];

  // Exact 6-digit hub & special enclave PINs
  static const Map<String, _PinPrefixTarget> _exactPins =
      <String, _PinPrefixTarget>{
        '110001': _PinPrefixTarget(
          city: 'New Delhi',
          district: 'Central Delhi',
          stateCode: 'DL',
          coordinates: LatLng(28.6139, 77.2090),
        ),
        '122001': _PinPrefixTarget(
          city: 'Gurugram',
          district: 'Gurugram',
          stateCode: 'HR',
          coordinates: LatLng(28.4595, 77.0266),
        ),
        '141001': _PinPrefixTarget(
          city: 'Ludhiana',
          district: 'Ludhiana',
          stateCode: 'PB',
          coordinates: LatLng(30.9010, 75.8573),
        ),
        '160001': _PinPrefixTarget(
          city: 'Chandigarh',
          district: 'Chandigarh',
          stateCode: 'CH',
          coordinates: LatLng(30.7333, 76.7794),
        ),
        '171001': _PinPrefixTarget(
          city: 'Shimla',
          district: 'Shimla',
          stateCode: 'HP',
          coordinates: LatLng(31.1048, 77.1734),
        ),
        '173205': _PinPrefixTarget(
          city: 'Baddi',
          district: 'Solan',
          stateCode: 'HP',
          coordinates: LatLng(30.9578, 76.7914),
        ),
        '173212': _PinPrefixTarget(
          city: 'Solan',
          district: 'Solan',
          stateCode: 'HP',
          coordinates: LatLng(30.9084, 77.0999),
        ),
        '176215': _PinPrefixTarget(
          city: 'Dharamshala',
          district: 'Kangra',
          stateCode: 'HP',
          coordinates: LatLng(32.2190, 76.3234),
        ),
        '180001': _PinPrefixTarget(
          city: 'Jammu',
          district: 'Jammu',
          stateCode: 'JK',
          coordinates: LatLng(32.7266, 74.8570),
        ),
        '190001': _PinPrefixTarget(
          city: 'Srinagar',
          district: 'Srinagar',
          stateCode: 'JK',
          coordinates: LatLng(34.0837, 74.7973),
        ),
        '194101': _PinPrefixTarget(
          city: 'Leh',
          district: 'Leh',
          stateCode: 'LA',
          coordinates: LatLng(34.1526, 77.5771),
        ),
        '201301': _PinPrefixTarget(
          city: 'Noida',
          district: 'Gautam Buddha Nagar',
          stateCode: 'UP',
          coordinates: LatLng(28.5355, 77.3910),
        ),
        '226001': _PinPrefixTarget(
          city: 'Lucknow',
          district: 'Lucknow',
          stateCode: 'UP',
          coordinates: LatLng(26.8467, 80.9462),
        ),
        '247667': _PinPrefixTarget(
          city: 'Roorkee',
          district: 'Haridwar',
          stateCode: 'UK',
          coordinates: LatLng(29.8543, 77.8880),
        ),
        '248001': _PinPrefixTarget(
          city: 'Dehradun',
          district: 'Dehradun',
          stateCode: 'UK',
          coordinates: LatLng(30.3165, 78.0322),
        ),
        '302001': _PinPrefixTarget(
          city: 'Jaipur',
          district: 'Jaipur',
          stateCode: 'RJ',
          coordinates: LatLng(26.9124, 75.7873),
        ),
        '362520': _PinPrefixTarget(
          city: 'Diu',
          district: 'Diu',
          stateCode: 'DH',
          coordinates: LatLng(20.7144, 70.9874),
        ),
        '380001': _PinPrefixTarget(
          city: 'Ahmedabad',
          district: 'Ahmedabad',
          stateCode: 'GJ',
          coordinates: LatLng(23.0225, 72.5714),
        ),
        '395003': _PinPrefixTarget(
          city: 'Surat',
          district: 'Surat',
          stateCode: 'GJ',
          coordinates: LatLng(21.1702, 72.8311),
        ),
        '396210': _PinPrefixTarget(
          city: 'Daman',
          district: 'Daman',
          stateCode: 'DH',
          coordinates: LatLng(20.3974, 72.8328),
        ),
        '396230': _PinPrefixTarget(
          city: 'Silvassa',
          district: 'Dadra and Nagar Haveli',
          stateCode: 'DH',
          coordinates: LatLng(20.2739, 73.0196),
        ),
        '400001': _PinPrefixTarget(
          city: 'Mumbai',
          district: 'Mumbai',
          stateCode: 'MH',
          coordinates: LatLng(19.0760, 72.8777),
        ),
        '403001': _PinPrefixTarget(
          city: 'Panaji',
          district: 'North Goa',
          stateCode: 'GA',
          coordinates: LatLng(15.4909, 73.8278),
        ),
        '411001': _PinPrefixTarget(
          city: 'Pune',
          district: 'Pune',
          stateCode: 'MH',
          coordinates: LatLng(18.5204, 73.8567),
        ),
        '440001': _PinPrefixTarget(
          city: 'Nagpur',
          district: 'Nagpur',
          stateCode: 'MH',
          coordinates: LatLng(21.1458, 79.0882),
        ),
        '452001': _PinPrefixTarget(
          city: 'Indore',
          district: 'Indore',
          stateCode: 'MP',
          coordinates: LatLng(22.7196, 75.8577),
        ),
        '462001': _PinPrefixTarget(
          city: 'Bhopal',
          district: 'Bhopal',
          stateCode: 'MP',
          coordinates: LatLng(23.2599, 77.4126),
        ),
        '492001': _PinPrefixTarget(
          city: 'Raipur',
          district: 'Raipur',
          stateCode: 'CG',
          coordinates: LatLng(21.2514, 81.6296),
        ),
        '500001': _PinPrefixTarget(
          city: 'Hyderabad',
          district: 'Hyderabad',
          stateCode: 'TS',
          coordinates: LatLng(17.3850, 78.4867),
        ),
        '520001': _PinPrefixTarget(
          city: 'Vijayawada',
          district: 'NTR',
          stateCode: 'AP',
          coordinates: LatLng(16.5062, 80.6480),
        ),
        '530001': _PinPrefixTarget(
          city: 'Visakhapatnam',
          district: 'Visakhapatnam',
          stateCode: 'AP',
          coordinates: LatLng(17.6868, 83.2185),
        ),
        '533464': _PinPrefixTarget(
          city: 'Yanam',
          district: 'Yanam',
          stateCode: 'PY',
          coordinates: LatLng(16.7333, 82.2167),
        ),
        '560001': _PinPrefixTarget(
          city: 'Bengaluru',
          district: 'Bengaluru Urban',
          stateCode: 'KA',
          coordinates: LatLng(12.9716, 77.5946),
        ),
        '600001': _PinPrefixTarget(
          city: 'Chennai',
          district: 'Chennai',
          stateCode: 'TN',
          coordinates: LatLng(13.0827, 80.2707),
        ),
        '605001': _PinPrefixTarget(
          city: 'Puducherry',
          district: 'Puducherry',
          stateCode: 'PY',
          coordinates: LatLng(11.9416, 79.8083),
        ),
        '609602': _PinPrefixTarget(
          city: 'Karaikal',
          district: 'Karaikal',
          stateCode: 'PY',
          coordinates: LatLng(10.9254, 79.8380),
        ),
        '641001': _PinPrefixTarget(
          city: 'Coimbatore',
          district: 'Coimbatore',
          stateCode: 'TN',
          coordinates: LatLng(11.0168, 76.9558),
        ),
        '673310': _PinPrefixTarget(
          city: 'Mahe',
          district: 'Mahe',
          stateCode: 'PY',
          coordinates: LatLng(11.7011, 75.5367),
        ),
        '682001': _PinPrefixTarget(
          city: 'Kochi',
          district: 'Ernakulam',
          stateCode: 'KL',
          coordinates: LatLng(9.9312, 76.2673),
        ),
        '682555': _PinPrefixTarget(
          city: 'Kavaratti',
          district: 'Lakshadweep',
          stateCode: 'LD',
          coordinates: LatLng(10.5667, 72.6417),
        ),
        '695001': _PinPrefixTarget(
          city: 'Thiruvananthapuram',
          district: 'Thiruvananthapuram',
          stateCode: 'KL',
          coordinates: LatLng(8.5241, 76.9366),
        ),
        '700001': _PinPrefixTarget(
          city: 'Kolkata',
          district: 'Kolkata',
          stateCode: 'WB',
          coordinates: LatLng(22.5726, 88.3639),
        ),
        '737101': _PinPrefixTarget(
          city: 'Gangtok',
          district: 'Gangtok',
          stateCode: 'SK',
          coordinates: LatLng(27.3389, 88.6065),
        ),
        '744101': _PinPrefixTarget(
          city: 'Sri Vijaya Puram',
          district: 'South Andaman',
          stateCode: 'AN',
          coordinates: LatLng(11.6234, 92.7265),
        ),
        '751001': _PinPrefixTarget(
          city: 'Bhubaneswar',
          district: 'Khordha',
          stateCode: 'OD',
          coordinates: LatLng(20.2961, 85.8245),
        ),
        '781001': _PinPrefixTarget(
          city: 'Guwahati',
          district: 'Kamrup Metropolitan',
          stateCode: 'AS',
          coordinates: LatLng(26.1445, 91.7362),
        ),
        '791111': _PinPrefixTarget(
          city: 'Itanagar',
          district: 'Papum Pare',
          stateCode: 'AR',
          coordinates: LatLng(27.0844, 93.6053),
        ),
        '793001': _PinPrefixTarget(
          city: 'Shillong',
          district: 'East Khasi Hills',
          stateCode: 'ML',
          coordinates: LatLng(25.5788, 91.8933),
        ),
        '795001': _PinPrefixTarget(
          city: 'Imphal',
          district: 'Imphal West',
          stateCode: 'MN',
          coordinates: LatLng(24.8170, 93.9368),
        ),
        '796001': _PinPrefixTarget(
          city: 'Aizawl',
          district: 'Aizawl',
          stateCode: 'MZ',
          coordinates: LatLng(23.7271, 92.7176),
        ),
        '797001': _PinPrefixTarget(
          city: 'Kohima',
          district: 'Kohima',
          stateCode: 'NL',
          coordinates: LatLng(25.6751, 94.1086),
        ),
        '799001': _PinPrefixTarget(
          city: 'Agartala',
          district: 'West Tripura',
          stateCode: 'TR',
          coordinates: LatLng(23.8315, 91.2868),
        ),
        '800001': _PinPrefixTarget(
          city: 'Patna',
          district: 'Patna',
          stateCode: 'BR',
          coordinates: LatLng(25.5941, 85.1376),
        ),
        '834001': _PinPrefixTarget(
          city: 'Ranchi',
          district: 'Ranchi',
          stateCode: 'JH',
          coordinates: LatLng(23.3441, 85.3096),
        ),
      };

  // 3-digit sorting district overrides & regional centers
  static const Map<String, _PinPrefixTarget> _threeDigitPrefixes =
      <String, _PinPrefixTarget>{
        '110': _PinPrefixTarget(
          city: 'New Delhi',
          district: 'Delhi',
          stateCode: 'DL',
          coordinates: LatLng(28.6139, 77.2090),
        ),
        '121': _PinPrefixTarget(
          city: 'Faridabad',
          district: 'Faridabad',
          stateCode: 'HR',
          coordinates: LatLng(28.4089, 77.3178),
        ),
        '122': _PinPrefixTarget(
          city: 'Gurugram',
          district: 'Gurugram',
          stateCode: 'HR',
          coordinates: LatLng(28.4595, 77.0266),
        ),
        '134': _PinPrefixTarget(
          city: 'Panchkula',
          district: 'Panchkula',
          stateCode: 'HR',
          coordinates: LatLng(30.6942, 76.8606),
        ),
        '141': _PinPrefixTarget(
          city: 'Ludhiana',
          district: 'Ludhiana',
          stateCode: 'PB',
          coordinates: LatLng(30.9010, 75.8573),
        ),
        '143': _PinPrefixTarget(
          city: 'Amritsar',
          district: 'Amritsar',
          stateCode: 'PB',
          coordinates: LatLng(31.6340, 74.8723),
        ),
        '160': _PinPrefixTarget(
          city: 'Chandigarh',
          district: 'Chandigarh',
          stateCode: 'CH',
          coordinates: LatLng(30.7333, 76.7794),
        ),
        '171': _PinPrefixTarget(
          city: 'Shimla',
          district: 'Shimla',
          stateCode: 'HP',
          coordinates: LatLng(31.1048, 77.1734),
        ),
        '173': _PinPrefixTarget(
          city: 'Solan / Baddi',
          district: 'Solan',
          stateCode: 'HP',
          coordinates: LatLng(30.9578, 76.7914),
        ),
        '176': _PinPrefixTarget(
          city: 'Dharamshala',
          district: 'Kangra',
          stateCode: 'HP',
          coordinates: LatLng(32.2190, 76.3234),
        ),
        '180': _PinPrefixTarget(
          city: 'Jammu',
          district: 'Jammu',
          stateCode: 'JK',
          coordinates: LatLng(32.7266, 74.8570),
        ),
        '190': _PinPrefixTarget(
          city: 'Srinagar',
          district: 'Srinagar',
          stateCode: 'JK',
          coordinates: LatLng(34.0837, 74.7973),
        ),
        '194': _PinPrefixTarget(
          city: 'Leh',
          district: 'Leh',
          stateCode: 'LA',
          coordinates: LatLng(34.1526, 77.5771),
        ),
        '201': _PinPrefixTarget(
          city: 'Noida / Ghaziabad',
          district: 'NCR UP',
          stateCode: 'UP',
          coordinates: LatLng(28.6139, 77.4120),
        ),
        '226': _PinPrefixTarget(
          city: 'Lucknow',
          district: 'Lucknow',
          stateCode: 'UP',
          coordinates: LatLng(26.8467, 80.9462),
        ),
        '246': _PinPrefixTarget(
          city: 'Pauri Garhwal',
          district: 'Pauri Garhwal',
          stateCode: 'UK',
          coordinates: LatLng(30.1496, 78.7747),
        ),
        '248': _PinPrefixTarget(
          city: 'Dehradun',
          district: 'Dehradun',
          stateCode: 'UK',
          coordinates: LatLng(30.3165, 78.0322),
        ),
        '249': _PinPrefixTarget(
          city: 'Haridwar',
          district: 'Haridwar',
          stateCode: 'UK',
          coordinates: LatLng(29.9457, 78.1642),
        ),
        '262': _PinPrefixTarget(
          city: 'Pithoragarh',
          district: 'Pithoragarh',
          stateCode: 'UK',
          coordinates: LatLng(29.5829, 80.2182),
        ),
        '263': _PinPrefixTarget(
          city: 'Nainital / Haldwani',
          district: 'Nainital',
          stateCode: 'UK',
          coordinates: LatLng(29.2183, 79.5130),
        ),
        '302': _PinPrefixTarget(
          city: 'Jaipur',
          district: 'Jaipur',
          stateCode: 'RJ',
          coordinates: LatLng(26.9124, 75.7873),
        ),
        '380': _PinPrefixTarget(
          city: 'Ahmedabad',
          district: 'Ahmedabad',
          stateCode: 'GJ',
          coordinates: LatLng(23.0225, 72.5714),
        ),
        '395': _PinPrefixTarget(
          city: 'Surat',
          district: 'Surat',
          stateCode: 'GJ',
          coordinates: LatLng(21.1702, 72.8311),
        ),
        '396': _PinPrefixTarget(
          city: 'Daman & Silvassa',
          district: 'Daman / DNH',
          stateCode: 'DH',
          coordinates: LatLng(20.3974, 72.8328),
        ),
        '400': _PinPrefixTarget(
          city: 'Mumbai',
          district: 'Mumbai',
          stateCode: 'MH',
          coordinates: LatLng(19.0760, 72.8777),
        ),
        '403': _PinPrefixTarget(
          city: 'Panaji',
          district: 'North Goa',
          stateCode: 'GA',
          coordinates: LatLng(15.4909, 73.8278),
        ),
        '411': _PinPrefixTarget(
          city: 'Pune',
          district: 'Pune',
          stateCode: 'MH',
          coordinates: LatLng(18.5204, 73.8567),
        ),
        '440': _PinPrefixTarget(
          city: 'Nagpur',
          district: 'Nagpur',
          stateCode: 'MH',
          coordinates: LatLng(21.1458, 79.0882),
        ),
        '452': _PinPrefixTarget(
          city: 'Indore',
          district: 'Indore',
          stateCode: 'MP',
          coordinates: LatLng(22.7196, 75.8577),
        ),
        '462': _PinPrefixTarget(
          city: 'Bhopal',
          district: 'Bhopal',
          stateCode: 'MP',
          coordinates: LatLng(23.2599, 77.4126),
        ),
        '492': _PinPrefixTarget(
          city: 'Raipur',
          district: 'Raipur',
          stateCode: 'CG',
          coordinates: LatLng(21.2514, 81.6296),
        ),
        '500': _PinPrefixTarget(
          city: 'Hyderabad',
          district: 'Hyderabad',
          stateCode: 'TS',
          coordinates: LatLng(17.3850, 78.4867),
        ),
        '520': _PinPrefixTarget(
          city: 'Vijayawada',
          district: 'NTR',
          stateCode: 'AP',
          coordinates: LatLng(16.5062, 80.6480),
        ),
        '530': _PinPrefixTarget(
          city: 'Visakhapatnam',
          district: 'Visakhapatnam',
          stateCode: 'AP',
          coordinates: LatLng(17.6868, 83.2185),
        ),
        '560': _PinPrefixTarget(
          city: 'Bengaluru',
          district: 'Bengaluru Urban',
          stateCode: 'KA',
          coordinates: LatLng(12.9716, 77.5946),
        ),
        '600': _PinPrefixTarget(
          city: 'Chennai',
          district: 'Chennai',
          stateCode: 'TN',
          coordinates: LatLng(13.0827, 80.2707),
        ),
        '605': _PinPrefixTarget(
          city: 'Puducherry',
          district: 'Puducherry',
          stateCode: 'PY',
          coordinates: LatLng(11.9416, 79.8083),
        ),
        '682': _PinPrefixTarget(
          city: 'Kochi',
          district: 'Ernakulam',
          stateCode: 'KL',
          coordinates: LatLng(9.9312, 76.2673),
        ),
        '695': _PinPrefixTarget(
          city: 'Thiruvananthapuram',
          district: 'Thiruvananthapuram',
          stateCode: 'KL',
          coordinates: LatLng(8.5241, 76.9366),
        ),
        '700': _PinPrefixTarget(
          city: 'Kolkata',
          district: 'Kolkata',
          stateCode: 'WB',
          coordinates: LatLng(22.5726, 88.3639),
        ),
        '737': _PinPrefixTarget(
          city: 'Gangtok',
          district: 'Gangtok',
          stateCode: 'SK',
          coordinates: LatLng(27.3389, 88.6065),
        ),
        '744': _PinPrefixTarget(
          city: 'Sri Vijaya Puram',
          district: 'South Andaman',
          stateCode: 'AN',
          coordinates: LatLng(11.6234, 92.7265),
        ),
        '751': _PinPrefixTarget(
          city: 'Bhubaneswar',
          district: 'Khordha',
          stateCode: 'OD',
          coordinates: LatLng(20.2961, 85.8245),
        ),
        '781': _PinPrefixTarget(
          city: 'Guwahati',
          district: 'Kamrup Metropolitan',
          stateCode: 'AS',
          coordinates: LatLng(26.1445, 91.7362),
        ),
        '790': _PinPrefixTarget(
          city: 'Bomdila / Tawang',
          district: 'West Kameng',
          stateCode: 'AR',
          coordinates: LatLng(27.2646, 92.4159),
        ),
        '791': _PinPrefixTarget(
          city: 'Itanagar',
          district: 'Papum Pare',
          stateCode: 'AR',
          coordinates: LatLng(27.0844, 93.6053),
        ),
        '792': _PinPrefixTarget(
          city: 'Tezu / Roing',
          district: 'Lohit',
          stateCode: 'AR',
          coordinates: LatLng(27.9126, 96.1650),
        ),
        '793': _PinPrefixTarget(
          city: 'Shillong',
          district: 'East Khasi Hills',
          stateCode: 'ML',
          coordinates: LatLng(25.5788, 91.8933),
        ),
        '794': _PinPrefixTarget(
          city: 'Tura',
          district: 'West Garo Hills',
          stateCode: 'ML',
          coordinates: LatLng(25.5141, 90.2032),
        ),
        '795': _PinPrefixTarget(
          city: 'Imphal',
          district: 'Imphal West',
          stateCode: 'MN',
          coordinates: LatLng(24.8170, 93.9368),
        ),
        '796': _PinPrefixTarget(
          city: 'Aizawl',
          district: 'Aizawl',
          stateCode: 'MZ',
          coordinates: LatLng(23.7271, 92.7176),
        ),
        '797': _PinPrefixTarget(
          city: 'Kohima',
          district: 'Kohima',
          stateCode: 'NL',
          coordinates: LatLng(25.6751, 94.1086),
        ),
        '798': _PinPrefixTarget(
          city: 'Mokokchung',
          district: 'Mokokchung',
          stateCode: 'NL',
          coordinates: LatLng(26.3220, 94.5137),
        ),
        '799': _PinPrefixTarget(
          city: 'Agartala',
          district: 'West Tripura',
          stateCode: 'TR',
          coordinates: LatLng(23.8315, 91.2868),
        ),
        '800': _PinPrefixTarget(
          city: 'Patna',
          district: 'Patna',
          stateCode: 'BR',
          coordinates: LatLng(25.5941, 85.1376),
        ),
        '814': _PinPrefixTarget(
          city: 'Dumka',
          district: 'Dumka',
          stateCode: 'JH',
          coordinates: LatLng(24.2675, 87.2485),
        ),
        '815': _PinPrefixTarget(
          city: 'Giridih',
          district: 'Giridih',
          stateCode: 'JH',
          coordinates: LatLng(24.1913, 86.2995),
        ),
        '816': _PinPrefixTarget(
          city: 'Sahibganj',
          district: 'Sahibganj',
          stateCode: 'JH',
          coordinates: LatLng(25.2435, 87.6197),
        ),
        '825': _PinPrefixTarget(
          city: 'Hazaribagh',
          district: 'Hazaribagh',
          stateCode: 'JH',
          coordinates: LatLng(23.9925, 85.3637),
        ),
        '826': _PinPrefixTarget(
          city: 'Dhanbad',
          district: 'Dhanbad',
          stateCode: 'JH',
          coordinates: LatLng(23.7957, 86.4304),
        ),
        '827': _PinPrefixTarget(
          city: 'Bokaro',
          district: 'Bokaro',
          stateCode: 'JH',
          coordinates: LatLng(23.6693, 86.1511),
        ),
        '828': _PinPrefixTarget(
          city: 'Dhanbad Outer',
          district: 'Dhanbad',
          stateCode: 'JH',
          coordinates: LatLng(23.7957, 86.4304),
        ),
        '829': _PinPrefixTarget(
          city: 'Ramgarh',
          district: 'Ramgarh',
          stateCode: 'JH',
          coordinates: LatLng(23.6332, 85.5149),
        ),
        '831': _PinPrefixTarget(
          city: 'Jamshedpur',
          district: 'East Singhbhum',
          stateCode: 'JH',
          coordinates: LatLng(22.8046, 86.2029),
        ),
        '832': _PinPrefixTarget(
          city: 'Ghatsila',
          district: 'East Singhbhum',
          stateCode: 'JH',
          coordinates: LatLng(22.5800, 86.4800),
        ),
        '833': _PinPrefixTarget(
          city: 'Chaibasa',
          district: 'West Singhbhum',
          stateCode: 'JH',
          coordinates: LatLng(22.5515, 85.8027),
        ),
        '834': _PinPrefixTarget(
          city: 'Ranchi',
          district: 'Ranchi',
          stateCode: 'JH',
          coordinates: LatLng(23.3441, 85.3096),
        ),
        '835': _PinPrefixTarget(
          city: 'Gumla / Lohardaga',
          district: 'Ranchi Region',
          stateCode: 'JH',
          coordinates: LatLng(23.0441, 84.5425),
        ),
      };

  // 2-digit postal sub-region fallback covering all civilian India Post circles
  static const Map<String, String> _twoDigitStateFallback = <String, String>{
    '11': 'DL',
    '12': 'HR',
    '13': 'HR',
    '14': 'PB',
    '15': 'PB',
    '16': 'PB',
    '17': 'HP',
    '18': 'JK',
    '19': 'JK',
    '20': 'UP',
    '21': 'UP',
    '22': 'UP',
    '23': 'UP',
    '24': 'UP',
    '25': 'UP',
    '26': 'UP',
    '27': 'UP',
    '28': 'UP',
    '30': 'RJ',
    '31': 'RJ',
    '32': 'RJ',
    '33': 'RJ',
    '34': 'RJ',
    '36': 'GJ',
    '37': 'GJ',
    '38': 'GJ',
    '39': 'GJ',
    '40': 'MH',
    '41': 'MH',
    '42': 'MH',
    '43': 'MH',
    '44': 'MH',
    '45': 'MP',
    '46': 'MP',
    '47': 'MP',
    '48': 'MP',
    '49': 'CG',
    '50': 'TS',
    '51': 'AP',
    '52': 'AP',
    '53': 'AP',
    '56': 'KA',
    '57': 'KA',
    '58': 'KA',
    '59': 'KA',
    '60': 'TN',
    '61': 'TN',
    '62': 'TN',
    '63': 'TN',
    '64': 'TN',
    '67': 'KL',
    '68': 'KL',
    '69': 'KL',
    '70': 'WB',
    '71': 'WB',
    '72': 'WB',
    '73': 'WB',
    '74': 'WB',
    '75': 'OD',
    '76': 'OD',
    '77': 'OD',
    '78': 'AS',
    '79': 'AS',
    '80': 'BR',
    '81': 'BR',
    '82': 'BR',
    '83': 'JH',
    '84': 'BR',
    '85': 'BR',
  };

  @override
  bool isValidPinFormat(String pinCode) =>
      _indiaPinPattern.hasMatch(pinCode.trim());

  @override
  bool isWithinIndia(LatLng coordinates) {
    return coordinates.latitude >= minLatitude &&
        coordinates.latitude <= maxLatitude &&
        coordinates.longitude >= minLongitude &&
        coordinates.longitude <= maxLongitude;
  }

  /// Looks up an [IndiaState] by two-letter state/UT code (case-insensitive).
  static IndiaState? stateByCode(String code) {
    final normalized = code.trim().toUpperCase();
    for (final state in allStates) {
      if (state.code == normalized) return state;
    }
    return null;
  }

  /// Returns all major directory cities belonging to [stateCode].
  static List<IndiaCity> citiesForState(String stateCode) {
    final normalized = stateCode.trim().toUpperCase();
    return majorCities.where((city) => city.stateCode == normalized).toList();
  }

  /// Synchronous deterministic resolution of an Indian 6-digit PIN code.
  PinCodeResolution? resolvePinSync(String pinCode) {
    final normalized = pinCode.trim();
    if (!isValidPinFormat(normalized)) {
      return null;
    }

    // 1. Exact 6-digit hub match
    final exact = _exactPins[normalized];
    if (exact != null) {
      final state = stateByCode(exact.stateCode)!;
      return PinCodeResolution(
        pinCode: normalized,
        city: exact.city,
        district: exact.district,
        state: state,
        coordinates: exact.coordinates,
        precision: PinResolutionPrecision.exactPin,
      );
    }

    // Special Lakshadweep island range 682551 - 682559
    if (normalized.startsWith('68255')) {
      final state = stateByCode('LD')!;
      return PinCodeResolution(
        pinCode: normalized,
        city: 'Kavaratti',
        district: 'Lakshadweep',
        state: state,
        coordinates: state.center,
        precision: PinResolutionPrecision.districtPrefix,
      );
    }

    // 2. 3-digit sorting district prefix match
    final prefix3 = normalized.substring(0, 3);
    final districtMatch = _threeDigitPrefixes[prefix3];
    if (districtMatch != null) {
      final state = stateByCode(districtMatch.stateCode)!;
      return PinCodeResolution(
        pinCode: normalized,
        city: districtMatch.city,
        district: districtMatch.district,
        state: state,
        coordinates: districtMatch.coordinates,
        precision: PinResolutionPrecision.districtPrefix,
      );
    }

    // 3. 2-digit postal sub-region fallback
    final prefix2 = normalized.substring(0, 2);
    final fallbackStateCode = _twoDigitStateFallback[prefix2];
    if (fallbackStateCode == null) {
      return null;
    }
    final state = stateByCode(fallbackStateCode);
    if (state == null) return null;

    return PinCodeResolution(
      pinCode: normalized,
      city: state.capital,
      district: '${state.name} Postal Region $prefix2',
      state: state,
      coordinates: state.center,
      precision: PinResolutionPrecision.postalSubRegion,
    );
  }

  /// Synchronous city search across name, state name, state code, or primary PIN.
  List<IndiaCity> searchCitiesSync(String query, {String? stateCode}) {
    final q = query.trim().toLowerCase();
    final filterState = stateCode?.trim().toUpperCase();

    return majorCities.where((city) {
      if (filterState != null &&
          filterState.isNotEmpty &&
          city.stateCode != filterState) {
        return false;
      }
      if (q.isEmpty) return true;
      return city.name.toLowerCase().contains(q) ||
          city.stateName.toLowerCase().contains(q) ||
          city.stateCode.toLowerCase() == q ||
          city.primaryPinCode.startsWith(q);
    }).toList();
  }

  @override
  Future<PinCodeResolution?> lookupPinCode(String pinCode) async =>
      resolvePinSync(pinCode);

  @override
  Future<List<IndiaCity>> searchCities(
    String query, {
    String? stateCode,
  }) async => searchCitiesSync(query, stateCode: stateCode);

  @override
  Future<IndiaState?> findNearestState(LatLng coordinates) async {
    if (!isWithinIndia(coordinates)) return null;

    final cosLat = math.cos(coordinates.latitude * math.pi / 180.0);
    double distSq(LatLng a, LatLng b) {
      final dLat = a.latitude - b.latitude;
      final dLng = (a.longitude - b.longitude) * cosLat;
      return dLat * dLat + dLng * dLng;
    }

    IndiaState? nearest;
    var bestDistSq = double.infinity;
    for (final state in allStates) {
      var minStateDist = distSq(state.center, coordinates);
      for (final city in majorCities) {
        if (city.stateCode == state.code) {
          final cityDist = distSq(city.coordinates, coordinates);
          if (cityDist < minStateDist) {
            minStateDist = cityDist;
          }
        }
      }
      if (minStateDist < bestDistSq) {
        bestDistSq = minStateDist;
        nearest = state;
      }
    }
    return nearest;
  }
}
