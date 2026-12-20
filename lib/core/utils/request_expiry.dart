import 'package:cloud_firestore/cloud_firestore.dart';

/// Whether an open `taker` document can be closed: it was posted more than 24
/// hours ago and the day the blood is needed is over.
bool isRequestExpired(Map<String, dynamic> data, {DateTime? now}) {
  final dynamic posted = data['createdAt'];
  if (posted is! Timestamp) return false;

  final DateTime today = now ?? DateTime.now();
  if (today.difference(posted.toDate()) < const Duration(hours: 24)) {
    return false;
  }
  final DateTime? needed = DateTime.tryParse('${data['date']}');
  return needed == null ||
      !today.isBefore(DateTime(needed.year, needed.month, needed.day + 1));
}

/// Closes every open request that has expired.
Future<void> closeExpiredRequests() async {
  final QuerySnapshot<Map<String, dynamic>> open = await FirebaseFirestore
      .instance
      .collection('taker')
      .where('status', isEqualTo: false)
      .get();
  for (final doc in open.docs) {
    if (isRequestExpired(doc.data())) {
      await doc.reference.update({'status': true});
    }
  }
}
