import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_notes_application/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppUser', () {
    test(
      'derives displayName and initials from fullName or email fallback',
      () {
        const namedUser = AppUser(
          uid: 'u1',
          email: 'alex@noteflow.app',
          fullName: 'Alex Rivera',
        );
        expect(namedUser.displayName, 'Alex Rivera');
        expect(namedUser.initials, 'AR');

        const singleNameUser = AppUser(
          uid: 'u2',
          email: 'maya@noteflow.app',
          fullName: 'Maya',
        );
        expect(singleNameUser.initials, 'M');

        const fallbackUser = AppUser(
          uid: 'u3',
          email: 'sam.lee@noteflow.app',
          fullName: '',
        );
        expect(fallbackUser.displayName, 'sam.lee');
        expect(fallbackUser.initials, 'S');
      },
    );

    test('serializes to and from Firestore map cleanly', () {
      final created = DateTime.utc(2026, 12, 15, 8, 30);
      final updated = DateTime.utc(2026, 12, 15, 9, 0);
      final map = <String, dynamic>{
        'email': 'alex@noteflow.app',
        'fullName': 'Alex Rivera',
        'createdAt': Timestamp.fromDate(created),
        'updatedAt': Timestamp.fromDate(updated),
      };

      final user = AppUser.fromMap(map, uid: 'uid-123');
      expect(user.uid, 'uid-123');
      expect(user.email, 'alex@noteflow.app');
      expect(user.fullName, 'Alex Rivera');
      expect(user.createdAt?.toUtc(), created);
      expect(user.updatedAt?.toUtc(), updated);

      final roundTrip = user.toMap();
      expect(roundTrip['uid'], 'uid-123');
      expect(roundTrip['email'], 'alex@noteflow.app');
      expect(roundTrip['fullName'], 'Alex Rivera');
      expect(roundTrip['createdAt'], isA<Timestamp>());
    });
  });
}
