import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

class SupabaseService {
  SupabaseService(this.client);

  final SupabaseClient client;

  Future<List<BusTrip>> findTrips(String from, String to) async {
    final rows = await client
        .from('trips')
        .select()
        .eq('origin', from)
        .eq('destination', to)
        .order('departure_time');
    return rows.map(BusTrip.fromMap).toList(growable: false);
  }

  Future<List<String>> locations() async {
    final rows = await client.from('trips').select('origin,destination');
    final locations = <String>{};
    for (final row in rows) {
      locations
        ..add(row['origin'] as String)
        ..add(row['destination'] as String);
    }
    return locations.toList()..sort();
  }

  Future<Set<String>> takenSeats(int tripId, DateTime travelDate) async {
    final seats = await client.rpc(
      'get_taken_seats',
      params: {
        'p_trip_id': tripId,
        'p_travel_date': _dateOnly(travelDate),
      },
    );
    return (seats as List<dynamic>).cast<String>().toSet();
  }

  Future<List<BusBooking>> bookings() async {
    final rows = await client
        .from('bookings')
        .select('*, trips(*)')
        .order('created_at', ascending: false);
    return rows.map((row) {
      final trip = Map<String, dynamic>.from(row['trips'] as Map);
      return BusBooking(
        id: row['id'] as String,
        trip: BusTrip.fromMap(trip),
        travelDate: DateTime.parse(row['travel_date'] as String),
        seats: List<String>.from(row['seats'] as List),
        phoneNumber: row['phone_number'] as String,
        reference: row['reference'] as String,
        amountKes: row['amount_kes'] as int,
        status: row['status'] as String,
      );
    }).toList(growable: false);
  }

  Future<PaymentRequest> startPayment({
    required int tripId,
    required DateTime travelDate,
    required List<String> seats,
    required String phoneNumber,
  }) async {
    final response = await client.functions.invoke(
      'start-mpesa-payment',
      body: {
        'trip_id': tripId,
        'travel_date': _dateOnly(travelDate),
        'seats': seats,
        'phone_number': phoneNumber,
      },
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    return PaymentRequest(
      bookingId: data['booking_id'] as String,
      reference: data['reference'] as String,
      amountKes: data['amount_kes'] as int,
      customerMessage: data['customer_message'] as String? ?? '',
    );
  }

  Future<String> paymentStatus(String bookingId) async {
    final row = await client
        .from('bookings')
        .select('status')
        .eq('id', bookingId)
        .single();
    return row['status'] as String;
  }

  static String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

class PaymentRequest {
  const PaymentRequest({
    required this.bookingId,
    required this.reference,
    required this.amountKes,
    required this.customerMessage,
  });

  final String bookingId;
  final String reference;
  final int amountKes;
  final String customerMessage;
}
