import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/booking.dart';
import '../database/booking_datasource.dart';

part 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final BookingDatasource _datasource = BookingDatasource();

  BookingCubit() : super(const BookingInitial());

  // ─── LOAD (READ) ─────────────────────────────────────────────────────────
  Future<void> loadBookings() async {
    emit(const BookingLoading());
    try {
      final bookings = await _datasource.getAllBookings();
      emit(BookingLoaded(List.unmodifiable(bookings)));
    } catch (e) {
      emit(BookingError('Gagal memuat: ${e.toString()}'));
    }
  }

  // ─── CREATE ──────────────────────────────────────────────────────────────
  Future<void> addBooking(Booking booking) async {
    try {
      await _datasource.insertBooking(booking);
      await loadBookings(); // refresh dari DB
    } catch (e) {
      emit(BookingError('Gagal menambah: ${e.toString()}'));
    }
  }

  // ─── UPDATE ──────────────────────────────────────────────────────────────
  Future<void> updateBooking(Booking updated) async {
    try {
      final rows = await _datasource.updateBooking(updated);
      if (rows == 0) {
        emit(const BookingError('Booking tidak ditemukan.'));
        return;
      }
      await loadBookings(); // refresh dari DB
    } catch (e) {
      emit(BookingError('Gagal mengubah: ${e.toString()}'));
    }
  }

  // ─── DELETE ──────────────────────────────────────────────────────────────
  Future<void> deleteBooking(String id) async {
    try {
      await _datasource.deleteBooking(id);
      await loadBookings(); // refresh dari DB
    } catch (e) {
      emit(BookingError('Gagal menghapus: ${e.toString()}'));
    }
  }
}
