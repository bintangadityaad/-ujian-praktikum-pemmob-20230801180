import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/ticket.dart';

class StorageService {
  Future<File> get _localFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/tickets.json');
  }

  Future<List<Ticket>> loadTickets() async {
    try {
      final file = await _localFile;
      if (!await file.exists()) return [];
      final contents = await file.readAsString();
      if (contents.trim().isEmpty) return [];
      final List<dynamic> jsonList = json.decode(contents);
      return jsonList
          .map((item) => Ticket.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTickets(List<Ticket> tickets) async {
    final file = await _localFile;
    final jsonString = json.encode(tickets.map((t) => t.toJson()).toList());
    await file.writeAsString(jsonString);
  }
}