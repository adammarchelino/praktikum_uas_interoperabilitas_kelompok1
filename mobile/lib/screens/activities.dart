import 'package:flutter/material.dart';

import '../demo_data.dart';
import '../ui.dart';
import 'tickets.dart';

enum ActivityFilter { all, open, mine }

Color bookingColor(BookingStatus status) => switch (status) {
  BookingStatus.open => green,
  BookingStatus.registered => blue,
  BookingStatus.full => amber,
  BookingStatus.closed => muted,
};

void openActivity(BuildContext context, DemoData data, Activity activity) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ActivityDetail(data: data, activity: activity),
    ),
  );
}

class ActivitiesPage extends StatefulWidget {
  const ActivitiesPage({super.key, required this.data});
  final DemoData data;

  @override
  State<ActivitiesPage> createState() => _ActivitiesPageState();
}

class _ActivitiesPageState extends State<ActivitiesPage> {
  String query = '';
  ActivityFilter filter = ActivityFilter.all;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final result = data.activities.where((activity) {
          final status = data.bookingStatus(activity);
          final matchesFilter = switch (filter) {
            ActivityFilter.all => true,
            ActivityFilter.open => status == BookingStatus.open,
            ActivityFilter.mine => status == BookingStatus.registered,
          };
          final content = '${activity.name} ${data.ukm(activity.ukmId).name}';
          return matchesFilter && content.toLowerCase().contains(query);
        }).toList()..sort((a, b) => a.startsAt.compareTo(b.startsAt));
        return PageBody(
          children: [
            const PageHeading(
              'Kegiatan',
              'Lihat jadwal dan daftar kegiatan UKM di Poliwangi.',
            ),
            TextField(
              onChanged: (value) =>
                  setState(() => query = value.trim().toLowerCase()),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari kegiatan atau UKM',
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (value, label) in [
                  (ActivityFilter.all, 'Semua'),
                  (ActivityFilter.open, 'Dibuka'),
                  (ActivityFilter.mine, 'Terdaftar'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: filter == value,
                    onSelected: (_) => setState(() => filter = value),
                  ),
              ],
            ),
            if (result.isEmpty)
              const EmptyPanel(
                Icons.event_busy_outlined,
                'Tidak ada kegiatan yang sesuai.',
              ),
            for (final activity in result)
              ActivityCard(data: data, activity: activity),
          ],
        );
      },
    );
  }
}

class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.data, required this.activity});
  final DemoData data;
  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final status = data.bookingStatus(activity);
    return Panel(
      onTap: () => openActivity(context, data, activity),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(Icons.calendar_month_outlined, color: bookingColor(status)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  data.ukm(activity.ukmId).name,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
                const SizedBox(height: 8),
                MetaLine(
                  Icons.schedule,
                  '${dateLabel(activity.startsAt)} · ${timeLabel(activity.startsAt)}',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(status.label, color: bookingColor(status)),
                    Text(
                      '${data.seatsLeft(activity)}/${activity.capacity} slot tersisa',
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: muted),
        ],
      ),
    );
  }
}

class ActivityDetail extends StatelessWidget {
  const ActivityDetail({super.key, required this.data, required this.activity});
  final DemoData data;
  final Activity activity;

  Future<void> changeRegistration(
    BuildContext context, {
    required bool cancel,
  }) async {
    final proceed = await confirm(
      context,
      cancel ? 'Batalkan pendaftaran?' : 'Daftar kegiatan?',
      cancel
          ? 'Kuota akan dikembalikan setelah pembatalan.'
          : 'Kamu akan mendaftar ke ${activity.name}.',
      cancel ? 'Ya, batalkan' : 'Ya, daftar',
    );
    if (!context.mounted || !proceed) return;
    final error = cancel ? data.cancel(activity) : data.register(activity);
    feedback(
      context,
      error ?? (cancel ? 'Pendaftaran dibatalkan.' : 'Pendaftaran berhasil.'),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail kegiatan')),
    body: SafeArea(
      top: false,
      child: ListenableBuilder(
        listenable: data,
        builder: (context, _) {
          final status = data.bookingStatus(activity);
          final ticket = data.ticketFor(activity.id);
          return PageBody(
            children: [
              CampusBanner(
                title: activity.name,
                subtitle: data.ukm(activity.ukmId).name,
              ),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge(status.label, color: bookingColor(status)),
                    const SizedBox(height: 13),
                    MetaLine(
                      Icons.schedule,
                      '${dateLabel(activity.startsAt)} · ${timeLabel(activity.startsAt)} WIB',
                    ),
                    const SizedBox(height: 8),
                    MetaLine(Icons.place_outlined, activity.venue),
                    const SizedBox(height: 8),
                    MetaLine(
                      Icons.groups_outlined,
                      '${data.seatsLeft(activity)} dari ${activity.capacity} slot tersisa',
                    ),
                  ],
                ),
              ),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle('Tentang kegiatan'),
                    const SizedBox(height: 8),
                    Text(
                      activity.description,
                      style: const TextStyle(color: muted, height: 1.5),
                    ),
                  ],
                ),
              ),
              if (status == BookingStatus.open)
                FilledButton(
                  onPressed: () => changeRegistration(context, cancel: false),
                  child: const Text('Daftar kegiatan'),
                ),
              if (status == BookingStatus.registered && ticket == null) ...[
                const Panel(
                  child: MetaLine(
                    Icons.pending_actions,
                    'Menunggu tiket diterbitkan pengurus UKM.',
                  ),
                ),
                OutlinedButton(
                  onPressed: () => changeRegistration(context, cancel: true),
                  child: const Text('Batalkan pendaftaran'),
                ),
              ],
              if (ticket != null)
                FilledButton(
                  onPressed: () => openTicket(context, data, ticket),
                  child: const Text('Lihat tiket'),
                ),
            ],
          );
        },
      ),
    ),
  );
}
