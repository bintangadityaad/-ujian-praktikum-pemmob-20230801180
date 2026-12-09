// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'IT Support Tickets';

  @override
  String get createReport => 'Buat Laporan';

  @override
  String get delete => 'Hapus';

  @override
  String get issueTitle => 'Judul Kendala';

  @override
  String get description => 'Deskripsi';

  @override
  String get category => 'Kategori';

  @override
  String get hardware => 'Hardware';

  @override
  String get software => 'Software';

  @override
  String get network => 'Network';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusResolved => 'Resolved';

  @override
  String get reportSummary => 'Ringkasan Laporan';

  @override
  String get location => 'Lokasi';

  @override
  String get darkMode => 'Mode Gelap';

  @override
  String get getLocation => 'Ambil Koordinat Lokasi';

  @override
  String get saveReport => 'Kirim Laporan';

  @override
  String get language => 'Bahasa';

  @override
  String get profile => 'Profil Pelapor';

  @override
  String get enterApp => 'Masuk ke Layanan IT Support';

  @override
  String get noTickets => 'Belum ada tiket laporan';

  @override
  String get ticketDetail => 'Detail Tiket';

  @override
  String get updateStatus => 'Ubah Status';
}
