import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/seat.dart';
import '../models/movie.dart';
import '../utils/constants.dart';

class BookingViewModel extends ChangeNotifier {
  List<List<Seat>> _seatMatrix = [];
  List<Seat> _selectedSeats = [];
  Movie? _selectedMovie;
  String _selectedShowTime = '';

  // Getters
  List<List<Seat>> get seatMatrix => _seatMatrix;
  List<Seat> get selectedSeats => _selectedSeats;
  Movie? get selectedMovie => _selectedMovie;
  String get selectedShowTime => _selectedShowTime;

  int get selectedSeatsCount => _selectedSeats.length;

  double get totalPrice {
    return _selectedSeats.fold(0.0, (sum, seat) {
      return sum +
          (seat.type == SeatType.vip
              ? AppConstants.vipSeatPrice
              : AppConstants.standardSeatPrice);
    });
  }

  // Initialize seat matrix
  void initializeSeats(Movie movie, String showTime) {
    _selectedMovie = movie;
    _selectedShowTime = showTime;
    _selectedSeats.clear();
    _seatMatrix.clear();

    // Create seat matrix
    for (int row = 0; row < AppConstants.theaterRows; row++) {
      List<Seat> rowSeats = [];
      for (int col = 0; col < AppConstants.theaterColumns; col++) {
        final seatId = '${String.fromCharCode(65 + row)}${col + 1}';

        // First 2 rows are VIP
        final seatType = row < 2 ? SeatType.vip : SeatType.standard;

        // Randomly mark some seats as booked (simulation)
        final isBooked = Random().nextDouble() < 0.3; // 30% chance

        rowSeats.add(Seat(
          id: seatId,
          row: row,
          column: col,
          type: seatType,
          status: isBooked ? SeatStatus.booked : SeatStatus.available,
        ));
      }
      _seatMatrix.add(rowSeats);
    }

    notifyListeners();
  }

  // Toggle seat selection
  void toggleSeat(Seat seat) {
    if (seat.status == SeatStatus.booked) {
      return; // Cannot select booked seats
    }

    if (seat.status == SeatStatus.selected) {
      // Deselect
      seat.status = SeatStatus.available;
      _selectedSeats.removeWhere((s) => s.id == seat.id);
    } else {
      // Select
      if (_selectedSeats.length >= AppConstants.maxSeatsPerBooking) {
        // Max seats reached
        debugPrint('Maximum ${AppConstants.maxSeatsPerBooking} seats allowed');
        return;
      }
      seat.status = SeatStatus.selected;
      _selectedSeats.add(seat);
    }

    notifyListeners();
  }

  // Clear all selections
  void clearSelection() {
    for (var row in _seatMatrix) {
      for (var seat in row) {
        if (seat.status == SeatStatus.selected) {
          seat.status = SeatStatus.available;
        }
      }
    }
    _selectedSeats.clear();
    notifyListeners();
  }

  // Confirm booking
  Future<bool> confirmBooking() async {
    if (_selectedSeats.isEmpty || _selectedMovie == null) {
      return false;
    }

    try {
      final booking = Booking(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        movieId: _selectedMovie!.id,
        movieTitle: _selectedMovie!.title,
        moviePoster: _selectedMovie!.posterPath,
        selectedSeats: List.from(_selectedSeats),
        totalPrice: totalPrice,
        bookingDate: DateTime.now(),
        showTime: _selectedShowTime,
      );

      // Save to local storage
      await _saveBooking(booking);

      // Mark selected seats as booked
      for (var seat in _selectedSeats) {
        seat.status = SeatStatus.booked;
      }
      _selectedSeats.clear();

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error confirming booking: $e');
      return false;
    }
  }

  // Save booking to SharedPreferences
  Future<void> _saveBooking(Booking booking) async {
    final prefs = await SharedPreferences.getInstance();

    // Get existing bookings
    final bookingsJson = prefs.getString(AppConstants.bookingHistoryKey);
    List<dynamic> bookings = [];

    if (bookingsJson != null) {
      bookings = jsonDecode(bookingsJson);
    }

    // Add new booking
    bookings.add(booking.toJson());

    // Save back
    await prefs.setString(
      AppConstants.bookingHistoryKey,
      jsonEncode(bookings),
    );
  }

  // Get booking history
  Future<List<Booking>> getBookingHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bookingsJson = prefs.getString(AppConstants.bookingHistoryKey);

      if (bookingsJson == null) return [];

      final bookingsList = jsonDecode(bookingsJson) as List;
      return bookingsList
          .map((json) => Booking.fromJson(json))
          .toList()
          .reversed
          .toList();
    } catch (e) {
      debugPrint('Error loading booking history: $e');
      return [];
    }
  }

  // Get seats by row label (for display)
  String getSelectedSeatsString() {
    if (_selectedSeats.isEmpty) return 'No seats selected';

    _selectedSeats.sort((a, b) {
      if (a.row == b.row) return a.column.compareTo(b.column);
      return a.row.compareTo(b.row);
    });

    return _selectedSeats.map((s) => s.displayName).join(', ');
  }
}
