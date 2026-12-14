import 'package:flutter/material.dart';

import '../demo_data.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/student_service.dart';
import '../services/ukm_service.dart';
import '../ui.dart';
import 'account.dart';
import 'ukms.dart';
import 'student_api_pages.dart';

class ApiStudentApp extends StatefulWidget {
  const ApiStudentApp({super.key, required this.baseUrl});

  final String baseUrl;

  @override
  State<ApiStudentApp> createState() => _ApiStudentAppState();
}

class _ApiStudentAppState extends State<ApiStudentApp> {
  ApiClient? api;
  late final AuthService auth;
  Student? student;
  bool restoring = false;
  bool signingOut = false;
  String? restoreError;

  @override
  void initState() {
    super.initState();
    final uri = Uri.tryParse(widget.baseUrl.trim());
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return;
    }
    final path = uri.path.replaceFirst(RegExp(r'/+$'), '');
    api = ApiClient(
      baseUrl: uri.replace(path: path.endsWith('/api') ? path : '$path/api'),
    );
    auth = AuthService(api!);
    restoring = true;
    restore();
  }

  Future<void> restore() async {
    try {
      final user = await auth.restore();
      if (mounted) setState(() => student = user);
    } on ApiException catch (error) {
      if (mounted) setState(() => restoreError = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => restoreError = 'Sesi belum dapat dibuka. Silakan masuk.',
        );
      }
    } finally {
      if (mounted) setState(() => restoring = false);
    }
  }

  Future<void> signOut() async {
    if (signingOut) return;
    signingOut = true;
    try {
      await auth.logout();
      if (mounted) {
        setState(() {
          student = null;
          restoreError = null;
        });
      }
    } on ApiException catch (error) {
      if (mounted) {
        messenger.currentState?.showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } finally {
      signingOut = false;
    }
  }

  final messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  void dispose() {
    api?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final client = api;
    final user = student;
    return MaterialApp(
      title: 'SIP UKM Poliwangi',
      debugShowCheckedModeBanner: false,
      theme: studentTheme(),
      scaffoldMessengerKey: messenger,
      home: switch ((client, restoring, user)) {
        (null, _, _) => const Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'API_BASE_URL tidak valid. Masukkan URL server Express.',
              ),
            ),
          ),
        ),
        (_, true, _) => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        (_, false, null) => SignInPage(
          demoMode: false,
          signIn: auth.login,
          onSignIn: (user) => setState(() => student = user),
          initialError: restoreError,
        ),
        (final ApiClient client, false, final Student user) => _ApiStudentShell(
          service: UkmService(client),
          studentService: StudentService(client, () => auth.token),
          student: user,
          onSignOut: signOut,
        ),
      },
    );
  }
}

class _ApiStudentShell extends StatefulWidget {
  const _ApiStudentShell({
    required this.service,
    required this.studentService,
    required this.student,
    required this.onSignOut,
  });
  final UkmService service;
  final StudentService studentService;
  final Student student;
  final VoidCallback onSignOut;

  @override
  State<_ApiStudentShell> createState() => _ApiStudentShellState();
}

class _ApiStudentShellState extends State<_ApiStudentShell> {
  int selected = 0;

