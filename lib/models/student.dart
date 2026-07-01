class Student {
  const Student({
    required this.uid,
    required this.fullName,
    required this.rollNumber,
    required this.course,
    required this.department,
    this.email,
    this.phone,
    this.dateOfBirth,
    this.address,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String fullName;
  final String rollNumber;
  final String course;
  final String department;
  final String? email;
  final String? phone;
  final String? dateOfBirth;
  final String? address;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Student.fromMap(Map<String, dynamic> map, String uid) {
    return Student(
      uid: uid,
      fullName: map['fullName'] as String? ?? '',
      rollNumber: map['rollNumber'] as String? ?? '',
      course: map['course'] as String? ?? '',
      department: map['department'] as String? ?? '',
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      dateOfBirth: map['dateOfBirth'] as String?,
      address: map['address'] as String?,
      createdAt: _parseTimestamp(map['createdAt']),
      updatedAt: _parseTimestamp(map['updatedAt']),
    );
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'rollNumber': rollNumber,
      'course': course,
      'department': department,
      'email': email,
      'phone': phone,
      'dateOfBirth': dateOfBirth,
      'address': address,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  Student copyWith({
    String? fullName,
    String? rollNumber,
    String? course,
    String? department,
    String? email,
    String? phone,
    String? dateOfBirth,
    String? address,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Student(
      uid: uid,
      fullName: fullName ?? this.fullName,
      rollNumber: rollNumber ?? this.rollNumber,
      course: course ?? this.course,
      department: department ?? this.department,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
