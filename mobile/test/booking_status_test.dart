import 'package:flutter_test/flutter_test.dart';
import 'package:turkey_traveler_app/features/bookings/domain/booking_status.dart';

void main() {
  test('pending bookings can confirm or cancel', () {
    expect(canTransitionBooking(BookingStatus.pending, BookingStatus.confirmed), isTrue);
    expect(canTransitionBooking(BookingStatus.pending, BookingStatus.cancelled), isTrue);
  });
  test('cancelled bookings cannot transition', () {
    expect(canTransitionBooking(BookingStatus.cancelled, BookingStatus.confirmed), isFalse);
    expect(canTransitionBooking(BookingStatus.cancelled, BookingStatus.pending), isFalse);
  });
}
