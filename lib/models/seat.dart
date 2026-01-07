enum SeatStatus {
  available,
  selected,
  booked,
}

enum SeatType {
  standard,
  vip,
}

class Seat {
  final String id; // Format: "A1", "B5", etc.
  final int row;
  final int column;
  final SeatType type;
  SeatStatus status;

  Seat({
    required this.id,
    required this.row,
    required this.column,
    this.type = SeatType.standard,
    this.status = SeatStatus.available,
  });

  String get rowLabel {
    // Convert row number to letter (0 -> A, 1 -> B, etc.)
    return String.fromCharCode(65 + row);
  }

  String get displayName => '$rowLabel${column + 1}';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'row': row,
      'column': column,
      'type': type.toString(),
      'status': status.toString(),
    };
  }

  factory Seat.fromJson(Map<String, dynamic> json) {
    return Seat(
      id: json['id'],
      row: json['row'],
      column: json['column'],
      type: SeatType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => SeatType.standard,
      ),
      status: SeatStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => SeatStatus.available,
      ),
    );
  }
}

class Booking {
  final String id;
  final int movieId;
  final String movieTitle;
  final String? moviePoster;
  final List<Seat> selectedSeats;
  final double totalPrice;
  final DateTime bookingDate;
  final String showTime;

  Booking({
    required this.id,
    required this.movieId,
    required this.movieTitle,
    this.moviePoster,
    required this.selectedSeats,
    required this.totalPrice,
    required this.bookingDate,
    required this.showTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'movieId': movieId,
      'movieTitle': movieTitle,
      'moviePoster': moviePoster,
      'selectedSeats': selectedSeats.map((s) => s.toJson()).toList(),
      'totalPrice': totalPrice,
      'bookingDate': bookingDate.toIso8601String(),
      'showTime': showTime,
    };
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      movieId: json['movieId'],
      movieTitle: json['movieTitle'],
      moviePoster: json['moviePoster'],
      selectedSeats:
          (json['selectedSeats'] as List).map((s) => Seat.fromJson(s)).toList(),
      totalPrice: json['totalPrice'],
      bookingDate: DateTime.parse(json['bookingDate']),
      showTime: json['showTime'],
    );
  }
}
