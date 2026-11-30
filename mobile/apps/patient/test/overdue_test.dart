import 'package:flutter_test/flutter_test.dart';
import 'package:nadorcare_patient/bookings/bookings_providers.dart';
import 'package:nc_core/nc_core.dart';

Booking _booking(BookingStatus status, {String time = '08:00'}) => Booking(
  id: 'B1',
  reference: 'NC-2026-000001',
  status: status,
  scheduledDate: DateTime(2026, 11, 24),
  scheduledTime: time,
  serviceName: 'Consultation',
  patientName: 'Patient Essai',
  price: const PriceQuote(base: 50000, surcharges: <PriceLine>[], total: 50000),
  canCancel: true,
);

void main() {
  final evening = DateTime(2026, 11, 24, 19, 12);

  test('un soin en attente dont l heure est passée est signalé', () {
    expect(bookingIsOverdue(_booking(BookingStatus.confirmed), evening), isTrue);
    expect(bookingIsOverdue(_booking(BookingStatus.pending), evening), isTrue);
    expect(bookingIsOverdue(_booking(BookingStatus.assigned), evening), isTrue);
  });

  test('un soin à venir, en cours ou terminé ne l est pas', () {
    expect(bookingIsOverdue(_booking(BookingStatus.confirmed, time: '20:00'), evening), isFalse);
    expect(bookingIsOverdue(_booking(BookingStatus.enRoute), evening), isFalse);
    expect(bookingIsOverdue(_booking(BookingStatus.inProgress), evening), isFalse);
    expect(bookingIsOverdue(_booking(BookingStatus.completed), evening), isFalse);
    expect(bookingIsOverdue(_booking(BookingStatus.cancelled), evening), isFalse);
  });
}
