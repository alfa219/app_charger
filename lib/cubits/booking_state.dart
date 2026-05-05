part of 'booking_cubit.dart';

abstract class BookingState {
  const BookingState();
}

class BookingInitial extends BookingState {
  const BookingInitial();
}

class BookingLoading extends BookingState {
  const BookingLoading();
}

class BookingLoaded extends BookingState {
  final List<Booking> bookings;
  const BookingLoaded(this.bookings);
}

class BookingError extends BookingState {
  final String message;
  const BookingError(this.message);
}