  void select(int index) => setState(() => selected = index);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Brand()),
    body: SafeArea(
      top: false,
      bottom: false,
      child: switch (selected) {
        0 => ApiDashboard(
          student: widget.student,
          service: widget.studentService,
          onNavigate: select,
        ),
        1 => _ApiCatalog(
          service: widget.service,
          studentService: widget.studentService,
        ),
        2 => ApiActivitiesPage(service: widget.studentService),
        3 => ApiTicketsPage(service: widget.studentService),
        _ => AccountPage(
          student: widget.student,
          onSignOut: widget.onSignOut,
          onApplications: () =>
              openApiApplications(context, widget.studentService),
        ),
      },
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

class _ApiCatalog extends StatefulWidget {
  const _ApiCatalog({required this.service, required this.studentService});
  final UkmService service;
  final StudentService studentService;

  @override
  State<_ApiCatalog> createState() => _ApiCatalogState();
}

class _ApiCatalogState extends State<_ApiCatalog> {
  late Future<List<Ukm>> request = widget.service.list();
  String query = '';
  bool onlyOpen = false;

  Future<void> reload() async {
    final updated = widget.service.list();
    setState(() => request = updated);
    try {
      await updated;
    } catch (_) {
      // FutureBuilder presents the error and retry control.
    }
  }

  void showDetail(Ukm item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ApiUkmDetail(
          service: widget.service,
          studentService: widget.studentService,
          item: item,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Ukm>>(
    future: request,
    builder: (context, snapshot) {
      final results = (snapshot.data ?? const <Ukm>[]).where(
        (ukm) =>
            ukm.name.toLowerCase().contains(query) &&
            (!onlyOpen || ukm.recruiting),
      );
      final loading = snapshot.connectionState != ConnectionState.done;
      return PageBody(
        children: [
          SectionTitle(
            'Katalog UKM',
            action: 'Muat ulang',
            onAction: loading ? null : reload,
          ),
          TextField(
            onChanged: (value) =>
                setState(() => query = value.trim().toLowerCase()),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Cari nama UKM',
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              label: const Text('Penerimaan dibuka'),
              selected: onlyOpen,
              onSelected: (value) => setState(() => onlyOpen = value),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              avatar: const Icon(Icons.history, size: 18),
              label: const Text('Riwayat pengajuan'),
              onPressed: () =>
                  openApiApplications(context, widget.studentService),
            ),
          ),
          if (loading)
            const Center(child: CircularProgressIndicator())
          else if (snapshot.hasError)
            _LoadError(error: snapshot.error, onRetry: reload)
          else if (results.isEmpty)
            EmptyPanel(
              Icons.search_off,
              snapshot.data!.isEmpty
                  ? 'Belum ada UKM aktif.'
                  : 'Tidak ada UKM yang sesuai.',
            )
          else
            for (final item in results)
              UkmCard(ukm: item, onTap: () => showDetail(item)),
        ],
      );
    },
  );
}

class _ApiUkmDetail extends StatefulWidget {
  const _ApiUkmDetail({
    required this.item,
    required this.service,
    required this.studentService,
  });
  final Ukm item;
  final UkmService service;
  final StudentService studentService;

  @override
  State<_ApiUkmDetail> createState() => _ApiUkmDetailState();
}

class _ApiUkmDetailState extends State<_ApiUkmDetail> {
  late Future<Ukm> request = widget.service.detail(widget.item.id);

  bool submitted = false;

  Future<void> openApplication(Ukm item) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            ApiApplicationForm(service: widget.studentService, ukm: item),
      ),
    );
    if (result != true || !mounted) return;
    setState(() => submitted = true);
    feedback(context, 'Pengajuan keanggotaan berhasil dikirim.');
    openApiApplications(context, widget.studentService);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail UKM')),
    body: SafeArea(
      top: false,
      child: FutureBuilder<Ukm>(
        future: request,
        builder: (context, snapshot) {
          final item = snapshot.data;
          return PageBody(
            children: [
              CampusBanner(
                title: widget.item.name,
                subtitle: 'Unit Kegiatan Mahasiswa',
              ),
              if (snapshot.connectionState != ConnectionState.done)
                const Center(child: CircularProgressIndicator())
              else if (snapshot.hasError)
                _LoadError(
                  error: snapshot.error,
                  onRetry: () => setState(
                    () => request = widget.service.detail(widget.item.id),
                  ),
                )
              else if (item != null) ...[
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge(
                        item.recruiting
                            ? 'Penerimaan dibuka'
                            : 'Penerimaan ditutup',
                        color: item.recruiting ? green : muted,
                      ),
                      const SizedBox(height: 10),
                      Text(item.description),
                    ],
                  ),
                ),
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle('Divisi'),
                      const SizedBox(height: 8),
                      if (item.divisions.isEmpty)
                        const Text('Belum ada divisi.'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final division in item.divisions)
                            StatusBadge(division),
                        ],
                      ),
                    ],
                  ),
                ),
                if (submitted)
                  const Panel(
                    child: MetaLine(
                      Icons.history,
                      'Pengajuan menunggu tinjauan.',
                    ),
                  )
                else if (item.recruiting)
                  FilledButton(
                    onPressed: () => openApplication(item),
                    child: const Text('Ajukan keanggotaan'),
                  ),
                if (item.vision case final vision?)
                  Panel(child: _DetailField('Visi', vision)),
                if (item.mission case final mission?)
                  Panel(child: _DetailField('Misi', mission)),
                if (item.contactEmail != null || item.contactNumber != null)
                  Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle('Kontak'),
                        const SizedBox(height: 8),
                        if (item.contactEmail case final email?)
                          MetaLine(Icons.mail_outline, email),
                        if (item.contactNumber case final number?)
                          MetaLine(Icons.phone_outlined, number),
                      ],
                    ),
                  ),
                const SectionTitle('Kegiatan UKM'),
                ApiUkmActivities(
                  service: widget.studentService,
                  ukmId: item.id,
                ),
              ],
            ],
          );
        },
      ),
    ),
  );
}

class _DetailField extends StatelessWidget {
  const _DetailField(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [SectionTitle(label), const SizedBox(height: 8), Text(value)],
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      children: [
        Text(
          error is ApiException
              ? (error as ApiException).message
              : 'Data UKM gagal dimuat.',
        ),
        TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
      ],
    ),
  );
}
