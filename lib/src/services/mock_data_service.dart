import '../models/doctor_model.dart';
import '../models/models.dart';
import '../models/appointment_model.dart';

class MockDataService {
  MockDataService._();
  static final MockDataService instance = MockDataService._();

  // ─── CATEGORIES ───────────────────────────────────────────────────────────

  List<CategoryModel> get categories => const [
        CategoryModel(
          id: 'cat1',
          name: 'Pediatrics',
          iconName: 'pediatrics',
          doctorCount: 45,
          colorHex: '#FF6B9D',
        ),
        CategoryModel(
          id: 'cat2',
          name: 'Neurosurgery',
          iconName: 'neurology',
          doctorCount: 32,
          colorHex: '#845EF7',
        ),
        CategoryModel(
          id: 'cat3',
          name: 'Cardiology',
          iconName: 'cardiology',
          doctorCount: 67,
          colorHex: '#E63946',
        ),
        CategoryModel(
          id: 'cat4',
          name: 'Prosthetics',
          iconName: 'prosthetics',
          doctorCount: 18,
          colorHex: '#2D9CDB',
        ),
        CategoryModel(
          id: 'cat5',
          name: 'Dentistry',
          iconName: 'dentistry',
          doctorCount: 89,
          colorHex: '#06D6A0',
        ),
        CategoryModel(
          id: 'cat6',
          name: 'Orthopedics',
          iconName: 'orthopedics',
          doctorCount: 54,
          colorHex: '#F4A261',
        ),
        CategoryModel(
          id: 'cat7',
          name: 'Dermatology',
          iconName: 'dermatology',
          doctorCount: 41,
          colorHex: '#FF9FF3',
        ),
        CategoryModel(
          id: 'cat8',
          name: 'Psychiatry',
          iconName: 'psychiatry',
          doctorCount: 29,
          colorHex: '#54A0FF',
        ),
      ];

  // ─── DOCTORS ──────────────────────────────────────────────────────────────

  List<DoctorModel> get doctors => const [
        DoctorModel(
          id: 'doc1',
          name: 'Dr. Salma Zaman',
          specialization: 'Medicine & Heart Specialist',
          category: 'Cardiology',
          hospital: 'Good Health Care',
          qualifications: 'MBBS, FCPS',
          rating: 4.8,
          reviewCount: 312,
          experienceYears: 8,
          patientsCount: 1080,
          proceduresCount: 2050,
          consultationFee: 120,
          about:
              'Dr. Salma Zaman is a highly experienced Medicine and Heart Specialist with over 8 years of dedicated practice. She has treated over a thousand patients and is known for her compassionate care and precise diagnosis. Her expertise spans cardiovascular diseases, hypertension management, and preventive cardiology.',
          location: 'New City Clinic, Boston',
        ),
        DoctorModel(
          id: 'doc2',
          name: 'Dr. Serena Gomez',
          specialization: 'Cardiology Specialist',
          category: 'Cardiology',
          hospital: 'Good Health Clinic',
          qualifications: 'MBBS, FCPS',
          rating: 4.7,
          reviewCount: 287,
          experienceYears: 8,
          patientsCount: 1080,
          proceduresCount: 2050,
          consultationFee: 100,
          about:
              'Dr. Serena Gomez is a distinguished Cardiology Specialist renowned for her patient-centered approach and clinical excellence. With extensive training in interventional cardiology and heart failure management, she brings world-class care to every patient she treats.',
          location: 'New City Clinic, Boston',
        ),
        DoctorModel(
          id: 'doc3',
          name: 'Dr. Farid Raihan',
          specialization: 'Medicine Specialist',
          category: 'Cardiology',
          hospital: 'City Medical Center',
          qualifications: 'MBBS, MD',
          rating: 4.6,
          reviewCount: 198,
          experienceYears: 7,
          patientsCount: 3010,
          proceduresCount: 1450,
          consultationFee: 90,
          about:
              'Dr. Farid Raihan is a skilled Medicine Specialist with 7 years of experience in internal medicine and chronic disease management, providing comprehensive healthcare solutions.',
          location: 'New City Clinic, Boston',
        ),
        DoctorModel(
          id: 'doc4',
          name: 'Dr. Khan Shakib',
          specialization: 'Medicine Specialist',
          category: 'Pediatrics',
          hospital: 'Green Valley Hospital',
          qualifications: 'MBBS, DCH',
          rating: 4.5,
          reviewCount: 145,
          experienceYears: 8,
          patientsCount: 1080,
          proceduresCount: 980,
          consultationFee: 80,
          about:
              'Dr. Khan Shakib specializes in pediatric medicine with a gentle approach to child healthcare, ensuring the youngest patients receive the best possible care.',
          location: 'New City Clinic, Boston',
        ),
        DoctorModel(
          id: 'doc5',
          name: 'Dr. Masuda Khan',
          specialization: 'Medicine Specialist',
          category: 'Neurosurgery',
          hospital: 'Metro Brain Institute',
          qualifications: 'MBBS, MS (Neurosurgery)',
          rating: 4.9,
          reviewCount: 421,
          experienceYears: 1,
          patientsCount: 2100,
          proceduresCount: 760,
          consultationFee: 150,
          about:
              'Dr. Masuda Khan is an emerging neurosurgery specialist combining modern techniques with precision care for complex neurological conditions.',
          location: 'New City Clinic, Boston',
        ),
        DoctorModel(
          id: 'doc6',
          name: 'Dr. Juno Raihan',
          specialization: 'Medicine Specialist',
          category: 'Orthopedics',
          hospital: 'Bone & Joint Center',
          qualifications: 'MBBS, MS (Ortho)',
          rating: 4.4,
          reviewCount: 167,
          experienceYears: 4,
          patientsCount: 1080,
          proceduresCount: 569,
          consultationFee: 95,
          about:
              'Dr. Juno Raihan is an orthopedic specialist focused on joint replacement and sports injury rehabilitation with 4 years of dedicated practice.',
          location: 'New City Clinic, Boston',
        ),
        DoctorModel(
          id: 'doc7',
          name: 'Dr. Saima Khan',
          specialization: 'Medicine Specialist',
          category: 'Dermatology',
          hospital: 'Skin & Wellness Clinic',
          qualifications: 'MBBS, DDVL',
          rating: 4.6,
          reviewCount: 203,
          experienceYears: 2,
          patientsCount: 1080,
          proceduresCount: 569,
          consultationFee: 75,
          about:
              'Dr. Saima Khan is a dermatologist specializing in skin conditions, cosmetic dermatology, and advanced laser treatments for diverse skin types.',
          location: 'New City Clinic, Boston',
        ),
      ];

