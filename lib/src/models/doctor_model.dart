import 'user_model.dart';

/// Legacy model kept for UI compatibility.
/// All data now originates from [UserModel] (role = doctor).
/// Use [DoctorModel.fromUser] to convert.
class DoctorModel {
  final String id;
  final String name;
  final String specialization;
  final String category;
  final String hospital;
  final String qualifications;
  final double rating;
  final int reviewCount;
  final int experienceYears;
  final int patientsCount;
  final int proceduresCount;
  final double consultationFee;
  final String about;
  final String? imageUrl;
  final String location;
  final bool isAvailable;
  final List<String> availableDays;

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialization,
    required this.category,
    required this.hospital,
    required this.qualifications,
    required this.rating,
    required this.reviewCount,
    required this.experienceYears,
    required this.patientsCount,
    required this.proceduresCount,
    required this.consultationFee,
    required this.about,
    this.imageUrl,
    required this.location,
    this.isAvailable = true,
    this.availableDays = const [
      'Sun',
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
    ],
  });

  // ─────────────────────────────────────────────
  // Convert a Supabase UserModel (role=doctor) → DoctorModel
  // ─────────────────────────────────────────────
  factory DoctorModel.fromUser(UserModel u) => DoctorModel(
        id: u.id,
        name: u.name,
        specialization: u.specialization ?? '',
        category: u.specialization ?? '',
        hospital: u.hospital ?? '',
        qualifications: u.qualifications ?? '',
        rating: u.rating,
        reviewCount: u.reviewCount,
        experienceYears: u.experienceYears,
        patientsCount: u.patientsCount,
        proceduresCount: 0, // not in DB → default
        consultationFee: u.consultationFee,
        about: u.about ?? '',
        imageUrl: u.avatarUrl,
        location: u.location,
        isAvailable: u.isAvailable,
      );

  // ─────────────────────────────────────────────
  // Helpers (unchanged from original)
  // ─────────────────────────────────────────────
  String get formattedPatients {
    if (patientsCount >= 1000) {
      return '${(patientsCount / 1000).toStringAsFixed(2)}K';
    }
    return patientsCount.toString();
  }

  String get formattedProcedures {
    if (proceduresCount >= 1000) {
      return '${(proceduresCount / 1000).toStringAsFixed(2)}K';
    }
    return proceduresCount.toString();
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'specialization': specialization,
        'category': category,
        'hospital': hospital,
        'qualifications': qualifications,
        'rating': rating,
        'reviewCount': reviewCount,
        'experienceYears': experienceYears,
        'patientsCount': patientsCount,
        'proceduresCount': proceduresCount,
        'consultationFee': consultationFee,
        'about': about,
        'imageUrl': imageUrl,
        'location': location,
        'isAvailable': isAvailable,
        'availableDays': availableDays,
      };
}
