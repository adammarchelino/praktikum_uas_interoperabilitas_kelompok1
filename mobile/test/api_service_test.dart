import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sip_ukm_mahasiswa/services/api_client.dart';
import 'package:sip_ukm_mahasiswa/services/auth_service.dart';
import 'package:sip_ukm_mahasiswa/services/ukm_service.dart';

http.Response reply(Object? data) => http.Response(
  jsonEncode({'success': true, 'data': data, 'message': 'Berhasil'}),
  200,
);

void main() {
  test('catalog and detail map Express fields and divisions', () async {
    final paths = <String>[];
    final ukm = {
      'id': 93,
      'nama': 'UKM Integrasi',
      'deskripsi': null,
      'status_pendaftaran_anggota': 'dibuka',
      'pendaftaran_anggota_ditutup_pada': '2000-01-01T00:00:00.000Z',
    };
    final api = ApiClient(
      baseUrl: Uri.parse('http://localhost:3000/api'),
      client: MockClient((request) async {
        final path = request.url.path;
        paths.add(path);
        expect(request.method, 'GET');
        return switch (path) {
          '/api/ukm' => reply([ukm]),
          '/api/ukm/93' => reply(ukm),
          '/api/ukm/93/divisi' => reply([
            {'nama': 'Publikasi'},
          ]),
          _ => throw StateError('Unexpected path $path'),
        };
      }),
    );
    addTearDown(api.close);
    final service = UkmService(api);

    final rows = await service.list();
    expect(rows.single.name, 'UKM Integrasi');
    expect(rows.single.recruiting, isFalse);
    expect(rows.single.description, 'Deskripsi belum tersedia.');
    expect((await service.detail(rows.single.id)).divisions, ['Publikasi']);
    expect(paths, ['/api/ukm', '/api/ukm/93', '/api/ukm/93/divisi']);
  });

  test(
    'login uses Express auth route and rejects a non-student role',
    () async {
      final api = ApiClient(
        baseUrl: Uri.parse('http://localhost:3000/api'),
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/auth/login');
          expect(request.headers['content-type'], contains('application/json'));
          expect(jsonDecode(request.body), {
            'email': 'staff@example.com',
            'password': 'password',
          });
          return reply({
            'token': 'example-token',
            'user': {'role': 'kemahasiswaan'},
          });
        }),
      );
      addTearDown(api.close);

      await expectLater(
        AuthService(api).login('staff@example.com', 'password'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            403,
          ),
        ),
      );
    },
  );
}
