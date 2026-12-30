import 'package:blood_donor/core/utils/donation_cooldown.dart';
import 'package:blood_donor/core/utils/request_expiry.dart';
import 'package:blood_donor/features/auth/data/models/user_model.dart';
import 'package:blood_donor/features/dashboard/assistant/domain/assistant.dart';
import 'package:blood_donor/features/dashboard/assistant/domain/question.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

typedef _Doc = Map<String, dynamic>;

/// Reads the answers from Firestore. A donor counts as ready by the same rule
/// as everywhere in the app: 90 days since the last donation.
class AppAssistantSource implements AssistantSource {
  final UserModel me;
  AppAssistantSource(this.me);

  static const Duration _patience = Duration(seconds: 20);

  Future<List<_Doc>> _read(Query<_Doc> query) async =>
      [for (final doc in (await query.get().timeout(_patience)).docs) doc.data()];

  CollectionReference<_Doc> _all(String name) =>
      FirebaseFirestore.instance.collection(name);

  @override
  Future<List<BotDonor>> readyDonors() async {
    final [donors, donations, places] = await Future.wait([
      _read(_all('users').where('type', isEqualTo: 'donor')),
      _read(_all('available_donor')),
      _read(_all('donor_location')),
    ]);
    return readyDonorsFrom(
        donors: donors, donations: donations, places: places, myId: me.id);
  }

  @override
  Future<List<String>> openRequests() async => [
        for (final _Doc request
            in await _read(_all('taker').where('status', isEqualTo: false)))
          if (request['email'] != me.email && !isRequestExpired(request))
            '${request['blood'] ?? ''}'
      ];

  @override
  Future<DateTime?> myLastDonation() async {
    final List<_Doc> found = await _read(
        _all('available_donor').where('email', isEqualTo: me.email));
    final dynamic last = found.firstOrNull?['createdAt'];
    return last is Timestamp ? last.toDate() : null;
  }
}

/// Puts the three collections together. Only the first name, the group and the
/// city leave this function: nothing somebody could be found with.
List<BotDonor> readyDonorsFrom(
    {required List<Map<String, dynamic>> donors,
    required List<Map<String, dynamic>> donations,
    required List<Map<String, dynamic>> places,
    required String myId,
    DateTime? now}) {
  final Set<dynamic> resting = {
    for (final _Doc donation in donations)
      if (isInDonationCooldown(donation, now: now)) donation['email']
  };
  final Map<dynamic, String> placeOf = {
    for (final _Doc place in places)
      place['user_id']: '${place['donor_location'] ?? ''}'
  };
  return [
    for (final _Doc donor in donors)
      if (donor['id'] != myId && !resting.contains(donor['email']))
        BotDonor(
          name: '${donor['firstname'] ?? ''}'.trim().split(' ').first,
          group: '${donor['bloodgroup'] ?? ''}',
          city: cityIn(placeOf[donor['id']] ?? '') ??
              cityIn('${donor['location'] ?? ''}'),
          online: donor['status'] == true,
        )
  ];
}
