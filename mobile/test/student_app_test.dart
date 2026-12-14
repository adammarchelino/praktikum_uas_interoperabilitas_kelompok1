import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sip_ukm_mahasiswa/demo_data.dart';
import 'package:sip_ukm_mahasiswa/main.dart';

void main() {
  test(
    'registration changes capacity and keeps an issued ticket protected',
    () {
      final data = DemoData();
      addTearDown(data.dispose);
      final activity = data.activity(1);

      expect(data.seatsLeft(activity), 14);
      expect(data.register(activity), isNull);
      expect(data.seatsLeft(activity), 13);
      expect(data.register(activity), isNotNull);
      expect(data.ticketFor(activity.id), isNull);
      expect(data.cancel(activity), isNull);
      expect(data.seatsLeft(activity), 14);
      expect(data.register(data.activity(3)), 'Kuota penuh');
      expect(data.cancel(data.activity(2)), isNotNull);
    },
  );

  test(
    'UKM rejects short, duplicate, closed, and already active applications',
    () {
      final data = DemoData();
      addTearDown(data.dispose);
      final ukm = data.ukm(1);
      const reason = 'Saya ingin belajar tari Banyuwangi.';
      expect(data.apply(ukm, '  singkat  '), isNotNull);
      expect(data.apply(ukm, reason), isNull);
      expect(data.applicationFor(ukm.id)?.status, ApplicationStatus.pending);
      expect(data.apply(ukm, reason), isNotNull);
      expect(data.apply(data.ukm(3), reason), isNotNull);
      expect(data.apply(data.ukm(4), reason), isNotNull);
    },
  );

  testWidgets(
    'student registers, sees ticket pending, opens QR, then signs out',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const SipUkmApp());

      Future<void> tapText(String label) async {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await tapText('Isi akun demo');
      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pumpAndSettle();
      expect(find.text('Mode demo'), findsOneWidget);

      await tapText('Kegiatan');
      await tester.enterText(find.byType(TextField), 'Workshop');
      await tester.pumpAndSettle();
      await tapText('Workshop Tari Banyuwangi');
      await tapText('Daftar kegiatan');
      await tapText('Ya, daftar');
      expect(
        find.text('Menunggu tiket diterbitkan pengurus UKM.'),
        findsOneWidget,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapText('Tiket');
      expect(find.text('Menunggu tiket'), findsOneWidget);
      await tapText('Pelatihan Dasar Pecinta Alam');
      expect(find.byType(QrImageView), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapText('Akun');
      await tapText('Keluar');
      await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
      await tester.pumpAndSettle();
      expect(find.text('Isi akun demo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
