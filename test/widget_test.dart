import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/constants/app_constants.dart';
import '../lib/l10n/app_localizations.dart';
import '../lib/main.dart';
import '../lib/models/ticket.dart';

void main() {
  test('Ticket.fromJson mengonversi JSON menjadi objek Ticket dengan benar', () {
    final json = {
      'id': 1,
      'title': '${AppConstants.nim} - Proyektor Mati',
      'body': 'Proyektor di Lab 3 tidak menyala',
      'category': 'Hardware',
      'status': 'Open',
      'latitude': -6.1859,
      'longitude': 106.7803,
    };

    final ticket = Ticket.fromJson(json);

    expect(ticket.id, 1);
    expect(ticket.title, '${AppConstants.nim} - Proyektor Mati');
    expect(ticket.description, 'Proyektor di Lab 3 tidak menyala');
    expect(ticket.category, 'Hardware');
    expect(ticket.status, 'Open');
    expect(ticket.latitude, -6.1859);
    expect(ticket.longitude, 106.7803);
  });

  test('calculateStatusSummary menghitung jumlah Open, In Progress, Resolved', () {
    const tickets = [
      Ticket(
        id: 1,
        title: 'T1',
        description: 'D1',
        category: 'Hardware',
        status: 'Open',
        latitude: 0,
        longitude: 0,
      ),
      Ticket(
        id: 2,
        title: 'T2',
        description: 'D2',
        category: 'Software',
        status: 'In Progress',
        latitude: 0,
        longitude: 0,
      ),
      Ticket(
        id: 3,
        title: 'T3',
        description: 'D3',
        category: 'Network',
        status: 'Resolved',
        latitude: 0,
        longitude: 0,
      ),
      Ticket(
        id: 4,
        title: 'T4',
        description: 'D4',
        category: 'Hardware',
        status: 'Open',
        latitude: 0,
        longitude: 0,
      ),
    ];

    final summary = calculateStatusSummary(tickets);

    expect(summary['Open'], 2);
    expect(summary['In Progress'], 1);
    expect(summary['Resolved'], 1);
  });

  testWidgets('HomePage menampilkan judul AppBar dengan NIM dan badge status',
          (WidgetTester tester) async {
        const sampleTickets = [
          Ticket(
            id: 1,
            title: 'Monitor Rusak',
            description: 'Layar berkedip',
            category: 'Hardware',
            status: 'Open',
            latitude: -6.1859,
            longitude: 106.7803,
          ),
          Ticket(
            id: 2,
            title: 'Aplikasi Error',
            description: 'Gagal login',
            category: 'Software',
            status: 'In Progress',
            latitude: -6.1859,
            longitude: 106.7803,
          ),
          Ticket(
            id: 3,
            title: 'WiFi Putus',
            description: 'Tidak ada koneksi',
            category: 'Network',
            status: 'Resolved',
            latitude: -6.1859,
            longitude: 106.7803,
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HomePage(
              isDarkMode: false,
              onToggleTheme: () {},
              currentLocale: const Locale('id'),
              onChangeLocale: (_) {},
              initialTickets: sampleTickets,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining(AppConstants.nim), findsOneWidget);
        expect(find.text('Open'), findsOneWidget);
        expect(find.text('In Progress'), findsOneWidget);
        expect(find.text('Resolved'), findsOneWidget);
      });
}