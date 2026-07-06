// Aligned with Supabase DB enum: pending | accepted | rejected
enum AppointmentStatus { pending, accepted, rejected }

class AppointmentModel {
  final String id;
  final String patientId;   // maps to patient_id in DB
  final String doctorId;    // maps to doctor_id in DB
  final String doctorName;
  final String doctorSpecialization;
  final String place;
  final String appointmentType;
  final DateTime date;
  final String timeSlot;
  final AppointmentStatus status;
  final String? notes;
  final String? meetingLink;
  final DateTime createdAt;

  const AppointmentModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialization,
    required this.place,
    required this.appointmentType,
    required this.date,
    required this.timeSlot,
    required this.status,
    this.notes,
    this.meetingLink,
    required this.createdAt,
  });

  /// Convenience: old code used [userId] – keep getter for compat
  String get userId => patientId;

  bool get isUpcoming => status == AppointmentStatus.pending;
  bool get isAccepted => status == AppointmentStatus.accepted;
  bool get isPast => status == AppointmentStatus.rejected;

  AppointmentModel copyWith({
    String? id,
    String? patientId,
    String? doctorId,
    String? doctorName,
    String? doctorSpecialization,
    String? place,
    String? appointmentType,
    DateTime? date,
    String? timeSlot,
    AppointmentStatus? status,
    String? notes,
    String? meetingLink,
    DateTime? createdAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      doctorSpecialization: doctorSpecialization ?? this.doctorSpecialization,
      place: place ?? this.place,
      appointmentType: appointmentType ?? this.appointmentType,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      meetingLink: meetingLink ?? this.meetingLink,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Serialize for Supabase INSERT (only columns DB expects)
  Map<String, dynamic> toInsertMap() => {
        'patient_id': patientId,
        'doctor_id': doctorId,
        'date': '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}',
        'time': timeSlot,
        'status': 'pending',
        if (notes != null) 'notes': notes,
      };

  Map<String, dynamic> toMap() => {
        'id': id,
        'patient_id': patientId,
        'doctor_id': doctorId,
        'doctor_name': doctorName,
        'doctor_specialization': doctorSpecialization,
        'place': place,
        'appointment_type': appointmentType,
        'date': date.toIso8601String(),
        'time': timeSlot,
        'status': status.name,
        'notes': notes,
        'meeting_link': meetingLink,
        'created_at': createdAt.toIso8601String(),
      };

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    // Support joined doctor data (select '*, doctor:doctor_id(name,…)')
    final doctorJoin = map['doctor'] as Map<String, dynamic>?;

    return AppointmentModel(
      id: map['id'] as String,
      patientId: map['patient_id'] as String,
      doctorId: map['doctor_id'] as String,
      doctorName: doctorJoin?['name'] as String? ??
          map['doctor_name'] as String? ?? '',
      doctorSpecialization: doctorJoin?['specialization'] as String? ??
          map['doctor_specialization'] as String? ?? '',
      place: doctorJoin?['hospital'] as String? ??
          map['place'] as String? ?? '',
      appointmentType: map['appointment_type'] as String? ?? '',
      date: DateTime.parse(map['date'] as String),
      timeSlot: map['time'] as String? ?? '',
      status: AppointmentStatus.values.firstWhere(
        (e) => e.name == (map['status'] as String? ?? 'pending'),
        orElse: () => AppointmentStatus.pending,
      ),
      notes: map['notes'] as String?,
      meetingLink: map['meeting_link'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }
}
