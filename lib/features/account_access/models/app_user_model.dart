class AppUserModel {
  final String uid, name, email, role; // role: 'user' | 'admin'
  final String status; // 'active' | 'suspended' | 'deleted'
  final String statusReason;
  final String? photoUrl;

  const AppUserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.status = 'active',
    this.statusReason = '',
    this.photoUrl,
  });

  factory AppUserModel.fromMap(String uid, Map<String, dynamic> m) => AppUserModel(
        uid: uid,
        name: m['name'] ?? '',
        email: m['email'] ?? '',
        role: m['role'] ?? 'user',
        status: m['status'] ?? 'active', // older accounts have no status field
        statusReason: m['statusReason'] ?? '',
        photoUrl: m['photoUrl'],
      );

  Map<String, dynamic> toMap() =>
      {'name': name, 'email': email, 'role': role, 'status': status};

  bool get isActive => status == 'active';
  bool get isAdmin => role == 'admin';

  String get statusLabel => switch (status) {
        'suspended' => 'Suspended',
        'deleted' => 'Removed',
        _ => 'Active',
      };
}