  DoctorModel? getDoctorById(String id) {
    try {
      return doctors.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  List<DoctorModel> searchDoctors(String query) {
    final q = query.toLowerCase();
    return doctors.where((d) {
      return d.name.toLowerCase().contains(q) ||
          d.specialization.toLowerCase().contains(q) ||
          d.category.toLowerCase().contains(q);
    }).toList();
  }

  List<DoctorModel> getDoctorsByCategory(String category) {
    return doctors.where((d) => d.category == category).toList();
  }

  // ─── TIME SLOTS ───────────────────────────────────────────────────────────

  List<TimeSlotModel> get morningSlots => const [
        TimeSlotModel(
          id: 'ms1',
          label: '10:10 am',
          startTime: '10:10',
          endTime: '10:40',
          period: 'morning',
        ),
        TimeSlotModel(
          id: 'ms2',
          label: '10:30 am',
          startTime: '10:30',
          endTime: '11:00',
          period: 'morning',
        ),
        TimeSlotModel(
          id: 'ms3',
          label: '10:50 am',
          startTime: '10:50',
          endTime: '11:20',
          period: 'morning',
          isAvailable: false,
        ),
        TimeSlotModel(
          id: 'ms4',
          label: '11:20 am',
          startTime: '11:20',
          endTime: '11:50',
          period: 'morning',
        ),
        TimeSlotModel(
          id: 'ms5',
          label: '11:40 am',
          startTime: '11:40',
          endTime: '12:10',
          period: 'morning',
        ),
        TimeSlotModel(
          id: 'ms6',
          label: '12:00 pm',
          startTime: '12:00',
          endTime: '12:30',
          period: 'morning',
        ),
      ];

  List<TimeSlotModel> get afternoonSlots => const [
        TimeSlotModel(
          id: 'af1',
          label: '02:00 pm',
          startTime: '14:00',
          endTime: '14:30',
          period: 'afternoon',
        ),
        TimeSlotModel(
          id: 'af2',
          label: '02:20 pm',
          startTime: '14:20',
          endTime: '14:50',
          period: 'afternoon',
          isAvailable: false,
        ),
        TimeSlotModel(
          id: 'af3',
          label: '02:40 pm',
          startTime: '14:40',
          endTime: '15:10',
          period: 'afternoon',
        ),
        TimeSlotModel(
          id: 'af4',
          label: '03:00 pm',
          startTime: '15:00',
          endTime: '15:30',
          period: 'afternoon',
        ),
        TimeSlotModel(
          id: 'af5',
          label: '03:30 pm',
          startTime: '15:30',
          endTime: '16:00',
          period: 'afternoon',
        ),
        TimeSlotModel(
          id: 'af6',
          label: '04:00 pm',
          startTime: '16:00',
          endTime: '16:30',
          period: 'afternoon',
        ),
      ];

  List<TimeSlotModel> get eveningSlots => const [
        TimeSlotModel(
          id: 'ev1',
          label: '07:00 pm',
          startTime: '19:00',
          endTime: '19:30',
          period: 'evening',
        ),
        TimeSlotModel(
          id: 'ev2',
          label: '07:20 pm',
          startTime: '19:20',
          endTime: '19:50',
          period: 'evening',
        ),
        TimeSlotModel(
          id: 'ev3',
          label: '07:40 pm',
          startTime: '19:40',
          endTime: '20:10',
          period: 'evening',
          isAvailable: false,
        ),
        TimeSlotModel(
          id: 'ev4',
          label: '08:00 pm',
          startTime: '20:00',
          endTime: '20:30',
          period: 'evening',
        ),
        TimeSlotModel(
          id: 'ev5',
          label: '08:20 pm',
          startTime: '20:20',
          endTime: '20:50',
          period: 'evening',
        ),
        TimeSlotModel(
          id: 'ev6',
          label: '08:40 pm',
          startTime: '20:40',
          endTime: '21:10',
          period: 'evening',
        ),
      ];

  // ─── NOTIFICATIONS ────────────────────────────────────────────────────────

  List<NotificationModel> get notifications => [
        NotificationModel(
          id: 'n1',
          title: 'Remind For Serial',
          body:
              'It is a long established fact that a reader and will not be distracted.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 11)),
          type: 'reminder',
        ),
        NotificationModel(
          id: 'n2',
          title: 'Notification From Dr. Istiak',
          body:
              'It is a long established fact that a reader and will not be distracted.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 22)),
          type: 'update',
        ),
        NotificationModel(
          id: 'n3',
          title: 'Notification From Dr. Sharfia',
          body:
              'It is a long established fact that a reader and will not be distracted.',
          timestamp: DateTime.now().subtract(const Duration(hours: 7)),
          type: 'booking',
        ),
        NotificationModel(
          id: 'n4',
          title: 'Remind For Serial',
          body:
              'It is a long established fact that a reader and will not be distracted.',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
          type: 'reminder',
        ),
        NotificationModel(
          id: 'n5',
          title: 'Notification From Dr. Istiak',
          body:
              'It is a long established fact that a reader and will not be distracted.',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 9)),
          type: 'update',
          isRead: true,
        ),
      ];

