import 'dart:convert';

import 'api_client.dart';

class StudentService {
  const StudentService(this._api, this._token);
  final ApiClient _api;
  final String Function() _token;

  Future<List<ApiActivity>> activities({int? ukmId}) => _list(
    ukmId == null ? 'kegiatan' : 'ukm/$ukmId/kegiatan',
    ApiActivity.fromJson,
  );

  Future<ApiActivity> activity(int id) async =>
      ApiActivity.fromJson(apiObject(await _api.get('kegiatan/$id')));

  Future<List<ApiRegistration>> registrations() => _list(
    'registrasi-kegiatan/saya',
    ApiRegistration.fromJson,
    authenticated: true,
  );

  Future<String> register(int id) async {
    final json = apiObject(
      await _api.post(
        'registrasi-kegiatan',
        token: _token(),
        body: {'kegiatan_id': id},
      ),
    );
    return _requiredString(json, 'kode_tiket');
  }

  Future<List<ApiTicket>> tickets() =>
      _list('tiket', ApiTicket.fromJson, authenticated: true);

  Future<ApiTicket> ticket(String code) async => ApiTicket.fromJson(
    apiObject(await _api.get('tiket/$code', token: _token())),
  );

  Future<List<ApiApplication>> applications() => _list(
    'pendaftaran-anggota/saya',
    ApiApplication.fromJson,
    authenticated: true,
  );

  Future<void> apply(int ukmId, String reason) async {
    await _api.post(
      'pendaftaran-anggota',
      token: _token(),
      body: {
        'ukm_id': ukmId,
        'jawaban_formulir': {'alasan': reason.trim()},
      },
    );
  }

  Future<List<T>> _list<T>(
    String path,
    T Function(Map<String, dynamic>) parse, {
    bool authenticated = false,
  }) async {
    final json = apiList(
      await _api.get(path, token: authenticated ? _token() : null),
    );
    return json.map((item) => parse(apiObject(item))).toList();
  }
}

class ApiActivity {
  ApiActivity.fromJson(Map<String, dynamic> json)
    : id = _requiredId(json, 'id'),
      name = _requiredString(json, 'nama'),
      ukm = _requiredString(json, 'nama_ukm'),
      description = _text(json['deskripsi']),
      venue = _text(json['lokasi']),
      startsAt = _date(json['mulai_pada']),
      opensAt = _date(json['pendaftaran_dibuka_pada']),
      closesAt = _date(json['pendaftaran_ditutup_pada']),
      capacity = int.tryParse('${json['kapasitas']}'),
      audience = _text(json['audiens']);

  final int id;
  final String name, ukm, description, venue, audience;
  final DateTime? startsAt, opensAt, closesAt;
  final int? capacity;

  String? get unavailable {
    final now = DateTime.now();
    if (audience != 'mahasiswa_poliwangi') {
      return 'Registrasi melalui akun mahasiswa tidak tersedia.';
    }
    if (opensAt case final opens? when now.isBefore(opens)) {
      return 'Pendaftaran belum dibuka.';
    }
    if (closesAt case final closes? when now.isAfter(closes)) {
      return 'Pendaftaran sudah ditutup.';
    }
    return null;
  }
}

class ApiRegistration {
  ApiRegistration.fromJson(Map<String, dynamic> json)
    : activityId = _requiredId(json, 'kegiatan_id'),
      activityName = _requiredString(json, 'nama_kegiatan'),
      status = _requiredString(json, 'status'),
      startsAt = _date(json['mulai_pada']),
      ticketCode = json['kode_tiket'] as String?;

  final int activityId;
  final String activityName, status;
  final DateTime? startsAt;
  final String? ticketCode;

  bool get active => status == 'terdaftar';
}

class ApiTicket {
  ApiTicket.fromJson(Map<String, dynamic> json)
    : code = _requiredString(json, 'kode_tiket'),
      activityName = _requiredString(json, 'nama_kegiatan'),
      status = _requiredString(json, 'status_tiket'),
      registrationStatus = _text(json['status_registrasi']),
      participant = _text(json['nama_peserta']),
      nim = _text(json['nim']),
      ukm = _text(json['nama_ukm']),
      venue = _text(json['lokasi']),
      startsAt = _date(json['mulai_pada']),
      issuedAt = _date(json['diterbitkan_pada']);

  final String code,
      activityName,
      status,
      registrationStatus,
      participant,
      nim,
      ukm,
      venue;
  final DateTime? startsAt, issuedAt;

  bool get active => status == 'aktif' && registrationStatus != 'dibatalkan';
}

class ApiApplication {
  ApiApplication.fromJson(Map<String, dynamic> json)
    : ukmName = _requiredString(json, 'nama_ukm'),
      status = _requiredString(json, 'status'),
      reason = _reason(json['jawaban_formulir']),
      note = _text(json['catatan_pengurus']),
      submittedAt = _date(json['diajukan_pada']);

  final String ukmName, status, reason, note;
  final DateTime? submittedAt;

  static String _reason(Object? value) {
    if (value is String) {
      try {
        value = jsonDecode(value);
      } on FormatException {
        return '';
      }
    }
    return value is Map ? _text(value['alasan']) : '';
  }
}

String _text(Object? value) => value?.toString().trim() ?? '';
DateTime? _date(Object? value) => DateTime.tryParse(_text(value));

String _requiredString(Map<String, dynamic> json, String key) {
  final result = _text(json[key]);
  if (result.isNotEmpty) return result;
  throw const ApiException('Format data API tidak sesuai.');
}

int _requiredId(Map<String, dynamic> json, String key) {
  final result = int.tryParse(_text(json[key]));
  if (result != null && result > 0) return result;
  throw const ApiException('ID pada respons API tidak valid.');
}
