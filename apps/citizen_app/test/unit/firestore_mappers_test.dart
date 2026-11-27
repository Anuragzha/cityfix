import 'package:citizen_app/core/firebase/firestore_mappers.dart';
import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('Citizen Firestore mappers', () {
    test('citizenProfileToMap and citizenProfileFromMap preserve fields', () {
      final createdAt = DateTime(2026, 11, 27, 10, 30);
      final profile = CitizenProfile(
        uid: 'uid_abc123',
        displayName: 'Anurag Sharma',
        email: 'anurag@example.com',
        phoneNumber: '+919876543210',
        city: 'Shimla',
        state: 'Himachal Pradesh',
        pinCode: '171001',
        points: 40,
        reportsCount: 4,
        resolvedReportsCount: 2,
        badgeTitle: 'Verified Citizen',
        createdAt: createdAt,
      );

      final map = citizenProfileToMap(profile, includeCreatedAt: true);
      expect(map['role'], 'citizen');
      expect(map['pinCode'], '171001');
      expect(map['createdAt'], isA<Timestamp>());

      final roundTrip = citizenProfileFromMap(map, uid: 'fallback_uid');
      expect(roundTrip.uid, 'uid_abc123');
      expect(roundTrip.displayName, 'Anurag Sharma');
      expect(roundTrip.city, 'Shimla');
      expect(roundTrip.state, 'Himachal Pradesh');
      expect(roundTrip.pinCode, '171001');
      expect(roundTrip.points, 40);
      expect(roundTrip.reportsCount, 4);
      expect(roundTrip.resolvedReportsCount, 2);
      expect(roundTrip.createdAt, createdAt);
    });

    test('civicIssueFromMap resolves coordinates, enums, and upvote flag', () {
      final map = <String, dynamic>{
        'issueId': 'CF-9012',
        'reporterUid': 'uid_citizen_1',
        'reporterName': 'Riya Verma',
        'category': 'drainage',
        'title': 'Blocked storm drain near market',
        'description': 'Heavy waterlogging after rain.',
        'severity': 'high',
        'status': 'in_progress',
        'location': <String, dynamic>{
          'lat': 31.1048,
          'lng': 77.1734,
          'city': 'Shimla',
          'state': 'Himachal Pradesh',
          'pinCode': '171001',
        },
        'attachmentUrls': <String>['https://example.com/photo.jpg'],
        'assignedDepartmentId': 'Stormwater & Sewerage',
        'upvoteCount': 3,
        'upvotedBy': <String>['uid_citizen_1', 'uid_other'],
        'timeline': <Map<String, dynamic>>[
          <String, dynamic>{
            'eventId': 'evt_1',
            'toStatus': 'submitted',
            'title': 'Reported',
            'isCompleted': true,
          },
        ],
        'createdAt': Timestamp.fromDate(DateTime(2026, 11, 25, 9, 0)),
        'updatedAt': Timestamp.fromDate(DateTime(2026, 11, 26, 14, 0)),
      };

      final issue = civicIssueFromMap(
        map,
        documentId: 'CF-9012',
        currentUid: 'uid_citizen_1',
      );
      expect(issue.id, 'CF-9012');
      expect(issue.category, IssueCategory.drainage);
      expect(issue.status, IssueStatus.inProgress);
      expect(issue.severity, IssueSeverity.high);
      expect(issue.location.coordinates, const LatLng(31.1048, 77.1734));
      expect(issue.location.pinCode, '171001');
      expect(issue.isUpvotedByCurrentUser, isTrue);
      expect(issue.upvoteCount, 3);
      expect(issue.timeline, hasLength(1));
    });
  });
}
