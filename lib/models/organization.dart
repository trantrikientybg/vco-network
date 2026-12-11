/// Trạng thái xác minh của một tổ chức trên Volunteer Connect.
enum VerificationStatus { pending, verified, rejected }

extension VerificationStatusX on VerificationStatus {
  String get label => switch (this) {
    VerificationStatus.pending => 'Chờ xác minh',
    VerificationStatus.verified => 'Đã xác minh',
    VerificationStatus.rejected => 'Từ chối',
  };

  String get dbValue => name;

  bool get isVerified => this == VerificationStatus.verified;
}

VerificationStatus verificationStatusFromString(String? value) {
  switch (value?.toLowerCase().trim()) {
    case 'verified':
      return VerificationStatus.verified;
    case 'rejected':
      return VerificationStatus.rejected;
    case 'pending':
    default:
      return VerificationStatus.pending;
  }
}

/// Model tổ chức khớp bảng `public.organizations` trên Supabase.
class Organization {
  const Organization({
    required this.id,
    required this.name,
    this.ownerId,
    this.description = '',
    this.contact = '',
    this.verificationStatus = VerificationStatus.pending,
    this.createdAt,
  });

  final String id;
  final String? ownerId;
  final String name;
  final String description;
  final String contact;
  final VerificationStatus verificationStatus;
  final DateTime? createdAt;

  bool get isVerified => verificationStatus.isVerified;

  factory Organization.fromJson(Map<String, dynamic> json) {
    return Organization(
      id: (json['id'] ?? '').toString(),
      ownerId: json['owner_id']?.toString(),
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      contact: (json['contact'] ?? '').toString(),
      verificationStatus: verificationStatusFromString(
        json['verification_status']?.toString(),
      ),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'owner_id': ownerId,
    'name': name,
    'description': description,
    'contact': contact,
    'verification_status': verificationStatus.dbValue,
    if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
  };

  Organization copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? description,
    String? contact,
    VerificationStatus? verificationStatus,
    DateTime? createdAt,
  }) {
    return Organization(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      contact: contact ?? this.contact,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
