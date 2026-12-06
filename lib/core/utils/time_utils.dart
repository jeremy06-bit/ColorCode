import 'package:cloud_firestore/cloud_firestore.dart';

/// Turns the Firestore Timestamp in 'createdAt' into milliseconds,
/// so models don't need to import Firebase.
Map<String, dynamic> withMillis(Map<String, dynamic> data) {
  final t = data['createdAt'];
  return {...data, 'createdAt': t is Timestamp ? t.millisecondsSinceEpoch : null};
}

/// Sort key for newest-first lists. A pending server timestamp counts as "now".
int newestFirstKey(Map<String, dynamic> data) {
  final t = data['createdAt'];
  return t is Timestamp ? t.millisecondsSinceEpoch : DateTime.now().millisecondsSinceEpoch;
}

DateTime? dateFromMillis(dynamic v) =>
    v is int ? DateTime.fromMillisecondsSinceEpoch(v) : null;

String dateLabel(DateTime? d) {
  if (d == null) return 'Saving...';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
}