class Booking {
  final String id;
  final String stationId;
  final String stationName;
  final String userId;
  final String userName;
  final DateTime startTime;
  final DateTime endTime;
  final String connectorType;
  final BookingStatus status;

  const Booking({
    required this.id,
    required this.stationId,
    required this.stationName,
    required this.userId,
    required this.userName,
    required this.startTime,
    required this.endTime,
    required this.connectorType,
    this.status = BookingStatus.active,
  });

  Booking copyWith({
    String? stationName,
    DateTime? startTime,
    DateTime? endTime,
    String? connectorType,
    BookingStatus? status,
  }) {
    return Booking(
      id: id,
      stationId: stationId,
      stationName: stationName ?? this.stationName,
      userId: userId,
      userName: userName,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      connectorType: connectorType ?? this.connectorType,
      status: status ?? this.status,
    );
  }

  // Serialisasi ke Map untuk SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'station_id': stationId,
      'station_name': stationName,
      'user_id': userId,
      'user_name': userName,
      'start_time': startTime.millisecondsSinceEpoch,
      'end_time': endTime.millisecondsSinceEpoch,
      'connector_type': connectorType,
      'status': status.name,
    };
  }

  // Deserialisasi dari Map SQLite
  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] as String,
      stationId: map['station_id'] as String,
      stationName: map['station_name'] as String,
      userId: map['user_id'] as String,
      userName: map['user_name'] as String,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['start_time'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['end_time'] as int),
      connectorType: map['connector_type'] as String,
      status: BookingStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => BookingStatus.active,
      ),
    );
  }

  @override
  String toString() =>
      'Booking(id: $id, station: $stationName, status: ${status.name})';
}

enum BookingStatus { active, completed, cancelled }