  // ─── CONVERSATIONS ────────────────────────────────────────────────────────

  List<ConversationModel> get conversations => [
        ConversationModel(
          id: 'conv1',
          doctorId: 'doc7',
          doctorName: 'Dr. Malek Khan',
          doctorSpecialization: 'Medicine Specialist',
          lastMessage: 'It is a long established fact that a reader and will be distracted.',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
          unreadCount: 2,
          messages: [
            MessageModel(
              id: 'm1',
              senderId: 'user1',
              receiverId: 'doc7',
              content: 'Hello Doctor! How Are You Doing?',
              timestamp: DateTime.now().subtract(const Duration(hours: 2)),
            ),
            MessageModel(
              id: 'm2',
              senderId: 'doc7',
              receiverId: 'user1',
              content:
                  'we denounce with righteous indignation and dislike men who are so beguiled and demoralized that they cannot foresee the pain.',
              timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 45)),
            ),
            MessageModel(
              id: 'm3',
              senderId: 'user1',
              receiverId: 'doc7',
              content: 'when nothing prevents our living able to do what on the best account, every plea is to be welcomed.',
              timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
            ),
            MessageModel(
              id: 'm4',
              senderId: 'doc7',
              receiverId: 'user1',
              content: 'If you are going to use a passage of Lorem Ipsum, you need to be sure that isn\'t anything embarrassing.',
              timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 10)),
            ),
            MessageModel(
              id: 'm5',
              senderId: 'user1',
              receiverId: 'doc7',
              content: 'There are many variations of passages of Lorem Ipsum available, but the majority have suffered.',
              timestamp: DateTime.now().subtract(const Duration(hours: 1)),
            ),
          ],
        ),
        ConversationModel(
          id: 'conv2',
          doctorId: 'doc2',
          doctorName: 'Dr. Nurjahan Khan',
          doctorSpecialization: 'Cardiology Specialist',
          lastMessage: 'It is a long established fact that a reader and will be distracted.',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 45)),
        ),
        ConversationModel(
          id: 'conv3',
          doctorId: 'doc3',
          doctorName: 'Dr. Raiaa Rashid',
          doctorSpecialization: 'Medicine Specialist',
          lastMessage: 'It is a long established fact that a reader and will be distracted.',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 33)),
        ),
        ConversationModel(
          id: 'conv4',
          doctorId: 'doc4',
          doctorName: 'Dr. Salim Pulash',
          doctorSpecialization: 'Pediatrics Specialist',
          lastMessage: 'It is a long established fact that a reader and will be distracted.',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 3)),
        ),
        ConversationModel(
          id: 'conv5',
          doctorId: 'doc5',
          doctorName: 'Dr. Farid Raihan',
          doctorSpecialization: 'Neurosurgery Specialist',
          lastMessage: 'It is a long established fact that a reader and will be distracted.',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 53)),
        ),
        ConversationModel(
          id: 'conv6',
          doctorId: 'doc6',
          doctorName: 'Dr. Ishtaka Hassan',
          doctorSpecialization: 'Orthopedics Specialist',
          lastMessage: 'It is a long established fact that a reader and will be distracted.',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 12)),
        ),
        ConversationModel(
          id: 'conv7',
          doctorId: 'doc1',
          doctorName: 'Dr. Shak Faria Khan',
          doctorSpecialization: 'Medicine Specialist',
          lastMessage: 'It is a long established fact that a reader and will be distracted.',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 4)),
        ),
      ];

  // ─── SAMPLE APPOINTMENTS ──────────────────────────────────────────────────

  List<AppointmentModel> getSampleAppointments(String userId) => [
        AppointmentModel(
          id: 'apt1',
          patientId: userId,
          doctorId: 'doc2',
          doctorName: 'Dr. Adam Smith',
          doctorSpecialization: 'Dentist',
          place: 'New City Clinic',
          appointmentType: 'Dentist',
          date: DateTime(2020, 8, 3),
          timeSlot: '2:20 PM',
          status: AppointmentStatus.accepted,
          createdAt: DateTime(2020, 8, 1),
        ),
        AppointmentModel(
          id: 'apt2',
          patientId: userId,
          doctorId: 'doc2',
          doctorName: 'Dr. Adam Smith',
          doctorSpecialization: 'Dentist',
          place: 'New City Clinic',
          appointmentType: 'Dentist',
          date: DateTime(2020, 8, 3),
          timeSlot: '2:20 PM',
          status: AppointmentStatus.rejected,
          createdAt: DateTime(2020, 8, 1),
        ),
        AppointmentModel(
          id: 'apt3',
          patientId: userId,
          doctorId: 'doc2',
          doctorName: 'Dr. Adam Smith',
          doctorSpecialization: 'Dentist',
          place: 'New City Clinic',
          appointmentType: 'Dentist',
          date: DateTime(2020, 8, 3),
          timeSlot: '2:20 PM',
          status: AppointmentStatus.accepted,
          createdAt: DateTime(2020, 8, 1),
        ),
        AppointmentModel(
          id: 'apt4',
          patientId: userId,
          doctorId: 'doc2',
          doctorName: 'Dr. Adam Smith',
          doctorSpecialization: 'Dentist',
          place: 'New City Clinic',
          appointmentType: 'Dentist',
          date: DateTime(2020, 1, 1),
          timeSlot: '2:20 PM',
          status: AppointmentStatus.rejected,
          createdAt: DateTime(2019, 12, 29),
        ),
        AppointmentModel(
          id: 'apt5',
          patientId: userId,
          doctorId: 'doc3',
          doctorName: 'Dr. Farid Kamal',
          doctorSpecialization: 'Dentist',
          place: 'New Teen Clinic',
          appointmentType: 'Dentist',
          date: DateTime(2020, 2, 21),
          timeSlot: '2:20 PM',
          status: AppointmentStatus.rejected,
          createdAt: DateTime(2020, 2, 18),
        ),
        AppointmentModel(
          id: 'apt6',
          patientId: userId,
          doctorId: 'doc2',
          doctorName: 'Dr. Adam Smith',
          doctorSpecialization: 'Dentist',
          place: 'New City Clinic',
          appointmentType: 'Dentist',
          date: DateTime(2020, 3, 20),
          timeSlot: '2:20 PM',
          status: AppointmentStatus.rejected,
          createdAt: DateTime(2020, 3, 18),
        ),
        AppointmentModel(
          id: 'apt7',
          patientId: userId,
          doctorId: 'doc2',
          doctorName: 'Dr. Adam Smith',
          doctorSpecialization: 'Dentist',
          place: 'New City Clinic',
          appointmentType: 'Dentist',
          date: DateTime(2020, 3, 28),
          timeSlot: '2:20 PM',
          status: AppointmentStatus.rejected,
          createdAt: DateTime(2020, 3, 25),
        ),
      ];
}
