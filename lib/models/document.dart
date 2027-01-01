/// Supported document types.
///
/// [identityCard] is the national ID. Old saved records keep the name
/// `identityCard`, so the stored value stays the same.
enum DocumentType {
  identityCard,
  residentId,
  governmentId,
  drivingLicense,
  passport,
  visa,
  shahada,
  bankCard,
  healthInsurance,
  vehicleRegistration,
  studentId,
  workPermit,
}

/// One saved document. Images are stored separately and referenced by key.
class DocumentRecord {
  const DocumentRecord({
    required this.id,
    required this.type,
    this.fullName = '',
    this.documentNumber = '',
    this.expiryDate = '',
    this.frontKey,
    this.backKey,
    this.photoKey,
    this.createdAt = 0,
    this.updatedAt = 0,
  });

  final String id;
  final DocumentType type;
  final String fullName;
  final String documentNumber;

  /// ISO date `yyyy-MM-dd`, or empty when not set.
  final String expiryDate;

  /// Blob keys for the encrypted images.
  final String? frontKey;
  final String? backKey;
  final String? photoKey;
  final int createdAt;
  final int updatedAt;

  DateTime? get expiryDateTime => parseDate(expiryDate);

  /// Days from today until expiry. Negative when expired, null when no expiry.
  int? daysUntilExpiry([DateTime? now]) {
    final expiry = expiryDateTime;
    if (expiry == null) return null;
    final today = DateUtils2.dateOnly(now ?? DateTime.now());
    return expiry.difference(today).inDays;
  }

  bool getsExpired([DateTime? now]) {
    final days = daysUntilExpiry(now);
    return days != null && days < 0;
  }

  bool expiresWithin(int days, [DateTime? now]) {
    final left = daysUntilExpiry(now);
    return left != null && left >= 0 && left <= days;
  }

  DocumentRecord copyWith({
    DocumentType? type,
    String? fullName,
    String? documentNumber,
    String? expiryDate,
    String? frontKey,
    String? backKey,
    String? photoKey,
    bool clearFront = false,
    bool clearBack = false,
    bool clearPhoto = false,
    int? createdAt,
    int? updatedAt,
  }) {
    return DocumentRecord(
      id: id,
      type: type ?? this.type,
      fullName: fullName ?? this.fullName,
      documentNumber: documentNumber ?? this.documentNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      frontKey: clearFront ? null : (frontKey ?? this.frontKey),
      backKey: clearBack ? null : (backKey ?? this.backKey),
      photoKey: clearPhoto ? null : (photoKey ?? this.photoKey),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'fullName': fullName,
    'documentNumber': documentNumber,
    'expiryDate': expiryDate,
    'frontKey': frontKey,
    'backKey': backKey,
    'photoKey': photoKey,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  factory DocumentRecord.fromJson(Map<String, dynamic> json) {
    // Legacy document types removed from the app are safely mapped to
    // the general shahada category so existing records are never lost.
    final rawType = json['type'] as String?;
    final type = DocumentType.values.firstWhere(
      (t) => t.name == rawType,
      orElse: () => DocumentType.shahada,
    );
    return DocumentRecord(
      id: json['id'] as String? ?? '',
      type: type,
      fullName: json['fullName'] as String? ?? '',
      documentNumber: json['documentNumber'] as String? ?? '',
      expiryDate: json['expiryDate'] as String? ?? '',
      frontKey: json['frontKey'] as String?,
      backKey: json['backKey'] as String?,
      photoKey: json['photoKey'] as String?,
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
      updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Parses `yyyy-MM-dd` into a local date.
DateTime? parseDate(String value) {
  final parts = value.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  if (m < 1 || m > 12 || d < 1 || d > 31) return null;
  return DateTime(y, m, d);
}

/// Formats a date as `yyyy-MM-dd`.
String formatIsoDate(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

/// Small date helpers shared by the models.
class DateUtils2 {
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
