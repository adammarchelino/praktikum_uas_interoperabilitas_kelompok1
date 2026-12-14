import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../demo_data.dart';
import '../ui.dart';
import 'activities.dart';

Color ticketColor(TicketStatus status) => switch (status) {
  TicketStatus.active => blue,
  TicketStatus.attended => green,
  TicketStatus.cancelled => red,
};

void openTicket(BuildContext context, DemoData data, Ticket ticket) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => TicketDetail(data: data, ticket: ticket),
    ),
  );
}

class TicketsPage extends StatelessWidget {
  const TicketsPage({super.key, required this.data});
  final DemoData data;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) {
      final pending = data.registrations.where(
        (activity) => data.ticketFor(activity.id) == null,
      );
      return PageBody(
        children: [
          const PageHeading(
            'Tiket saya',
            'Buka tiket kegiatan dan lihat status kehadiran.',
          ),
          if (data.tickets.isEmpty)
            const EmptyPanel(
              Icons.confirmation_number_outlined,
              'Belum ada tiket yang diterbitkan.',
            ),
          for (final ticket in data.tickets)
            Panel(
              onTap: () => openTicket(context, data, ticket),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconTile(
                    Icons.confirmation_number_outlined,
                    color: ticketColor(ticket.status),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.activity(ticket.activityId).name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        MetaLine(
                          Icons.schedule,
                          dateLabel(data.activity(ticket.activityId).startsAt),
                        ),
                        const SizedBox(height: 7),
                        StatusBadge(
                          ticket.status.label,
                          color: ticketColor(ticket.status),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: muted),
                ],
              ),
            ),
          if (pending.isNotEmpty) ...[
            const SectionTitle('Menunggu tiket'),
            for (final activity in pending)
              Panel(
                onTap: () => openActivity(context, data, activity),
                child: Row(
                  children: [
                    const IconTile(
                      Icons.pending_actions_outlined,
                      color: amber,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        activity.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: muted),
                  ],
                ),
              ),
          ],
        ],
      );
    },
  );
}

class TicketDetail extends StatelessWidget {
  const TicketDetail({super.key, required this.data, required this.ticket});
  final DemoData data;
  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final event = data.activity(ticket.activityId);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail tiket')),
      body: SafeArea(
        top: false,
        child: PageBody(
          children: [
            CampusBanner(
              title: event.name,
              subtitle: data.ukm(event.ukmId).name,
            ),
            Panel(
              child: Column(
                children: [
                  StatusBadge(
                    ticket.status.label,
                    color: ticketColor(ticket.status),
                  ),
                  const SizedBox(height: 11),
                  if (ticket.status != TicketStatus.cancelled)
                    QrImageView(
                      data: ticket.code,
                      size: 180,
                      backgroundColor: Colors.white,
                      semanticsLabel: 'QR tiket demo',
                    ),
                  const SizedBox(height: 6),
                  SelectableText(
                    ticket.code,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: .5,
                    ),
                  ),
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
                            'Kode bisa disalin dari teks tiket.',
                          );
                        }
                      }
                    },
                  ),
                  const Text(
                    'QR contoh untuk demonstrasi.',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            Panel(
              child: Column(
                children: [
                  MetaLine(Icons.person_outline, DemoData.student.name),
                  const SizedBox(height: 8),
                  MetaLine(Icons.badge_outlined, 'NIM ${DemoData.student.nim}'),
                  const SizedBox(height: 8),
                  MetaLine(Icons.place_outlined, event.venue),
                  const SizedBox(height: 8),
                  MetaLine(
                    Icons.schedule,
                    '${dateLabel(event.startsAt)} · ${timeLabel(event.startsAt)} WIB',
                  ),
                  const SizedBox(height: 8),
                  MetaLine(
                    Icons.confirmation_number_outlined,
                    'Diterbitkan ${dateLabel(ticket.issuedAt)}',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
