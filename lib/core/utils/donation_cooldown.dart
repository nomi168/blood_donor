import 'package:cloud_firestore/cloud_firestore.dart';

/// How long a donor has to wait between two donations.
const Duration donationCooldown = Duration(days: 90);

/// Whether the donor described by an `available_donor` document still has to
/// wait before donating again.
///
/// This is worked out from the last donation date (`createdAt`) rather than
/// the stored `status` flag, because older app versions wrote that flag
/// incorrectly. `status` is only used when the date isn't there, for example
/// while a server timestamp is still pending.
bool isInDonationCooldown(Map<String, dynamic> data, {DateTime? now}) {
  final dynamic lastDonation = data['createdAt'];
  if (lastDonation is! Timestamp) return data['status'] == true;

  final DateTime nextDonation = lastDonation.toDate().add(donationCooldown);
  return (now ?? DateTime.now()).isBefore(nextDonation);
}
