import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import '../models/appointment_model.dart';
import '../models/user_model.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  FirebaseFirestore? get _firestore {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseFirestore.instance;
      }
    } catch (_) {}
    return null;
  }

  fb_auth.FirebaseAuth? get _auth {
    try {
      if (Firebase.apps.isNotEmpty) {
        return fb_auth.FirebaseAuth.instance;
      }
    } catch (_) {}
    return null;
  }

  // ─────────────────────────────────────────────────
  // DOCTORS
  // ─────────────────────────────────────────────────

  /// Fetch doctors from `users` Firestore collection where role == 'doctor'
  Future<List<UserModel>> fetchDoctors({bool availableOnly = false}) async {
    try {
      final db = _firestore;
      if (db == null) return _fallbackDoctors();

      Query query = db.collection('users').where('role', isEqualTo: 'doctor');
      if (availableOnly) {
        query = query.where('is_available', isEqualTo: true);
      }

      final snapshot = await query.get();
      if (snapshot.docs.isEmpty) {
        return _fallbackDoctors();
      }

      return snapshot.docs
          .map((doc) => UserModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
          .toList();
    } catch (_) {
      return _fallbackDoctors();
    }
  }

  /// Fetch a single doctor profile by ID
  Future<UserModel?> fetchDoctorById(String doctorId) async {
    try {
      final db = _firestore;
      if (db == null) {
        final fallback = _fallbackDoctors().where((d) => d.id == doctorId).toList();
        return fallback.isNotEmpty ? fallback.first : null;
      }

      final doc = await db.collection('users').doc(doctorId).get();
      if (!doc.exists) {
        final fallback = _fallbackDoctors().where((d) => d.id == doctorId).toList();
        return fallback.isNotEmpty ? fallback.first : null;
      }
      return UserModel.fromMap({...doc.data()!, 'id': doc.id});
    } catch (_) {
      final fallback = _fallbackDoctors().where((d) => d.id == doctorId).toList();
      return fallback.isNotEmpty ? fallback.first : null;
    }
  }

  // ─────────────────────────────────────────────────
  // CURRENT USER PROFILE
  // ─────────────────────────────────────────────────

  Future<UserModel?> fetchCurrentUserProfile() async {
    final uid = _auth?.currentUser?.uid;
    if (uid == null) return null;

    try {
      final db = _firestore;
      if (db == null) return null;
      final doc = await db.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return UserModel.fromMap({...doc.data()!, 'id': doc.id});
    } catch (_) {
      return null;
    }
  }

  Future<void> updateUserProfile(Map<String, dynamic> fields) async {
    final uid = _auth?.currentUser?.uid;
    if (uid == null) return;
    try {
      await _firestore?.collection('users').doc(uid).set(fields, SetOptions(merge: true));
    } catch (_) {}
  }

  // ─────────────────────────────────────────────────
  // APPOINTMENTS
  // ─────────────────────────────────────────────────

  Future<AppointmentModel> createAppointment({
    required String doctorId,
    required DateTime date,
    required String time,
    String? notes,
  }) async {
    final uid = _auth?.currentUser?.uid ?? 'guest_user';
    final db = _firestore;
    final docRef = db?.collection('appointments').doc();
    final newId = docRef?.id ?? 'appt_${DateTime.now().millisecondsSinceEpoch}';

    final data = {
      'id': newId,
      'patient_id': uid,
      'doctor_id': doctorId,
      'doctor_name': 'Dr. Sarah Jenkins',
      'doctor_specialization': 'Cardiologist',
      'place': 'Stanford Health Care Center',
      'appointment_type': 'In-person Visit',
      'date': date.toIso8601String(),
      'time': time,
      'status': 'pending',
      if (notes != null) 'notes': notes,
      'created_at': DateTime.now().toIso8601String(),
    };

    try {
      if (docRef != null) {
        await docRef.set(data);
      }
    } catch (_) {}

    return AppointmentModel.fromMap(data);
  }

  Future<List<AppointmentModel>> fetchPatientAppointments() async {
    final uid = _auth?.currentUser?.uid ?? 'guest_user';
    try {
      final db = _firestore;
      if (db == null) return _fallbackAppointments();

      final snapshot = await db
          .collection('appointments')
          .where('patient_id', isEqualTo: uid)
          .get();

      if (snapshot.docs.isEmpty) {
        return _fallbackAppointments();
      }

      return snapshot.docs
          .map((doc) => AppointmentModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (_) {
      return _fallbackAppointments();
    }
  }

  Future<void> cancelAppointment(String appointmentId) async {
    try {
      await _firestore
          ?.collection('appointments')
          .doc(appointmentId)
          .update({'status': 'rejected'});
    } catch (_) {}
  }

  Future<List<AppointmentModel>> fetchDoctorAppointments({String? statusFilter}) async {
    final uid = _auth?.currentUser?.uid ?? 'doc_1';
    try {
      final db = _firestore;
      if (db == null) return _fallbackAppointments();

      Query query = db.collection('appointments').where('doctor_id', isEqualTo: uid);
      if (statusFilter != null) {
        query = query.where('status', isEqualTo: statusFilter);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => AppointmentModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
          .toList();
    } catch (_) {
      return _fallbackAppointments();
    }
  }

  Future<void> updateAppointmentStatus(String appointmentId, AppointmentStatus status) async {
    try {
      await _firestore
          ?.collection('appointments')
          .doc(appointmentId)
          .update({'status': status.name});
    } catch (_) {}
  }

  // ─────────────────────────────────────────────────
  // FALLBACK DATA HELPERS
  // ─────────────────────────────────────────────────

  List<UserModel> _fallbackDoctors() {
    return [
      UserModel(
        id: 'doc_1',
        name: 'Dr. Sarah Jenkins',
        email: 'sarah.jenkins@docdash.com',
        role: UserRole.doctor,
        specialization: 'Cardiologist',
        hospital: 'Stanford Health Care Center',
        qualifications: 'MD, FACC - Harvard Medical School',
        rating: 4.9,
        reviewCount: 328,
        experienceYears: 12,
        patientsCount: 2400,
        consultationFee: 120,
        about: 'Board-certified Senior Cardiologist specializing in preventative heart care.',
        createdAt: DateTime.now(),
      ),
      UserModel(
        id: 'doc_2',
        name: 'Dr. Michael Chen',
        email: 'michael.chen@docdash.com',
        role: UserRole.doctor,
        specialization: 'Neurologist',
        hospital: 'UCSF Medical Center',
        qualifications: 'MD, PhD - Johns Hopkins',
        rating: 4.8,
        reviewCount: 215,
        experienceYears: 10,
        patientsCount: 1800,
        consultationFee: 140,
        about: 'Expert neuro-specialist with extensive research in cognitive neurology.',
        createdAt: DateTime.now(),
      ),
      UserModel(
        id: 'doc_3',
        name: 'Dr. Emily Watson',
        email: 'emily.watson@docdash.com',
        role: UserRole.doctor,
        specialization: 'Pediatrician',
        hospital: 'Children\'s Hospital Oakland',
        qualifications: 'MD, FAAP - Stanford University',
        rating: 4.95,
        reviewCount: 412,
        experienceYears: 15,
        patientsCount: 3100,
        consultationFee: 95,
        about: 'Compassionate pediatrician focusing on childhood development and preventive health.',
        createdAt: DateTime.now(),
      ),
      UserModel(
        id: 'doc_4',
        name: 'Dr. Robert Fox',
        email: 'robert.fox@docdash.com',
        role: UserRole.doctor,
        specialization: 'Dermatologist',
        hospital: 'Bay Area Skin & Cosmetic Institute',
        qualifications: 'MD - Yale School of Medicine',
        rating: 4.7,
        reviewCount: 189,
        experienceYears: 8,
        patientsCount: 1400,
        consultationFee: 110,
        about: 'Specialized in clinical dermatology, laser therapy, and skin health.',
        createdAt: DateTime.now(),
      ),
    ];
  }

  List<AppointmentModel> _fallbackAppointments() {
    return [
      AppointmentModel(
        id: 'appt_101',
        patientId: 'guest_user',
        doctorId: 'doc_1',
        doctorName: 'Dr. Sarah Jenkins',
        doctorSpecialization: 'Cardiologist',
        place: 'Stanford Health Care Center',
        appointmentType: 'In-person Visit',
        date: DateTime.now().add(const Duration(days: 1)),
        timeSlot: '09:30 AM',
        status: AppointmentStatus.pending,
        notes: 'Annual routine heart screening',
        createdAt: DateTime.now(),
      ),
      AppointmentModel(
        id: 'appt_102',
        patientId: 'guest_user',
        doctorId: 'doc_3',
        doctorName: 'Dr. Emily Watson',
        doctorSpecialization: 'Pediatrician',
        place: 'Children\'s Hospital Oakland',
        appointmentType: 'Video Call',
        date: DateTime.now().subtract(const Duration(days: 7)),
        timeSlot: '02:00 PM',
        status: AppointmentStatus.rejected,
        notes: 'Follow-up consultation',
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
    ];
  }
}
