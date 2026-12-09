import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../models/ticket.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  Future<List<Ticket>> fetchInitialTickets() async {
    final response = await http.get(Uri.parse('$baseUrl/posts?_limit=5'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      const categories = ['Hardware', 'Software', 'Network'];
      return List.generate(data.length, (index) {
        final item = Map<String, dynamic>.from(data[index]);
        item['category'] = categories[index % categories.length];
        item['status'] = 'Open';
        item['latitude'] = AppConstants.campusLat;
        item['longitude'] = AppConstants.campusLng;
        return Ticket.fromJson(item);
      });
    } else {
      throw Exception('Gagal mengambil data awal (${response.statusCode})');
    }
  }

  Future<Ticket> createTicket(Ticket ticket) async {
    final titleWithNim = ticket.title.contains(AppConstants.nim)
        ? ticket.title
        : '${AppConstants.nim} - ${ticket.title}';

    final response = await http.post(
      Uri.parse('$baseUrl/posts'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: json.encode({
        'title': titleWithNim,
        'body': ticket.description,
        'category': ticket.category,
        'status': ticket.status,
        'latitude': ticket.latitude,
        'longitude': ticket.longitude,
        'userId': 1,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return Ticket(
        id: data['id'] is int
            ? data['id']
            : DateTime.now().millisecondsSinceEpoch,
        title: titleWithNim,
        description: ticket.description,
        category: ticket.category,
        status: 'Open',
        latitude: ticket.latitude,
        longitude: ticket.longitude,
      );
    } else {
      throw Exception('Gagal membuat tiket (${response.statusCode})');
    }
  }

  Future<bool> deleteTicket(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/posts/$id'));
    return response.statusCode == 200 || response.statusCode == 204;
  }
}