import 'package:flutter/material.dart';

import 'demo_data.dart';
import 'screens/account.dart';
import 'screens/activities.dart';
import 'screens/tickets.dart';
import 'screens/api_student.dart';
import 'services/api_client.dart';
import 'screens/ukms.dart';
import 'ui.dart';

void main() {
  const baseUrl = String.fromEnvironment('API_BASE_URL');
  runApp(
    baseUrl.isEmpty ? const SipUkmApp() : const ApiStudentApp(baseUrl: baseUrl),
  );
}

class SipUkmApp extends StatefulWidget {
  const SipUkmApp({super.key});

  @override
  State<SipUkmApp> createState() => _SipUkmAppState();
}

class _SipUkmAppState extends State<SipUkmApp> {
  final data = DemoData();
  Student? student;

  @override
  void dispose() {
    data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SIP UKM Poliwangi',
    debugShowCheckedModeBanner: false,
    theme: studentTheme(),
    home: student == null
        ? SignInPage(
            demoMode: true,
            signIn: (email, password) =>
                data.signIn(email, password) ??
                (throw const ApiException('Email atau kata sandi demo salah.')),
            onSignIn: (user) => setState(() => student = user),
          )
        : StudentShell(
            data: data,
            student: student!,
            onSignOut: () => setState(() => student = null),
          ),
  );
}

class StudentShell extends StatefulWidget {
  const StudentShell({
    super.key,
    required this.data,
    required this.student,
    required this.onSignOut,
  });
  final DemoData data;
  final Student student;
  final VoidCallback onSignOut;

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int selected = 0;

  void select(int index) => setState(() => selected = index);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Brand(),
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 16),
          child: Center(child: StatusBadge('Mode demo')),
        ),
      ],
    ),
    body: SafeArea(
      top: false,
      bottom: false,
      child: IndexedStack(
        index: selected,
        children: [
          Dashboard(data: widget.data, onNavigate: select),
          UkmsPage(data: widget.data),
          ActivitiesPage(data: widget.data),
          TicketsPage(data: widget.data),
          AccountPage(
            data: widget.data,
            student: widget.student,
            onSignOut: widget.onSignOut,
          ),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: selected,
      onDestinationSelected: select,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Beranda',
        ),
        NavigationDestination(
          icon: Icon(Icons.groups_outlined),
          selectedIcon: Icon(Icons.groups),
          label: 'UKM',
        ),
        NavigationDestination(
          icon: Icon(Icons.calendar_today_outlined),
          selectedIcon: Icon(Icons.event),
          label: 'Kegiatan',
        ),
        NavigationDestination(
          icon: Icon(Icons.confirmation_number_outlined),
          selectedIcon: Icon(Icons.confirmation_number),
          label: 'Tiket',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Akun',
        ),
      ],
    ),
  );
}

class Dashboard extends StatelessWidget {
  const Dashboard({super.key, required this.data, required this.onNavigate});
  final DemoData data;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) {
      final openEvents = data.activities.where(
        (event) => data.bookingStatus(event) == BookingStatus.open,
      );
      final upcomingRegistrations =
          data.registrations
              .where((event) => event.startsAt.isAfter(DateTime.now()))
              .toList()
            ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
      return PageBody(
        children: [
          CampusBanner(
            title: 'Ruang kegiatan\nmahasiswa',
            subtitle: 'Temukan UKM dan kegiatan yang cocok dengan minatmu.',
            action: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: mint,
                foregroundColor: navy,
              ),
              onPressed: () => onNavigate(2),
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Jelajahi kegiatan'),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 480;
              final width = columns
                  ? (constraints.maxWidth - 10) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: width,
                    child: _QuickLink(
                      title: 'Pendaftaran UKM',
                      icon: Icons.person_add_alt_1_outlined,
                      subtitle: 'Lihat riwayat pengajuan',
                      onTap: () => openApplications(context, data),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _QuickLink(
                      title: 'Tiket saya',
                      icon: Icons.confirmation_number_outlined,
                      subtitle:
                          '${data.tickets.where((ticket) => ticket.status == TicketStatus.active).length} tiket aktif',
                      onTap: () => onNavigate(3),
                    ),
                  ),
                ],
              );
            },
          ),
          if (upcomingRegistrations.isNotEmpty) ...[
            const SectionTitle('Agenda saya'),
            ActivityCard(data: data, activity: upcomingRegistrations.first),
          ],
          SectionTitle(
            'Pendaftaran kegiatan',
            action: 'Lihat semua',
            onAction: () => onNavigate(2),
          ),
          if (openEvents.isEmpty)
            const EmptyPanel(
              Icons.event_busy_outlined,
              'Belum ada kegiatan yang membuka pendaftaran.',
            ),
          for (final activity in openEvents.take(2))
            ActivityCard(data: data, activity: activity),
          SectionTitle(
            'Jelajahi UKM',
            action: 'Lihat semua',
            onAction: () => onNavigate(1),
          ),
          for (final ukm in data.ukms.take(2))
            UkmCard(ukm: ukm, onTap: () => openUkm(context, data, ukm)),
        ],
      );
    },
  );
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.title,
    required this.icon,
    required this.subtitle,
    required this.onTap,
  });
  final String title;
  final IconData icon;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    padding: 12,
    child: Row(
      children: [
        IconTile(icon),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: muted),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: muted),
      ],
    ),
  );
}
