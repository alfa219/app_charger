import 'package:sqflite/sqflite.dart';
import '../models/booking.dart';
import 'task_database.dart';

class BookingDatasource {
  final TaskDatabase _db = TaskDatabase.instance;

  // ─── Helper: Map → Booking ───────────────────────────────────────────────
  Booking _fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] as String,
      stationId: map['station_id'] as String,
      stationName: map['station_name'] as String,
      userId: map['user_id'] as String,
      userName: map['user_name'] as String,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['start_time'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['end_time'] as int),
      connectorType: map['connector_type'] as String,
      status: _statusFromString(map['status'] as String),
    );
  }

  // ─── Helper: Booking → Map ───────────────────────────────────────────────
  Map<String, dynamic> _toMap(Booking booking) {
    return {
      'id': booking.id,
      'station_id': booking.stationId,
      'station_name': booking.stationName,
      'user_id': booking.userId,
      'user_name': booking.userName,
      'start_time': booking.startTime.millisecondsSinceEpoch,
      'end_time': booking.endTime.millisecondsSinceEpoch,
      'connector_type': booking.connectorType,
      'status': booking.status.name,
    };
  }

  BookingStatus _statusFromString(String s) {
    return BookingStatus.values.firstWhere(
      (e) => e.name == s,
      orElse: () => BookingStatus.active,
    );
  }

  // ─── INSERT ──────────────────────────────────────────────────────────────
  Future<void> insertBooking(Booking booking) async {
    final db = await _db.database;
    await db.insert(
      'bookings',
      _toMap(booking),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ─── SELECT ALL ──────────────────────────────────────────────────────────
  Future<List<Booking>> getAllBookings() async {
    final db = await _db.database;
    final maps = await db.query(
      'bookings',
      orderBy: 'start_time DESC',
    );
    return maps.map(_fromMap).toList();
  }

  // ─── SELECT BY ID ────────────────────────────────────────────────────────
  Future<Booking?> getBookingById(String id) async {
    final db = await _db.database;
    final maps = await db.query(
      'bookings',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return _fromMap(maps.first);
  }

  // ─── UPDATE ──────────────────────────────────────────────────────────────
  Future<int> updateBooking(Booking booking) async {
    final db = await _db.database;
    return await db.update(
      'bookings',
      _toMap(booking),
      where: 'id = ?',
      whereArgs: [booking.id],
    );
  }

  // ─── DELETE ──────────────────────────────────────────────────────────────
  Future<int> deleteBooking(String id) async {
    final db = await _db.database;
    return await db.delete(
      'bookings',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
