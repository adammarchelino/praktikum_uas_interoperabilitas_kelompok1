import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../demo_data.dart';
import '../services/api_client.dart';
import '../services/student_service.dart';
import '../ui.dart';

String _when(DateTime? value) => value == null
    ? 'Jadwal belum tersedia'
    : '${dateLabel(value)} · ${timeLabel(value)} WIB';

String _error(Object? failure) {
  if (failure is ApiException) {
    if (failure.statusCode == 401) {
      return 'Sesi berakhir. Buka Akun, lalu keluar dan masuk kembali.';
    }
    return failure.message;
  }
  return 'Data belum bisa diproses. Coba lagi.';
}

class ApiSection<T> extends StatefulWidget {
  const ApiSection({super.key, required this.load, required this.content});
  final Future<T> Function() load;
  final Widget Function(T data, VoidCallback reload) content;

  @override
  State<ApiSection<T>> createState() => _ApiSectionState<T>();
}

class _ApiSectionState<T> extends State<ApiSection<T>> {
  late Future<T> request = widget.load();

  void reload() => setState(() => request = widget.load());

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: request,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Panel(
          child: Column(
            children: [
              Text(_error(snapshot.error)),
              TextButton(onPressed: reload, child: const Text('Coba lagi')),
            ],
          ),
        );
      }
      return widget.content(snapshot.requireData, reload);
    },
  );
}

void _open(BuildContext context, String title, Widget body) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(top: false, child: body),
      ),
    ),
  );
}

class ApiDashboard extends StatelessWidget {
  const ApiDashboard({
    super.key,
    required this.student,
    required this.service,
    required this.onNavigate,
  });

  final Student student;
  final StudentService service;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      CampusBanner(
        title: 'Halo, ${student.name}',
        subtitle: 'Temukan kegiatan kampus dan cek agenda kamu.',
        action: FilledButton(
          onPressed: () => onNavigate(2),
          child: const Text('Jelajahi kegiatan'),
        ),
      ),
      Panel(
        onTap: () => openApiApplications(context, service),
        child: const MetaLine(
          Icons.person_add_alt_1_outlined,
          'Riwayat pengajuan UKM',
        ),
      ),
      Panel(
        onTap: () => onNavigate(3),
        child: const MetaLine(Icons.confirmation_number_outlined, 'Tiket saya'),
      ),
      SectionTitle(
        'Agenda saya',
        action: 'Lihat riwayat',
        onAction: () => _open(
          context,
          'Registrasi saya',
          PageBody(
            children: [
              _RegistrationSection(service: service, agendaOnly: false),
            ],
          ),
        ),
      ),
      _RegistrationSection(service: service, agendaOnly: true),
      const SectionTitle('Kegiatan mendatang'),
      ApiSection(
        load: service.activities,
        content: (events, _) => _ActivityList(
          service: service,
          events: events
              .where(
                (event) => event.startsAt?.isAfter(DateTime.now()) ?? false,
              )
              .take(3),
          empty: 'Belum ada kegiatan mendatang.',
        ),
      ),
    ],
  );
}

class _RegistrationSection extends StatelessWidget {
  const _RegistrationSection({required this.service, required this.agendaOnly});
  final StudentService service;
  final bool agendaOnly;

