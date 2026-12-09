import 'package:flutter/material.dart';
import 'constants/app_constants.dart';
import 'l10n/app_localizations.dart';
import 'models/ticket.dart';
import 'services/api_service.dart';
import 'services/location_service.dart';
import 'services/storage_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('id');

  void _toggleTheme() {
    setState(() {
      _themeMode =
      _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _changeLocale(Locale newLocale) {
    setState(() {
      _locale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '${AppConstants.nim} - IT Support',
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SplashPage(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
        currentLocale: _locale,
        onChangeLocale: _changeLocale,
      ),
    );
  }
}

class SplashPage extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final Locale currentLocale;
  final ValueChanged<Locale> onChangeLocale;

  const SplashPage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.currentLocale,
    required this.onChangeLocale,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.support_agent, size: 96, color: Colors.indigo),
              const SizedBox(height: 24),
              Text(
                l10n.appTitle,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                '${AppConstants.nama}\nNIM: ${AppConstants.nim} (Genap)',
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HomePage(
                          isDarkMode: isDarkMode,
                          onToggleTheme: onToggleTheme,
                          currentLocale: currentLocale,
                          onChangeLocale: onChangeLocale,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(l10n.enterApp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final Locale currentLocale;
  final ValueChanged<Locale> onChangeLocale;
  final List<Ticket>? initialTickets;

  const HomePage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.currentLocale,
    required this.onChangeLocale,
    this.initialTickets,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  List<Ticket> _tickets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialTickets != null) {
      _tickets = List<Ticket>.from(widget.initialTickets!);
      _isLoading = false;
    } else {
      _loadTickets();
    }
  }

  Future<void> _loadTickets() async {
    setState(() => _isLoading = true);
    try {
      final localTickets = await _storageService.loadTickets();
      if (localTickets.isNotEmpty) {
        setState(() => _tickets = localTickets);
      } else {
        final apiTickets = await _apiService.fetchInitialTickets();
        await _storageService.saveTickets(apiTickets);
        setState(() => _tickets = apiTickets);
      }
    } catch (e) {
      _showSnackBar('Error: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteTicket(Ticket ticket) async {
    setState(() => _isLoading = true);
    try {
      await _apiService.deleteTicket(ticket.id);
      _tickets.removeWhere((t) => t.id == ticket.id);
      await _storageService.saveTickets(_tickets);
      setState(() {});
      _showSnackBar('Tiket #${ticket.id} dihapus', Colors.orange);
    } catch (e) {
      _showSnackBar('Gagal menghapus: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'In Progress':
        return Colors.orange;
      case 'Resolved':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  String _localizedStatus(AppLocalizations l10n, String status) {
    switch (status) {
      case 'In Progress':
        return l10n.statusInProgress;
      case 'Resolved':
        return l10n.statusResolved;
      default:
        return l10n.statusOpen;
    }
  }

  String _localizedCategory(AppLocalizations l10n, String category) {
    switch (category) {
      case 'Software':
        return l10n.software;
      case 'Network':
        return l10n.network;
      default:
        return l10n.hardware;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.appTitle} - ${AppConstants.nim}'),
        actions: [
          IconButton(
            tooltip: l10n.darkMode,
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            tooltip: l10n.reportSummary,
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SummarySettingsPage(
                    tickets: _tickets,
                    currentLocale: widget.currentLocale,
                    onChangeLocale: widget.onChangeLocale,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tickets.isEmpty
          ? Center(child: Text(l10n.noTickets))
          : GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.80,
        ),
        itemCount: _tickets.length,
        itemBuilder: (context, index) {
          final ticket = _tickets[index];
          return Card(
            elevation: 2,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final updated = await Navigator.push<Ticket>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailTicketPage(ticket: ticket),
                  ),
                );
                if (updated != null) {
                  setState(() {
                    _tickets[index] = updated;
                  });
                  await _storageService.saveTickets(_tickets);
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor(ticket.status)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _localizedStatus(l10n, ticket.status),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _statusColor(ticket.status),
                            ),
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: l10n.delete,
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 20,
                          ),
                          onPressed: () => _deleteTicket(ticket),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ticket.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        ticket.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Chip(
                      label: Text(
                        _localizedCategory(l10n, ticket.category),
                        style: const TextStyle(fontSize: 11),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push<Ticket>(
            context,
            MaterialPageRoute(builder: (_) => const CreateTicketPage()),
          );
          if (created != null) {
            setState(() {
              _tickets.insert(0, created);
            });
            await _storageService.saveTickets(_tickets);
          }
        },
        icon: const Icon(Icons.add),
        label: Text(l10n.createReport),
      ),
    );
  }
}

class CreateTicketPage extends StatefulWidget {
  const CreateTicketPage({super.key});

  @override
  State<CreateTicketPage> createState() => _CreateTicketPageState();
}

class _CreateTicketPageState extends State<CreateTicketPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  final ApiService _apiService = ApiService();
  final LocationService _locationService = LocationService();

  String _selectedCategory = 'Hardware';
  double? _latitude;
  double? _longitude;
  bool _isGettingLocation = false;
  bool _isSubmitting = false;

  Future<void> _getLocation() async {
    setState(() => _isGettingLocation = true);
    final result = await _locationService.getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _latitude = result.latitude;
      _longitude = result.longitude;
      _isGettingLocation = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.isFallback
              ? 'Menggunakan koordinat fallback kampus: $_latitude, $_longitude'
              : 'Koordinat LBS didapatkan: $_latitude, $_longitude',
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final newTicket = Ticket(
        id: 0,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        category: _selectedCategory,
        status: 'Open',
        latitude: _latitude ?? AppConstants.campusLat,
        longitude: _longitude ?? AppConstants.campusLng,
      );

      final created = await _apiService.createTicket(newTicket);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan berhasil dikirim!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, created);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.createReport} - ${AppConstants.nim}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: l10n.issueTitle,
                  border: const OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? '${l10n.issueTitle} wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.description,
                  border: const OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? '${l10n.description} wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: l10n.category,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(value: 'Hardware', child: Text(l10n.hardware)),
                  DropdownMenuItem(value: 'Software', child: Text(l10n.software)),
                  DropdownMenuItem(value: 'Network', child: Text(l10n.network)),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _isGettingLocation ? null : _getLocation,
                icon: _isGettingLocation
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.my_location),
                label: Text(l10n.getLocation),
              ),
              if (_latitude != null && _longitude != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${l10n.location}: $_latitude, $_longitude',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const CircularProgressIndicator()
                      : Text(l10n.saveReport),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetailTicketPage extends StatefulWidget {
  final Ticket ticket;

  const DetailTicketPage({super.key, required this.ticket});

  @override
  State<DetailTicketPage> createState() => _DetailTicketPageState();
}

class _DetailTicketPageState extends State<DetailTicketPage> {
  late String _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.ticket.status;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.ticketDetail} - ${AppConstants.nim}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.ticket.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('${l10n.category}: ${widget.ticket.category}'),
            const SizedBox(height: 8),
            Text(
              '${l10n.location}: ${widget.ticket.latitude}, ${widget.ticket.longitude}',
            ),
            const Divider(height: 28),
            Text(
              l10n.description,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(widget.ticket.description),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              initialValue: _currentStatus,
              decoration: InputDecoration(
                labelText: l10n.updateStatus,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: 'Open', child: Text(l10n.statusOpen)),
                DropdownMenuItem(
                  value: 'In Progress',
                  child: Text(l10n.statusInProgress),
                ),
                DropdownMenuItem(
                  value: 'Resolved',
                  child: Text(l10n.statusResolved),
                ),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _currentStatus = val);
              },
            ),
            const Spacer(),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  final updated = widget.ticket.copyWith(status: _currentStatus);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Status diperbarui menjadi $_currentStatus'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pop(context, updated);
                },
                child: Text(l10n.updateStatus),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SummarySettingsPage extends StatelessWidget {
  final List<Ticket> tickets;
  final Locale currentLocale;
  final ValueChanged<Locale> onChangeLocale;

  const SummarySettingsPage({
    super.key,
    required this.tickets,
    required this.currentLocale,
    required this.onChangeLocale,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final summary = calculateStatusSummary(tickets);

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.reportSummary} - ${AppConstants.nim}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(AppConstants.nama),
              subtitle: Text('NIM: ${AppConstants.nim} (Genap)'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.reportSummary,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: Text(l10n.statusOpen),
                  trailing: Text('${summary['Open']}'),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(l10n.statusInProgress),
                  trailing: Text('${summary['In Progress']}'),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(l10n.statusResolved),
                  trailing: Text('${summary['Resolved']}'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.language,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => onChangeLocale(const Locale('id')),
                  child: const Text('Indonesia (ID)'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => onChangeLocale(const Locale('en')),
                  child: const Text('English (EN)'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}