import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sip_ukm_mahasiswa/demo_data.dart';
import 'package:sip_ukm_mahasiswa/screens/student_api_pages.dart';
import 'package:sip_ukm_mahasiswa/services/api_client.dart';
import 'package:sip_ukm_mahasiswa/services/student_service.dart';

http.Response reply(Object? data, [int status = 200]) =>
    http.Response(jsonEncode({'success': true, 'data': data}), status);

void main() {
  const activity = {
    'id': 17,
    'nama': 'Lokakarya Kampus',
    'nama_ukm': 'UKM Uji',
    'lokasi': 'Aula',
    'audiens': 'mahasiswa_poliwangi',
    'kapasitas': 20,
    'mulai_pada': '2050-02-01T03:00:00Z',
  };

  testWidgets(
    'activity registration sends Bearer and displays its API ticket',
    (tester) async {
      final api = ApiClient(
        baseUrl: Uri.parse('http://localhost:3000/api'),
        client: MockClient((request) async {
          switch (request.url.path) {
            case '/api/kegiatan':
              return reply([activity]);
            case '/api/kegiatan/17':
              return reply(activity);
            case '/api/registrasi-kegiatan/saya':
              expect(request.headers['authorization'], 'Bearer session-test');
              return reply([]);
            case '/api/registrasi-kegiatan':
              expect(request.method, 'POST');
              expect(request.headers['authorization'], 'Bearer session-test');
              expect(jsonDecode(request.body), {'kegiatan_id': 17});
              return reply({'kode_tiket': 'SIP-TEST-17'}, 201);
            case '/api/tiket/SIP-TEST-17':
              expect(request.headers['authorization'], 'Bearer session-test');
              return reply({
                'kode_tiket': 'SIP-TEST-17',
                'nama_kegiatan': 'Lokakarya Kampus',
                'nama_ukm': 'UKM Uji',
                'status_tiket': 'aktif',
                'status_registrasi': 'terdaftar',
                'nama_peserta': 'Mahasiswa Uji',
              });
            default:
              throw StateError(request.url.path);
          }
        }),
      );
      addTearDown(api.close);
      final service = StudentService(api, () => 'session-test');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ApiActivitiesPage(service: service)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lokakarya Kampus'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Daftar kegiatan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Daftar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lihat tiket saya'));
      await tester.pumpAndSettle();
      expect(find.byType(QrImageView), findsOneWidget);
      expect(find.text('SIP-TEST-17'), findsOneWidget);
    },
  );

  test(
    'membership writes the Laravel reason key and reads JSON history',
    () async {
      final api = ApiClient(
        baseUrl: Uri.parse('http://localhost:3000/api'),
        client: MockClient((request) async {
          expect(request.headers['authorization'], 'Bearer session-test');
          if (request.method == 'POST') {
            expect(request.url.path, '/api/pendaftaran-anggota');
            expect(jsonDecode(request.body), {
              'ukm_id': 93,
              'jawaban_formulir': {'alasan': 'Ingin belajar publikasi.'},
            });
            return reply({'id': 10, 'status': 'pending'}, 201);
          }
          expect(request.url.path, '/api/pendaftaran-anggota/saya');
          return reply([
            {
              'nama_ukm': 'UKM Uji',
              'status': 'pending',
              'jawaban_formulir': '{"alasan":"Ingin belajar publikasi."}',
            },
          ]);
        }),
      );
      addTearDown(api.close);
      final service = StudentService(api, () => 'session-test');
      await service.apply(93, '  Ingin belajar publikasi.  ');
      final record = (await service.applications()).single;
      expect(record.status, 'pending');
      expect(record.reason, 'Ingin belajar publikasi.');
    },
  );

  testWidgets('membership form validates a short reason before submitting', (
    tester,
  ) async {
    final api = ApiClient(
      baseUrl: Uri.parse('http://localhost:3000/api'),
      client: MockClient(
        (_) async => throw StateError('Unexpected HTTP request'),
      ),
    );
    addTearDown(api.close);
    await tester.pumpWidget(
      MaterialApp(
        home: ApiApplicationForm(
          service: StudentService(api, () => 'session-test'),
          ukm: const Ukm(93, 'UKM Uji', '', '', [], recruiting: true),
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField), 'terlalu');
    await tester.tap(find.text('Kirim pengajuan'));
    await tester.pumpAndSettle();
    expect(find.text('Alasan bergabung minimal 10 karakter.'), findsOneWidget);
  });
}