  @override
  Widget build(BuildContext context) => ApiSection(
    load: service.registrations,
    content: (records, reload) {
      final visible = agendaOnly
          ? (records
                    .where(
                      (row) =>
                          row.active &&
                          (row.startsAt?.isAfter(DateTime.now()) ?? false),
                    )
                    .toList()
                  ..sort((a, b) => a.startsAt!.compareTo(b.startsAt!)))
                .take(3)
          : records;
      if (visible.isEmpty) {
        return EmptyPanel(
          Icons.event_busy_outlined,
          agendaOnly
              ? 'Belum ada agenda mendatang.'
              : 'Belum ada registrasi kegiatan.',
        );
      }
      return Column(
        children: [
          if (!agendaOnly)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: reload,
                child: const Text('Muat ulang'),
              ),
            ),
          for (final record in visible) ...[
            Panel(
              onTap: switch (record.ticketCode) {
                final String code => () => openApiTicket(
                  context,
                  service,
                  code,
                ),
                null => null,
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionTitle(record.activityName),
                  MetaLine(
                    Icons.calendar_today_outlined,
                    _when(record.startsAt),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: StatusBadge(
                      record.active
                          ? (record.ticketCode == null
                                ? 'Menunggu tiket'
                                : 'Terdaftar')
                          : 'Dibatalkan',
                      color: record.active ? blue : red,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      );
    },
  );
}

class ApiActivitiesPage extends StatefulWidget {
  const ApiActivitiesPage({super.key, required this.service});
  final StudentService service;

  @override
  State<ApiActivitiesPage> createState() => _ApiActivitiesPageState();
}

class _ApiActivitiesPageState extends State<ApiActivitiesPage> {
  String query = '';
  bool openOnly = false;

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      const PageHeading(
        'Kegiatan',
        'Cari dan ikuti kegiatan yang diterbitkan UKM.',
      ),
      TextField(
        onChanged: (value) =>
            setState(() => query = value.trim().toLowerCase()),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Cari kegiatan atau UKM',
        ),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: FilterChip(
          label: const Text('Pendaftaran dibuka'),
          selected: openOnly,
          onSelected: (value) => setState(() => openOnly = value),
        ),
      ),
      ApiSection(
        load: widget.service.activities,
        content: (events, reload) => Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: reload,
                child: const Text('Muat ulang'),
              ),
            ),
            _ActivityList(
              service: widget.service,
              events: events.where(
                (event) =>
                    '${event.name} ${event.ukm}'.toLowerCase().contains(
                      query,
                    ) &&
                    (!openOnly || event.unavailable == null),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class ApiUkmActivities extends StatelessWidget {
  const ApiUkmActivities({
    super.key,
    required this.service,
    required this.ukmId,
  });
  final StudentService service;
  final int ukmId;

  @override
  Widget build(BuildContext context) => ApiSection(
    load: () => service.activities(ukmId: ukmId),
    content: (events, _) => _ActivityList(service: service, events: events),
  );
}

class _ActivityList extends StatelessWidget {
  const _ActivityList({
    required this.service,
    required this.events,
    this.empty = 'Tidak ada kegiatan yang sesuai.',
  });
  final StudentService service;
  final Iterable<ApiActivity> events;
  final String empty;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return EmptyPanel(Icons.event_busy_outlined, empty);
    return Column(
      children: [
        for (final event in events) ...[
          Panel(
            onTap: () => _open(
              context,
              'Detail kegiatan',
              _ApiActivityDetail(service: service, id: event.id),
            ),
            child: Row(
              children: [
                const IconTile(Icons.event_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(event.name),
                      Text(event.ukm, style: const TextStyle(color: muted)),
                      const SizedBox(height: 4),
                      MetaLine(Icons.schedule, _when(event.startsAt)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _ApiActivityDetail extends StatelessWidget {
  const _ApiActivityDetail({required this.service, required this.id});
  final StudentService service;
  final int id;

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      ApiSection(
        load: () => service.activity(id),
        content: (event, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CampusBanner(title: event.name, subtitle: event.ukm),
            const SizedBox(height: 12),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MetaLine(Icons.schedule, _when(event.startsAt)),
                  if (event.venue.isNotEmpty)
                    MetaLine(Icons.place_outlined, event.venue),
                  if (event.capacity case final capacity?)
                    MetaLine(
                      Icons.groups_outlined,
                      'Kapasitas $capacity peserta',
                    ),
                  if (event.opensAt != null)
                    MetaLine(
                      Icons.event_outlined,
                      'Dibuka ${_when(event.opensAt)}',
                    ),
                  if (event.closesAt != null)
                    MetaLine(
                      Icons.event_busy_outlined,
                      'Ditutup ${_when(event.closesAt)}',
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (event.description.isNotEmpty) ...[
              Panel(child: Text(event.description)),
              const SizedBox(height: 12),
            ],
            ApiSection(
              load: service.registrations,
              content: (records, _) {
                final current = records
                    .where((row) => row.activityId == id && row.active)
                    .firstOrNull;
                return _RegistrationAction(
                  service: service,
                  event: event,
                  initial: current,
                );
              },
            ),
          ],
        ),
      ),
    ],
  );
}

class _RegistrationAction extends StatefulWidget {
  const _RegistrationAction({
    required this.service,
    required this.event,
    required this.initial,
  });
  final StudentService service;
  final ApiActivity event;
  final ApiRegistration? initial;

  @override
  State<_RegistrationAction> createState() => _RegistrationActionState();
}

class _RegistrationActionState extends State<_RegistrationAction> {
  String? issuedCode;
  bool submitting = false;

  Future<void> register() async {
    if (submitting) return;
    final accepted = await confirm(
      context,
      'Daftar kegiatan?',
      widget.event.name,
      'Daftar',
    );
    if (!accepted || !mounted || submitting) return;
    setState(() => submitting = true);
    try {
      final code = await widget.service.register(widget.event.id);
      if (!mounted) return;
      setState(() => issuedCode = code);
      feedback(context, 'Pendaftaran berhasil dan tiket diterbitkan.');
    } catch (error) {
      if (mounted) feedback(context, _error(error));
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = issuedCode ?? widget.initial?.ticketCode;
    if (code != null) {
      return FilledButton.icon(
        onPressed: () => openApiTicket(context, widget.service, code),
        icon: const Icon(Icons.confirmation_number_outlined),
        label: const Text('Lihat tiket saya'),
      );
    }
    if (widget.initial != null) {
      return const StatusBadge('Terdaftar · Menunggu tiket');
    }
    if (widget.event.unavailable case final message?) {
      return Panel(child: Text(message));
    }
    return FilledButton(
      onPressed: submitting ? null : register,
      child: Text(submitting ? 'Mendaftarkan…' : 'Daftar kegiatan'),
    );
  }
}

class ApiTicketsPage extends StatelessWidget {
  const ApiTicketsPage({super.key, required this.service});
  final StudentService service;

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      const PageHeading(
        'Tiket saya',
        'Lihat tiket yang diterbitkan untuk akunmu.',
      ),
      ApiSection(
        load: service.tickets,
        content: (tickets, reload) => Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: reload,
                child: const Text('Muat ulang'),
              ),
            ),
            if (tickets.isEmpty)
              const EmptyPanel(
                Icons.confirmation_number_outlined,
                'Belum ada tiket.',
              ),
            for (final ticket in tickets) ...[
              Panel(
                onTap: () => openApiTicket(context, service, ticket.code),
                child: Row(
                  children: [
                    const IconTile(Icons.confirmation_number_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionTitle(ticket.activityName),
                          MetaLine(Icons.schedule, _when(ticket.startsAt)),
                          StatusBadge(
                            ticket.active ? 'Tiket aktif' : 'Dibatalkan',
                            color: ticket.active ? green : red,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    ],
  );
}

void openApiTicket(BuildContext context, StudentService service, String code) {
  _open(
    context,
    'Detail tiket',
    PageBody(
      children: [
        ApiSection(
          load: () => service.ticket(code),
          content: (ticket, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CampusBanner(title: ticket.activityName, subtitle: ticket.ukm),
              const SizedBox(height: 12),
              Panel(
                child: Column(
                  children: [
                    StatusBadge(
                      ticket.active ? 'Tiket aktif' : 'Dibatalkan',
                      color: ticket.active ? green : red,
                    ),
                    if (ticket.active) ...[
                      const SizedBox(height: 8),
                      QrImageView(
                        data: ticket.code,
                        size: 176,
                        backgroundColor: Colors.white,
                        semanticsLabel: 'Kode QR tiket',
                      ),
                    ],
                    SelectableText(ticket.code, textAlign: TextAlign.center),
                    TextButton.icon(
                      icon: const Icon(Icons.copy_outlined),
                      label: const Text('Salin kode'),
                      onPressed: () async {
                        try {
                          await Clipboard.setData(
                            ClipboardData(text: ticket.code),
                          );
                          if (context.mounted) {
                            feedback(context, 'Kode tiket disalin.');
                          }
                        } on PlatformException {
                          if (context.mounted) {
                            feedback(
                              context,
                              'Pilih teks kode untuk menyalinnya.',
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Panel(
                child: Column(
                  children: [
                    MetaLine(Icons.person_outline, ticket.participant),
                    if (ticket.nim.isNotEmpty)
                      MetaLine(Icons.badge_outlined, 'NIM ${ticket.nim}'),
                    if (ticket.venue.isNotEmpty)
                      MetaLine(Icons.place_outlined, ticket.venue),
                    MetaLine(Icons.schedule, _when(ticket.startsAt)),
                    if (ticket.issuedAt != null)
                      MetaLine(
                        Icons.confirmation_number_outlined,
                        'Terbit ${_when(ticket.issuedAt)}',
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void openApiApplications(BuildContext context, StudentService service) {
  _open(
    context,
    'Riwayat pengajuan UKM',
    PageBody(
      children: [
        ApiSection(
          load: service.applications,
          content: (applications, reload) => Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: reload,
                  child: const Text('Muat ulang'),
                ),
              ),
              if (applications.isEmpty)
                const EmptyPanel(
                  Icons.history,
                  'Belum ada pengajuan keanggotaan.',
                ),
              for (final application in applications) ...[
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionTitle(application.ukmName),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: StatusBadge(
                          switch (application.status) {
                            'pending' => 'Menunggu tinjauan',
                            'diterima' => 'Diterima',
                            'ditolak' => 'Ditolak',
                            _ => application.status,
                          },
                          color: switch (application.status) {
                            'diterima' => green,
                            'ditolak' => red,
                            _ => amber,
                          },
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (application.submittedAt != null)
                        MetaLine(
                          Icons.schedule,
                          _when(application.submittedAt),
                        ),
                      if (application.reason.isNotEmpty)
                        Text(application.reason),
                      if (application.note.isNotEmpty)
                        Text('Catatan pengurus: ${application.note}'),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class ApiApplicationForm extends StatefulWidget {
  const ApiApplicationForm({
    super.key,
    required this.service,
    required this.ukm,
  });

  final StudentService service;
  final Ukm ukm;

  @override
  State<ApiApplicationForm> createState() => _ApiApplicationFormState();
}

class _ApiApplicationFormState extends State<ApiApplicationForm> {
  final form = GlobalKey<FormState>();
  final reason = TextEditingController();
  bool submitting = false;
  String? error;

  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (submitting || !form.currentState!.validate()) return;
    setState(() {
      submitting = true;
      error = null;
    });
    try {
      await widget.service.apply(widget.ukm.id, reason.text);
      if (mounted) Navigator.pop(context, true);
    } catch (failure) {
      if (mounted) setState(() => error = _error(failure));
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pengajuan keanggotaan')),
    body: SafeArea(
      child: Form(
        key: form,
        child: PageBody(
          children: [
            PageHeading(widget.ukm.name, 'Isi alasan kamu ingin bergabung.'),
            TextFormField(
              controller: reason,
              minLines: 4,
              maxLines: 6,
              maxLength: 2000,
              decoration: const InputDecoration(
                labelText: 'Alasan bergabung',
                alignLabelWithHint: true,
              ),
              validator: (value) => (value ?? '').trim().length < 10
                  ? 'Alasan bergabung minimal 10 karakter.'
                  : null,
            ),
            if (error case final message?)
              Text(message, style: const TextStyle(color: red)),
            FilledButton(
              onPressed: submitting ? null : submit,
              child: Text(submitting ? 'Mengirim…' : 'Kirim pengajuan'),
            ),
          ],
        ),
      ),
    ),
  );
}
