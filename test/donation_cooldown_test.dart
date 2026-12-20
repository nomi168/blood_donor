import 'package:blood_donor/core/utils/donation_cooldown.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 6, 1, 12);

  Map<String, dynamic> donated(Duration ago, {bool status = true}) =>
      {'createdAt': Timestamp.fromDate(now.subtract(ago)), 'status': status};

  test('donor is blocked until 90 days have passed', () {
    expect(isInDonationCooldown(donated(Duration.zero), now: now), isTrue);
    expect(
        isInDonationCooldown(donated(const Duration(days: 89, hours: 23)),
            now: now),
        isTrue);
    expect(isInDonationCooldown(donated(const Duration(days: 90)), now: now),
        isFalse);
    expect(isInDonationCooldown(donated(const Duration(days: 400)), now: now),
        isFalse);
  });

  test('the date wins over a wrong flag written by an older version', () {
    // Second donation used to be stored as status: false
    expect(
        isInDonationCooldown(donated(const Duration(days: 5), status: false),
            now: now),
        isTrue);
  });

  test('falls back to the flag when there is no date yet', () {
    expect(isInDonationCooldown({'createdAt': null, 'status': true}), isTrue);
    expect(isInDonationCooldown({'status': false}), isFalse);
  });
}
