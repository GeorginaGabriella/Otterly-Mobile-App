class LostFoundModel {
  final String id;
  final String title;
  final String description;
  final String type;
  final String category;
  final String location;
  final String date;
  final String imagePath;
  final String ownerId;
  final String ownerName;
  final String ownerEmail;
  final String contact;
  final String status;
  final DateTime createdAt;

  const LostFoundModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.category,
    required this.location,
    required this.date,
    required this.imagePath,
    required this.ownerId,
    required this.ownerName,
    required this.ownerEmail,
    required this.contact,
    this.status = 'Active',
    required this.createdAt,
  });

  LostFoundModel copyWith({
    String? title,
    String? description,
    String? type,
    String? category,
    String? location,
    String? date,
    String? imagePath,
    String? contact,
    String? status,
  }) {
    return LostFoundModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      category: category ?? this.category,
      location: location ?? this.location,
      date: date ?? this.date,
      imagePath: imagePath ?? this.imagePath,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerEmail: ownerEmail,
      contact: contact ?? this.contact,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type,
      'category': category,
      'location': location,
      'date': date,
      'imagePath': imagePath,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerEmail': ownerEmail,
      'contact': contact,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory LostFoundModel.fromJson(Map<String, dynamic> json) {
    return LostFoundModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? 'Lost',
      category: json['category'] ?? 'Other',
      location: json['location'] ?? '',
      date: json['date'] ?? '',
      imagePath: json['imagePath'] ?? '',
      ownerId: json['ownerId'] ?? '',
      ownerName: json['ownerName'] ?? '',
      ownerEmail: json['ownerEmail'] ?? '',
      contact: json['contact'] ?? '',
      status: json['status'] ?? 'Active',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
