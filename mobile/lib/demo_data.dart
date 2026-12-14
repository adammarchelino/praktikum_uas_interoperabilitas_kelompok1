import 'package:flutter/foundation.dart';

class Student {
  const Student({required this.name, required this.nim, required this.email});

  final String name;
  final String nim;
  final String email;
}

class Ukm {
  const Ukm(
    this.id,
    this.name,
    this.category,
    this.description,
    this.divisions, {
    required this.recruiting,
    this.vision,
    this.mission,
    this.contactEmail,
    this.contactNumber,
  });

  factory Ukm.fromJson(
    Map<String, dynamic> json, {
    List<String> divisions = const [],
  }) {
    final id = int.tryParse('${json['id']}');
    final name = json['nama'];
    if (id == null || name is! String || name.trim().isEmpty) {
      throw const FormatException('Data UKM tidak memuat ID atau nama.');
    }

    String? field(String key) {
      final value = json[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
      return null;
    }

    final now = DateTime.now();
    final opens = DateTime.tryParse(
      field('pendaftaran_anggota_dibuka_pada') ?? '',
    );
    final closes = DateTime.tryParse(
      field('pendaftaran_anggota_ditutup_pada') ?? '',
    );
    return Ukm(
      id,
      name,
      '',
      field('deskripsi') ?? 'Deskripsi belum tersedia.',
      List.unmodifiable(divisions),
      recruiting:
          json['status_pendaftaran_anggota'] == 'dibuka' &&
          (opens == null || !now.isBefore(opens)) &&
          (closes == null || !now.isAfter(closes)),
      vision: field('visi'),
      mission: field('misi'),
      contactEmail: field('email_kontak'),
      contactNumber: field('nomor_kontak'),
    );
  }

  final int id;
  final String name;
  final String category;
  final String description;
  final List<String> divisions;
  final bool recruiting;
  final String? vision;
  final String? mission;
  final String? contactEmail;
  final String? contactNumber;
}

class Activity {
  const Activity({
    required this.id,
    required this.ukmId,
    required this.name,
    required this.description,
    required this.venue,
    required this.startsAt,
    required this.capacity,
    required this.occupied,
    this.bookingOpen = true,
  });

  final int id;
  final int ukmId;
  final String name;
  final String description;
  final String venue;
  final DateTime startsAt;
  final int capacity;
  final int occupied;
  final bool bookingOpen;
}

enum ApplicationStatus {
  pending('Menunggu tinjauan'),
  accepted('Diterima'),
  rejected('Ditolak');

  const ApplicationStatus(this.label);
  final String label;
}

class MembershipApplication {
  const MembershipApplication(this.ukmId, this.reason, this.date, this.status);

  final int ukmId;
  final String reason;
  final DateTime date;
  final ApplicationStatus status;
}

enum TicketStatus {
  active('Tiket aktif'),
  attended('Hadir'),
  cancelled('Dibatalkan');

  const TicketStatus(this.label);
  final String label;
}

class Ticket {
  const Ticket(this.activityId, this.code, this.issuedAt, this.status);

  final int activityId;
  final String code;
  final DateTime issuedAt;
  final TicketStatus status;
}

enum BookingStatus {
  open('Pendaftaran dibuka'),
  full('Kuota penuh'),
  closed('Pendaftaran ditutup'),
  registered('Terdaftar');

  const BookingStatus(this.label);
  final String label;
}

class DemoData extends ChangeNotifier {
  DemoData() {
    final today = _inWib(DateTime.now());
    DateTime day(int offset, int hour) =>
        DateTime.utc(today.year, today.month, today.day + offset, hour - 7);
    activities = List.unmodifiable([
      Activity(
        id: 1,
        ukmId: 1,
        name: 'Workshop Tari Banyuwangi',
        description:
            'Kenali dasar gerak tari Banyuwangi dan berlatih bersama '
            'anggota UKM Geniwangi. Kegiatan terbuka bagi mahasiswa pemula.',
        venue: 'Aula Poliwangi',
        startsAt: day(4, 9),
        capacity: 40,
        occupied: 26,
      ),
      Activity(
        id: 2,
        ukmId: 2,
        name: 'Pelatihan Dasar Pecinta Alam',
        description:
            'Belajar navigasi, persiapan perlengkapan, dan keterampilan '
            'dasar berkegiatan di alam terbuka bersama UKM Mapala.',
        venue: 'Lapangan Poliwangi',
        startsAt: day(8, 7),
        capacity: 30,
        occupied: 19,
      ),
      Activity(
        id: 3,
        ukmId: 3,
        name: 'Kelas Bisnis Mahasiswa',
        description:
            'Susun ide usaha dan pelajari cara memvalidasi produk '
            'melalui latihan singkat bersama mahasiswa.',
        venue: 'Ruang Seminar',
        startsAt: day(12, 10),
        capacity: 25,
        occupied: 25,
      ),
      Activity(
        id: 4,
        ukmId: 4,
        name: 'Pelatihan Pertolongan Pertama',
        description: 'Latihan dasar pertolongan pertama bersama UKM KSR.',
        venue: 'Gedung Kemahasiswaan',
        startsAt: day(-7, 8),
        capacity: 30,
        occupied: 27,
        bookingOpen: false,
      ),
      Activity(
        id: 5,
        ukmId: 5,
        name: 'Latihan Voli Bersama',
        description: 'Latihan teknik dasar voli bersama UKM Olahraga.',
        venue: 'Lapangan Poliwangi',
        startsAt: day(2, 15),
        capacity: 20,
        occupied: 12,
        bookingOpen: false,
      ),
    ]);
    _tickets.addAll([
      Ticket(2, 'SIPUKM-DEMO-MAPALA-002', day(-1, 10), TicketStatus.active),
      Ticket(4, 'SIPUKM-DEMO-KSR-004', day(-9, 10), TicketStatus.attended),
    ]);
    _applications.add(
      MembershipApplication(
        4,
        'Saya ingin belajar pertolongan pertama dan kegiatan sosial.',
        day(-10, 13),
        ApplicationStatus.accepted,
      ),
    );
  }

