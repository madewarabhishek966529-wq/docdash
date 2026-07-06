enum UserRole { patient, doctor, admin }

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? avatarUrl;
  final String location;
  final DateTime createdAt;
  final UserRole role;

  // Doctor-only fields (null for patients)
  final String? specialization;
  final String? hospital;
  final String? qualifications;
  final double rating;
  final int reviewCount;
  final int experienceYears;
  final int patientsCount;
  final double consultationFee;
  final String? about;
  final bool isAvailable;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.avatarUrl,
    this.location = '',
    required this.createdAt,
    this.role = UserRole.patient,
    this.specialization,
    this.hospital,
    this.qualifications,
    this.rating = 0,
    this.reviewCount = 0,
    this.experienceYears = 0,
    this.patientsCount = 0,
    this.consultationFee = 0,
    this.about,
    this.isAvailable = true,
  });

  bool get isDoctor => role == UserRole.doctor;
  bool get isPatient => role == UserRole.patient;
  bool get isAdmin => role == UserRole.admin;

  String get formattedPatients => patientsCount >= 1000
      ? '${(patientsCount / 1000).toStringAsFixed(1)}K+'
      : '$patientsCount+';
  String get formattedProcedures => '400+';

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    String? location,
    DateTime? createdAt,
    UserRole? role,
    String? specialization,
    String? hospital,
    String? qualifications,
    double? rating,
    int? reviewCount,
    int? experienceYears,
    int? patientsCount,
    double? consultationFee,
    String? about,
    bool? isAvailable,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
      specialization: specialization ?? this.specialization,
      hospital: hospital ?? this.hospital,
      qualifications: qualifications ?? this.qualifications,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      experienceYears: experienceYears ?? this.experienceYears,
      patientsCount: patientsCount ?? this.patientsCount,
      consultationFee: consultationFee ?? this.consultationFee,
      about: about ?? this.about,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'avatar_url': avatarUrl,
        'location': location,
        'created_at': createdAt.toIso8601String(),
        'role': role.name,
        'specialization': specialization,
        'hospital': hospital,
        'qualifications': qualifications,
        'rating': rating,
        'review_count': reviewCount,
        'experience_years': experienceYears,
        'patients_count': patientsCount,
        'consultation_fee': consultationFee,
        'about': about,
        'is_available': isAvailable,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'] as String,
        name: map['name'] as String? ?? '',
        email: map['email'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        avatarUrl: map['avatar_url'] as String?,
        location: map['location'] as String? ?? '',
        createdAt: map['created_at'] != null
            ? DateTime.parse(map['created_at'] as String)
            : DateTime.now(),
        role: UserRole.values.firstWhere(
          (r) => r.name == (map['role'] as String? ?? 'patient'),
          orElse: () => UserRole.patient,
        ),
        specialization: map['specialization'] as String?,
        hospital: map['hospital'] as String?,
        qualifications: map['qualifications'] as String?,
        rating: (map['rating'] as num?)?.toDouble() ?? 0,
        reviewCount: (map['review_count'] as num?)?.toInt() ?? 0,
        experienceYears: (map['experience_years'] as num?)?.toInt() ?? 0,
        patientsCount: (map['patients_count'] as num?)?.toInt() ?? 0,
        consultationFee: (map['consultation_fee'] as num?)?.toDouble() ?? 0,
        about: map['about'] as String?,
        isAvailable: map['is_available'] as bool? ?? true,
      );
}
