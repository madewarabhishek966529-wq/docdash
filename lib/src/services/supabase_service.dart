import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/appointment_model.dart';

/// Central data-access layer for all Supabase queries.
/// No UI logic here – only raw DB operations.
class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  SupabaseClient get _db => Supabase.instance.client;
  SupabaseClient get client => _db;

  // ─────────────────────────────────────────────────
  // DOCTORS
  // ─────────────────────────────────────────────────

  /// Fetch all users with role = 'doctor'.
  /// RLS: public read is allowed for doctor rows.
  Future<List<UserModel>> fetchDoctors({bool availableOnly = false}) async {
    var query = _db.from('users').select().eq('role', 'doctor');

    if (availableOnly) {
      query = query.eq('is_available', true);
    }

    final data = await query.order('rating', ascending: false);
    return (data as List)
        .map((row) => UserModel.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Fetch a single doctor profile by their UUID.
  Future<UserModel?> fetchDoctorById(String doctorId) async {
    final data = await _db
        .from('users')
        .select()
        .eq('id', doctorId)
        .eq('role', 'doctor')
        .maybeSingle();

    if (data == null) return null;
    return UserModel.fromMap(data);
  }

  // ─────────────────────────────────────────────────
  // CURRENT USER PROFILE
  // ─────────────────────────────────────────────────

  /// Fetch the logged-in user's profile from `public.users`.
  Future<UserModel?> fetchCurrentUserProfile() async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return null;

    final data = await _db.from('users').select().eq('id', uid).maybeSingle();
    if (data == null) return null;
    return UserModel.fromMap(data);
  }

  /// Update non-role profile fields for the current user.
  Future<void> updateUserProfile(Map<String, dynamic> fields) async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) throw Exception('Not authenticated');

    await _db.from('users').update(fields).eq('id', uid);
  }

  // ─────────────────────────────────────────────────
  // APPOINTMENTS — PATIENT
  // ─────────────────────────────────────────────────

  /// Create a new appointment (status = 'pending').
  /// RLS enforces patient_id = auth.uid().
  Future<AppointmentModel> createAppointment({
    required String doctorId,
    required DateTime date,
    required String time, // 'HH:MM' or 'HH:MM:SS'
    String? notes,
  }) async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) throw Exception('Not authenticated');

    final row = {
      'patient_id': uid,
      'doctor_id': doctorId,
      'date': _formatDate(date),
      'time': time,
      'status': 'pending',
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };

    final result = await _db
        .from('appointments')
        .insert(row)
        .select(
            '*, doctor:doctor_id(name, specialization, hospital, avatar_url)')
        .single();

    return AppointmentModel.fromMap(result);
  }

  /// Fetch all appointments where patient_id = current user, newest first.
  Future<List<AppointmentModel>> fetchPatientAppointments() async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) throw Exception('Not authenticated');

    final data = await _db
        .from('appointments')
        .select(
            '*, doctor:doctor_id(name, specialization, hospital, avatar_url)')
        .eq('patient_id', uid)
        .order('date', ascending: false);

    return (data as List)
        .map((row) => AppointmentModel.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Patient cancels their own appointment (sets status = 'rejected').
  Future<void> cancelAppointment(String appointmentId) async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) throw Exception('Not authenticated');

    await _db
        .from('appointments')
        .update({'status': 'rejected'})
        .eq('id', appointmentId)
        .eq('patient_id', uid);
  }

  // ─────────────────────────────────────────────────
  // APPOINTMENTS — DOCTOR
  // ─────────────────────────────────────────────────

  /// Fetch appointments assigned to logged-in doctor.
  /// Pass [statusFilter] to get only 'pending', 'accepted', or 'rejected'.
  Future<List<AppointmentModel>> fetchDoctorAppointments({
    String? statusFilter,
  }) async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) throw Exception('Not authenticated');

    var query = _db
        .from('appointments')
        .select('*, patient:patient_id(name, avatar_url, phone)')
        .eq('doctor_id', uid);

    if (statusFilter != null) {
      query = query.eq('status', statusFilter);
    }

    final data = await query.order('date', ascending: true);

    return (data as List)
        .map((row) => AppointmentModel.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Doctor accepts or rejects an appointment.
  /// RLS enforces doctor_id = auth.uid().
  Future<void> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus status,
  ) async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) throw Exception('Not authenticated');

    await _db
        .from('appointments')
        .update({'status': status.name})
        .eq('id', appointmentId)
        .eq('doctor_id', uid);
  }

  // ─────────────────────────────────────────────────
  // AVAILABILITY
  // ─────────────────────────────────────────────────

  /// Fetch a doctor's available time-slots for every day they've set.
  Future<List<Map<String, dynamic>>> fetchDoctorAvailability(
      String doctorId) async {
    final data = await _db
        .from('availability')
        .select()
        .eq('doctor_id', doctorId)
        .order('day');

    return (data as List).cast<Map<String, dynamic>>();
  }

  /// Doctor upserts (creates or replaces) a day's time-slots.
  Future<void> upsertAvailability({
    required String day,
    required List<String> timeSlots,
  }) async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) throw Exception('Not authenticated');

    await _db.from('availability').upsert(
      {
        'doctor_id': uid,
        'day': day,
        'time_slots': timeSlots,
      },
      onConflict: 'doctor_id,day',
    );
  }

  // ─────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────

  String _formatDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
