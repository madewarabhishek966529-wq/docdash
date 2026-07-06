import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/appointment_model.dart';
import '../models/user_model.dart';
import '../models/models.dart';
import '../services/supabase_service.dart';

class AppointmentProvider extends ChangeNotifier {
  final SupabaseService _service = SupabaseService.instance;
  RealtimeChannel? _subscription;

  List<AppointmentModel> _appointments = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Booking flow state
  UserModel? _bookingDoctor;
  DateTime? _selectedDate;
  TimeSlotModel? _selectedSlot;

  // ─── getters ────────────────────────────────────────────
  List<AppointmentModel> get appointments => _appointments;

  List<AppointmentModel> get upcomingAppointments =>
      _appointments.where((a) => a.isUpcoming || a.isAccepted).toList();

  List<AppointmentModel> get pastAppointments =>
      _appointments.where((a) => a.isPast).toList();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  UserModel? get bookingDoctor => _bookingDoctor;
  DateTime? get selectedDate => _selectedDate;
  TimeSlotModel? get selectedSlot => _selectedSlot;

  bool get canConfirmBooking =>
      _bookingDoctor != null && _selectedDate != null && _selectedSlot != null;

  // ─────────────────────────────────────────────────────────
  // LOAD — called after login.  Uses role to pick the right query.
  // ─────────────────────────────────────────────────────────

  Future<void> loadAppointments(String userId, {UserRole role = UserRole.patient}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (role == UserRole.doctor) {
        _appointments = await _service.fetchDoctorAppointments();
      } else {
        _appointments = await _service.fetchPatientAppointments();
      }
      _setupRealtimeSubscription(userId, role);
    } catch (e) {
      _errorMessage = 'Could not load appointments: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _setupRealtimeSubscription(String userId, UserRole role) {
    _subscription?.unsubscribe();
    _subscription = _service.client
        .channel('public:appointments:\${userId}')
        .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'appointments',
            callback: (payload) {
              _refreshAppointmentsSilently(role);
            })
        .subscribe();
  }

  Future<void> _refreshAppointmentsSilently(UserRole role) async {
    try {
      if (role == UserRole.doctor) {
        _appointments = await _service.fetchDoctorAppointments();
      } else {
        _appointments = await _service.fetchPatientAppointments();
      }
      notifyListeners();
    } catch (_) {}
  }

  // ─────────────────────────────────────────────────────────
  // BOOKING FLOW (patients)
  // ─────────────────────────────────────────────────────────

  void startBooking(UserModel doctor) {
    _bookingDoctor = doctor;
    _selectedDate = null;
    _selectedSlot = null;
    notifyListeners();
  }

  void selectDate(DateTime date) {
    _selectedDate = date;
    _selectedSlot = null;
    notifyListeners();
  }

  void selectSlot(TimeSlotModel slot) {
    _selectedSlot = slot;
    notifyListeners();
  }

  Future<bool> confirmBooking(String userId) async {
    if (!canConfirmBooking) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final newAppointment = await _service.createAppointment(
        doctorId: _bookingDoctor!.id,
        date: _selectedDate!,
        time: _selectedSlot!.startTime,
      );

      _appointments.insert(0, newAppointment);
      _bookingDoctor = null;
      _selectedDate = null;
      _selectedSlot = null;
      return true;
    } catch (e) {
      _errorMessage = 'Booking failed: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────
  // PATIENT — cancel
  // ─────────────────────────────────────────────────────────

  Future<void> cancelAppointment(String appointmentId) async {
    try {
      await _service.cancelAppointment(appointmentId);
      // Update local state optimistically
      final idx = _appointments.indexWhere((a) => a.id == appointmentId);
      if (idx != -1) {
        _appointments[idx] = _appointments[idx].copyWith(
          status: AppointmentStatus.rejected,
        );
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Cancel failed: $e';
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────
  // DOCTOR — accept / reject
  // ─────────────────────────────────────────────────────────

  Future<void> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus status,
  ) async {
    try {
      await _service.updateAppointmentStatus(appointmentId, status);
      // Optimistic update
      final idx = _appointments.indexWhere((a) => a.id == appointmentId);
      if (idx != -1) {
        _appointments[idx] = _appointments[idx].copyWith(status: status);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Status update failed: $e';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.unsubscribe();
    super.dispose();
  }
}
