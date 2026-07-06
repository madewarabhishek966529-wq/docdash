import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/models.dart';
import '../services/supabase_service.dart';

class DoctorProvider extends ChangeNotifier {
  final SupabaseService _service = SupabaseService.instance;

  List<UserModel> _doctors = [];
  List<UserModel> _filteredDoctors = [];
  String _selectedCategory = '';
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;
  UserModel? _selectedDoctor;

  // Static category list (UI only – no DB table needed)
  final List<CategoryModel> _categories = const [
    CategoryModel(id: 'all',         name: 'All',           iconName: 'medical_services', doctorCount: 0, colorHex: '#6C63FF'),
    CategoryModel(id: 'cardiologist',name: 'Cardiology',    iconName: 'favorite',         doctorCount: 0, colorHex: '#FF6584'),
    CategoryModel(id: 'neurologist', name: 'Neurology',     iconName: 'psychology',       doctorCount: 0, colorHex: '#43CBFF'),
    CategoryModel(id: 'orthopedic',  name: 'Orthopedics',   iconName: 'accessibility_new',doctorCount: 0, colorHex: '#F7971E'),
    CategoryModel(id: 'dermatologist',name:'Dermatology',   iconName: 'face',             doctorCount: 0, colorHex: '#C471ED'),
    CategoryModel(id: 'pediatrician',name: 'Pediatrics',    iconName: 'child_care',       doctorCount: 0, colorHex: '#12c2e9'),
    CategoryModel(id: 'gynecologist',name: 'Gynecology',    iconName: 'pregnant_woman',   doctorCount: 0, colorHex: '#f64f59'),
    CategoryModel(id: 'psychiatrist',name: 'Psychiatry',    iconName: 'self_improvement', doctorCount: 0, colorHex: '#11998e'),
  ];

  List<UserModel> get doctors => _filteredDoctors;
  List<UserModel> get allDoctors => _doctors;
  List<CategoryModel> get categories => _categories;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserModel? get selectedDoctor => _selectedDoctor;

  List<UserModel> get featuredDoctors =>
      _doctors.where((d) => d.rating >= 4.7).toList();

  // ─────────────────────────────────────────────
  // LOAD
  // ─────────────────────────────────────────────

  Future<void> loadData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _doctors = await _service.fetchDoctors();
      _applyFilters();
    } catch (e) {
      _errorMessage = 'Could not load doctors: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────
  // FILTER / SEARCH
  // ─────────────────────────────────────────────

  void selectCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void clearCategoryFilter() {
    _selectedCategory = '';
    _applyFilters();
  }

  void search(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void _applyFilters() {
    var result = _doctors;

    if (_selectedCategory.isNotEmpty && _selectedCategory != 'all') {
      result = result
          .where((d) =>
              (d.specialization ?? '').toLowerCase() ==
              _selectedCategory.toLowerCase())
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((d) =>
              d.name.toLowerCase().contains(q) ||
              (d.specialization ?? '').toLowerCase().contains(q) ||
              (d.hospital ?? '').toLowerCase().contains(q))
          .toList();
    }

    _filteredDoctors = result;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // SELECT SINGLE DOCTOR
  // ─────────────────────────────────────────────

  Future<void> selectDoctor(String id) async {
    // Try local cache first
    final cached = _doctors.where((d) => d.id == id).toList();
    if (cached.isNotEmpty) {
      _selectedDoctor = cached.first;
      notifyListeners();
      return;
    }

    // Fallback: fetch from Supabase
    try {
      _selectedDoctor = await _service.fetchDoctorById(id);
      notifyListeners();
    } catch (_) {
      // silently ignore – UI can handle null selectedDoctor
    }
  }

  // ─────────────────────────────────────────────
  // TIME SLOTS (static – can be replaced with DB availability later)
  // ─────────────────────────────────────────────

  List<TimeSlotModel> getSlots(String period) {
    switch (period) {
      case 'morning':
        return _morningSlots;
      case 'afternoon':
        return _afternoonSlots;
      case 'evening':
        return _eveningSlots;
      default:
        return [];
    }
  }

  static const List<TimeSlotModel> _morningSlots = [
    TimeSlotModel(id: 'm1', label: '08:00 AM', startTime: '08:00', endTime: '08:30', period: 'morning'),
    TimeSlotModel(id: 'm2', label: '08:30 AM', startTime: '08:30', endTime: '09:00', period: 'morning'),
    TimeSlotModel(id: 'm3', label: '09:00 AM', startTime: '09:00', endTime: '09:30', period: 'morning'),
    TimeSlotModel(id: 'm4', label: '09:30 AM', startTime: '09:30', endTime: '10:00', period: 'morning'),
    TimeSlotModel(id: 'm5', label: '10:00 AM', startTime: '10:00', endTime: '10:30', period: 'morning'),
    TimeSlotModel(id: 'm6', label: '10:30 AM', startTime: '10:30', endTime: '11:00', period: 'morning'),
    TimeSlotModel(id: 'm7', label: '11:00 AM', startTime: '11:00', endTime: '11:30', period: 'morning'),
    TimeSlotModel(id: 'm8', label: '11:30 AM', startTime: '11:30', endTime: '12:00', period: 'morning'),
  ];

  static const List<TimeSlotModel> _afternoonSlots = [
    TimeSlotModel(id: 'a1', label: '12:00 PM', startTime: '12:00', endTime: '12:30', period: 'afternoon'),
    TimeSlotModel(id: 'a2', label: '12:30 PM', startTime: '12:30', endTime: '13:00', period: 'afternoon'),
    TimeSlotModel(id: 'a3', label: '01:00 PM', startTime: '13:00', endTime: '13:30', period: 'afternoon'),
    TimeSlotModel(id: 'a4', label: '01:30 PM', startTime: '13:30', endTime: '14:00', period: 'afternoon'),
    TimeSlotModel(id: 'a5', label: '02:00 PM', startTime: '14:00', endTime: '14:30', period: 'afternoon'),
    TimeSlotModel(id: 'a6', label: '02:30 PM', startTime: '14:30', endTime: '15:00', period: 'afternoon'),
  ];

  static const List<TimeSlotModel> _eveningSlots = [
    TimeSlotModel(id: 'e1', label: '05:00 PM', startTime: '17:00', endTime: '17:30', period: 'evening'),
    TimeSlotModel(id: 'e2', label: '05:30 PM', startTime: '17:30', endTime: '18:00', period: 'evening'),
    TimeSlotModel(id: 'e3', label: '06:00 PM', startTime: '18:00', endTime: '18:30', period: 'evening'),
    TimeSlotModel(id: 'e4', label: '06:30 PM', startTime: '18:30', endTime: '19:00', period: 'evening'),
    TimeSlotModel(id: 'e5', label: '07:00 PM', startTime: '19:00', endTime: '19:30', period: 'evening'),
  ];
}
