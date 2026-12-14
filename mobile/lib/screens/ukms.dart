import 'package:flutter/material.dart';

import '../demo_data.dart';
import '../ui.dart';
import 'activities.dart';

IconData ukmIcon(int id) => switch (id) {
  1 => Icons.palette_outlined,
  2 => Icons.landscape_outlined,
  3 => Icons.storefront_outlined,
  4 => Icons.volunteer_activism_outlined,
  _ => Icons.sports_volleyball_outlined,
};

Color ukmColor(int id) => switch (id) {
  1 => const Color(0xFF6345AE),
  2 => green,
  3 => amber,
  4 => red,
  _ => blue,
};

void openUkm(BuildContext context, DemoData data, Ukm ukm) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => UkmDetail(data: data, ukm: ukm),
    ),
  );
}

class UkmsPage extends StatefulWidget {
  const UkmsPage({super.key, required this.data});
  final DemoData data;

  @override
  State<UkmsPage> createState() => _UkmsPageState();
}

class _UkmsPageState extends State<UkmsPage> {
  String query = '';
  bool onlyOpen = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final results = data.ukms.where((ukm) {
          final matches = '${ukm.name} ${ukm.category}'.toLowerCase().contains(
            query,
          );
          return matches && (!onlyOpen || ukm.recruiting);
        }).toList();
        return PageBody(
          children: [
            const PageHeading(
              'Katalog UKM',
              'Kenali organisasi mahasiswa dan divisi yang ada di Poliwangi.',
            ),
            TextField(
              onChanged: (value) =>
                  setState(() => query = value.trim().toLowerCase()),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari nama atau kategori UKM',
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                FilterChip(
                  label: const Text('Penerimaan dibuka'),
                  selected: onlyOpen,
                  onSelected: (value) => setState(() => onlyOpen = value),
                ),
                ActionChip(
                  avatar: const Icon(Icons.history, size: 17),
                  label: const Text('Riwayat pengajuan'),
                  onPressed: () => openApplications(context, data),
                ),
              ],
            ),
            if (results.isEmpty)
              const EmptyPanel(Icons.search_off, 'Tidak ada UKM yang sesuai.'),
            for (final ukm in results)
              UkmCard(ukm: ukm, onTap: () => openUkm(context, data, ukm)),
          ],
        );
      },
    );
  }
}

class UkmCard extends StatelessWidget {
  const UkmCard({super.key, required this.onTap, required this.ukm});
  final VoidCallback onTap;
  final Ukm ukm;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(ukmIcon(ukm.id), color: ukmColor(ukm.id)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ukm.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (ukm.category.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  ukm.category,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
              ],
              const SizedBox(height: 8),
              StatusBadge(
                ukm.recruiting ? 'Penerimaan dibuka' : 'Penerimaan ditutup',
                color: ukm.recruiting ? green : muted,
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: muted),
      ],
    ),
  );
}

class UkmDetail extends StatelessWidget {
  const UkmDetail({super.key, required this.data, required this.ukm});
  final DemoData data;
  final Ukm ukm;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail UKM')),
    body: SafeArea(
      top: false,
      child: ListenableBuilder(
        listenable: data,
        builder: (context, _) {
          final application = data.applicationFor(ukm.id);
          final events = data.activities.where(
            (event) =>
                event.ukmId == ukm.id &&
                !event.startsAt.isBefore(DateTime.now()),
          );
          return PageBody(
            children: [
              CampusBanner(title: ukm.name, subtitle: ukm.category),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge(
                      ukm.recruiting
                          ? 'Penerimaan dibuka'
                          : 'Penerimaan ditutup',
                      color: ukm.recruiting ? green : muted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ukm.description,
                      style: const TextStyle(color: muted, height: 1.5),
                    ),
                    const SizedBox(height: 15),
                    const SectionTitle('Divisi'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final name in ukm.divisions) StatusBadge(name),
                      ],
                    ),
                  ],
                ),
              ),
              if (data.canApply(ukm))
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ApplicationForm(data: data, ukm: ukm),
                    ),
                  ),
                  child: const Text('Ajukan keanggotaan'),
                ),
              if (application != null)
                Panel(
                  onTap: () => openApplications(context, data),
                  child: MetaLine(
                    Icons.history,
                    'Pengajuan saya · ${application.status.label}',
                  ),
                ),
              if (events.isNotEmpty) ...[
                const SectionTitle('Kegiatan mendatang'),
                for (final event in events)
                  ActivityCard(data: data, activity: event),
              ],
            ],
          );
        },
      ),
    ),
  );
}

class ApplicationForm extends StatefulWidget {
  const ApplicationForm({super.key, required this.data, required this.ukm});
  final DemoData data;
  final Ukm ukm;

  @override
  State<ApplicationForm> createState() => _ApplicationFormState();
}

class _ApplicationFormState extends State<ApplicationForm> {
  final form = GlobalKey<FormState>();
  final reason = TextEditingController();

  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  void submit() {
    if (!form.currentState!.validate()) return;
    final error = widget.data.apply(widget.ukm, reason.text);
    if (error != null) {
      feedback(context, error);
      return;
    }
    feedback(context, 'Pengajuan keanggotaan berhasil dikirim.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pendaftaran UKM')),
    body: SafeArea(
      top: false,
      child: Form(
        key: form,
        child: PageBody(
          children: [
            PageHeading(widget.ukm.name, 'Isi alasan kamu ingin bergabung.'),
            TextFormField(
              controller: reason,
              minLines: 4,
              maxLines: 7,
              maxLength: 2000,
              decoration: const InputDecoration(
                labelText: 'Alasan bergabung',
                alignLabelWithHint: true,
              ),
              validator: (value) => (value ?? '').trim().length < 10
                  ? 'Alasan bergabung minimal 10 karakter.'
                  : null,
            ),
            FilledButton(
              onPressed: submit,
              child: const Text('Kirim pengajuan'),
            ),
          ],
        ),
      ),
    ),
  );
}

void openApplications(BuildContext context, DemoData data) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => ApplicationsPage(data: data)));
}

class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key, required this.data});
  final DemoData data;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Riwayat pengajuan')),
    body: SafeArea(
      top: false,
      child: ListenableBuilder(
        listenable: data,
        builder: (context, _) => PageBody(
          children: [
            const PageHeading(
              'Pendaftaran UKM',
              'Pantau status pengajuan keanggotaan kamu.',
            ),
            if (data.applications.isEmpty)
              const EmptyPanel(
                Icons.history,
                'Belum ada pengajuan keanggotaan.',
              ),
            for (final application in data.applications)
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(data.ukm(application.ukmId).name),
                    const SizedBox(height: 8),
                    StatusBadge(
                      application.status.label,
                      color: switch (application.status) {
                        ApplicationStatus.pending => amber,
                        ApplicationStatus.accepted => green,
                        ApplicationStatus.rejected => red,
                      },
                    ),
                    const SizedBox(height: 8),
                    MetaLine(Icons.schedule, dateLabel(application.date)),
                    const SizedBox(height: 6),
                    Text(
                      application.reason,
                      style: const TextStyle(color: muted),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
