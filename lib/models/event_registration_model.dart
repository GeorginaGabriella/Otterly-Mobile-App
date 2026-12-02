class EventRegistrationModel {
  final String id;
  final String eventId;
  final String eventTitle;
  final String eventDate;
  final String eventTime;
  final String eventLocation;
  final String userId;
  final String userName;
  final String userEmail;
  final String qrCode;
  final DateTime registeredAt;
  final bool isCheckedIn;
  final DateTime? checkedInAt;

  const EventRegistrationModel({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.eventDate,
    required this.eventTime,
    required this.eventLocation,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.qrCode,
    required this.registeredAt,
    this.isCheckedIn = false,
    this.checkedInAt,
  });

  EventRegistrationModel copyWith({
    bool? isCheckedIn,
    DateTime? checkedInAt,
  }) {
    return EventRegistrationModel(
      id: id,
      eventId: eventId,
      eventTitle: eventTitle,
      eventDate: eventDate,
      eventTime: eventTime,
      eventLocation: eventLocation,
      userId: userId,
      userName: userName,
      userEmail: userEmail,
      qrCode: qrCode,
      registeredAt: registeredAt,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
      checkedInAt: checkedInAt ?? this.checkedInAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'eventDate': eventDate,
      'eventTime': eventTime,
      'eventLocation': eventLocation,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'qrCode': qrCode,
      'registeredAt': registeredAt.toIso8601String(),
      'isCheckedIn': isCheckedIn,
      'checkedInAt': checkedInAt?.toIso8601String(),
    };
  }

  factory EventRegistrationModel.fromJson(Map<String, dynamic> json) {
    return EventRegistrationModel(
      id: json['id'],
      eventId: json['eventId'],
      eventTitle: json['eventTitle'],
      eventDate: json['eventDate'],
      eventTime: json['eventTime'],
      eventLocation: json['eventLocation'],
      userId: json['userId'],
      userName: json['userName'],
      userEmail: json['userEmail'],
      qrCode: json['qrCode'],
      registeredAt: DateTime.parse(json['registeredAt']),
      isCheckedIn: json['isCheckedIn'] ?? false,
      checkedInAt: json['checkedInAt'] != null
          ? DateTime.parse(json['checkedInAt'])
          : null,
    );
  }
}
