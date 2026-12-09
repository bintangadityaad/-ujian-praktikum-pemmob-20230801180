class Ticket {
  final int id;
  final String title;
  final String description;
  final String category;
  final String status;
  final double latitude;
  final double longitude;

  const Ticket({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.latitude,
    required this.longitude,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      title: json['title']?.toString() ?? '',
      description:
      json['description']?.toString() ?? json['body']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Hardware',
      status: json['status']?.toString() ?? 'Open',
      latitude: (json['latitude'] as num?)?.toDouble() ?? -6.1859,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 106.7803,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  Ticket copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    String? status,
    double? latitude,
    double? longitude,
  }) {
    return Ticket(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

Map<String, int> calculateStatusSummary(List<Ticket> tickets) {
  int openCount = 0;
  int inProgressCount = 0;
  int resolvedCount = 0;

  for (final ticket in tickets) {
    if (ticket.status == 'Open') {
      openCount++;
    } else if (ticket.status == 'In Progress') {
      inProgressCount++;
    } else if (ticket.status == 'Resolved') {
      resolvedCount++;
    }
  }

  return {
    'Open': openCount,
    'In Progress': inProgressCount,
    'Resolved': resolvedCount,
  };
}