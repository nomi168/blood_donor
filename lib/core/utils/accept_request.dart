import 'package:blood_donor/common/ui/feedback.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum AcceptResult {
  accepted,

  /// This donor is still busy with another request.
  donorBusy,

  /// Another donor was faster.
  alreadyTaken,

  /// It could not be saved; the reason has already been shown.
  failed,
}

/// Saves that a donor has accepted a request. A donor helps one patient at a
/// time and a request has one donor.
Future<AcceptResult> acceptRequest(Map<String, dynamic> payload) async {
  final CollectionReference<Map<String, dynamic>> accepted =
      FirebaseFirestore.instance.collection('acceptdonation');

  final ofDonor = await accepted
      .where('donor_email', isEqualTo: payload['donor_email'])
      .where('is_delete', isEqualTo: false)
      .get();
  final ofRequest = await accepted
      .where('takerid', isEqualTo: payload['takerid'])
      .where('is_delete', isEqualTo: false)
      .get();

  final AcceptResult result = checkAcceptance(
      ofDonor: ofDonor.docs.map((doc) => doc.data()),
      ofRequest: ofRequest.docs.map((doc) => doc.data()));
  if (result != AcceptResult.accepted) return result;

  final DocumentReference<Map<String, dynamic>> doc = accepted.doc();
  await doc.set({...payload, 'id': doc.id});
  return result;
}

/// Decides from the donor's and the request's `acceptdonation` documents that
/// are not deleted.
AcceptResult checkAcceptance(
    {required Iterable<Map<String, dynamic>> ofDonor,
    required Iterable<Map<String, dynamic>> ofRequest}) {
  // `taker_received_status` is set once the donor has finished the journey
  if (ofDonor.any((data) => data['taker_received_status'] != true)) {
    return AcceptResult.donorBusy;
  }
  return ofRequest.isEmpty ? AcceptResult.accepted : AcceptResult.alreadyTaken;
}

/// Tells the donor why [result] isn't accepted.
void showNotAccepted(AcceptResult result) {
  switch (result) {
    case AcceptResult.donorBusy:
      AppSnack.info(
          'Finish or cancel the request you have accepted before taking another one.',
          title: 'You are already helping someone');
    case AcceptResult.alreadyTaken:
      AppSnack.info('Another donor has already accepted this request.',
          title: 'Already accepted');
    case AcceptResult.accepted:
    case AcceptResult.failed:
      break;
  }
}
