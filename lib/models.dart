class BusTrip {
  const BusTrip({
    required this.operatorName,
    required this.from,
    required this.to,
    required this.departure,
    required this.arrival,
    required this.duration,
    required this.price,
    required this.rating,
    required this.busType,
    required this.plateNumber,
    this.id,
  });

  final int? id;
  final String operatorName;
  final String from;
  final String to;
  final String departure;
  final String arrival;
  final String duration;
  final int price;
  final double rating;
  final String busType;
  final String plateNumber;

  factory BusTrip.fromMap(Map<String, dynamic> row) => BusTrip(
        id: row['id'] as int,
        operatorName: row['operator_name'] as String,
        from: row['origin'] as String,
        to: row['destination'] as String,
        departure: row['departure_time'] as String,
        arrival: row['arrival_time'] as String,
        duration: row['duration'] as String,
        price: row['price_kes'] as int,
        rating: (row['rating'] as num).toDouble(),
        busType: row['bus_type'] as String,
        plateNumber: row['plate_number'] as String,
      );
}

class BusBooking {
  const BusBooking({
    required this.trip,
    required this.travelDate,
    required this.seats,
    required this.phoneNumber,
    required this.reference,
    this.id,
    this.amountKes,
    this.status = 'demo',
  });

  final String? id;
  final BusTrip trip;
  final DateTime travelDate;
  final List<String> seats;
  final String phoneNumber;
  final String reference;
  final int? amountKes;
  final String status;

  int get totalKes => amountKes ?? trip.price * seats.length;
}