  static const student = Student(
    name: 'Mahasiswa Demo',
    nim: '0000000001',
    email: 'mahasiswa@example.com',
  );
  static const password = 'Demo1234';

  final List<Ukm> ukms = const [
    Ukm(
      1,
      'UKM Geniwangi',
      'Seni & budaya',
      'Ruang berkarya dan melestarikan seni serta budaya Banyuwangi.',
      ['Tari', 'Musik', 'Publikasi'],
      recruiting: true,
    ),
    Ukm(
      2,
      'UKM Mapala',
      'Alam & lingkungan',
      'Wadah mahasiswa yang tertarik pada kegiatan alam dan lingkungan.',
      ['Penjelajahan', 'Konservasi'],
      recruiting: true,
    ),
    Ukm(
      3,
      'UKM Kewirausahaan',
      'Kewirausahaan',
      'Komunitas untuk belajar dan mengembangkan ide usaha mahasiswa.',
      ['Pengembangan Usaha', 'Pemasaran'],
      recruiting: false,
    ),
    Ukm(
      4,
      'UKM Korps Sukarela',
      'Sosial & kemanusiaan',
      'Wadah kegiatan kemanusiaan dan edukasi pertolongan pertama.',
      ['Relawan', 'Edukasi'],
      recruiting: true,
    ),
    Ukm(
      5,
      'UKM Olahraga',
      'Olahraga',
      'Komunitas pengembangan minat dan bakat olahraga mahasiswa.',
      ['Voli', 'Futsal', 'Bulu Tangkis'],
      recruiting: false,
    ),
  ];
  late final List<Activity> activities;
  final Set<int> _registrations = {2, 4, 5};
  final List<Ticket> _tickets = [];
  final List<MembershipApplication> _applications = [];

  List<Ticket> get tickets => List.unmodifiable(_tickets);
  List<MembershipApplication> get applications =>
      List.unmodifiable(_applications);
  List<Activity> get registrations => activities
      .where((activity) => _registrations.contains(activity.id))
      .toList();

  Student? signIn(String email, String enteredPassword) {
    return email.trim().toLowerCase() == student.email &&
            enteredPassword == password
        ? student
        : null;
  }

  Ukm ukm(int id) => ukms.firstWhere((item) => item.id == id);
  Activity activity(int id) => activities.firstWhere((item) => item.id == id);

  Ticket? ticketFor(int activityId) {
    for (final ticket in _tickets) {
      if (ticket.activityId == activityId) return ticket;
    }
    return null;
  }

  MembershipApplication? applicationFor(int ukmId) {
    for (final application in _applications) {
      if (application.ukmId == ukmId) return application;
    }
    return null;
  }

  bool canApply(Ukm ukm) {
    final status = applicationFor(ukm.id)?.status;
    return ukm.recruiting &&
        status != ApplicationStatus.pending &&
        status != ApplicationStatus.accepted;
  }

  String? apply(Ukm ukm, String reason) {
    if (!canApply(ukm)) return 'Pengajuan UKM ini sedang tidak tersedia.';
    final cleanReason = reason.trim();
    if (cleanReason.length < 10 || cleanReason.length > 2000) {
      return 'Alasan bergabung harus berisi 10–2000 karakter.';
    }
    _applications.insert(
      0,
      MembershipApplication(
        ukm.id,
        cleanReason,
        DateTime.now(),
        ApplicationStatus.pending,
      ),
    );
    notifyListeners();
    return null;
  }

  int seatsLeft(Activity activity) {
    final used =
        activity.occupied + (_registrations.contains(activity.id) ? 1 : 0);
    return (activity.capacity - used).clamp(0, activity.capacity);
  }

  BookingStatus bookingStatus(Activity activity) {
    if (_registrations.contains(activity.id)) return BookingStatus.registered;
    if (!activity.bookingOpen || !DateTime.now().isBefore(activity.startsAt)) {
      return BookingStatus.closed;
    }
    return seatsLeft(activity) == 0 ? BookingStatus.full : BookingStatus.open;
  }

  String? register(Activity activity) {
    final status = bookingStatus(activity);
    if (status != BookingStatus.open) return status.label;
    _registrations.add(activity.id);
    notifyListeners();
    return null;
  }

  bool canCancel(Activity activity) =>
      _registrations.contains(activity.id) && ticketFor(activity.id) == null;

  String? cancel(Activity activity) {
    if (!canCancel(activity)) return 'Pendaftaran ini tidak dapat dibatalkan.';
    _registrations.remove(activity.id);
    notifyListeners();
    return null;
  }
}

DateTime _inWib(DateTime date) => date.toUtc().add(const Duration(hours: 7));

String dateLabel(DateTime date) {
  final local = _inWib(date);
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${local.day} ${months[local.month - 1]} ${local.year}';
}

String timeLabel(DateTime date) {
  final local = _inWib(date);
  return '${local.hour.toString().padLeft(2, '0')}.${local.minute.toString().padLeft(2, '0')}';
}
