import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/seat.dart';
import '../viewmodels/booking_viewmodel.dart';
import '../utils/app_theme.dart';

class SeatGrid extends StatelessWidget {
  final List<List<Seat>> seatMatrix;

  const SeatGrid({super.key, required this.seatMatrix});

  @override
  Widget build(BuildContext context) {
    if (seatMatrix.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Calculate total width required for the grid to avoid horizontal overflow.
    // seat width + horizontal margin (Container width 28 + margin 4) per column + labels
    final int columns = seatMatrix.first.length;
    final double seatSlotWidth = 28 + 4; // width + horizontal margin
    final double totalWidth = 30 + (columns * seatSlotWidth) + 30;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: totalWidth,
        child: Column(
          children: [
            // Row labels and seats
            ...seatMatrix.asMap().entries.map((entry) {
              final rowIndex = entry.key;
              final rowSeats = entry.value;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Row label
                    SizedBox(
                      width: 30,
                      child: Text(
                        String.fromCharCode(65 + rowIndex),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // Seats
                    ...rowSeats.map((seat) => _SeatWidget(seat: seat)),

                    // Row label (right side)
                    SizedBox(
                      width: 30,
                      child: Text(
                        String.fromCharCode(65 + rowIndex),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

            // Column numbers
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 30),
                  ...List.generate(
                    columns,
                    (index) => SizedBox(
                      width: 32,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatWidget extends StatelessWidget {
  final Seat seat;

  const _SeatWidget({required this.seat});

  Color _getSeatColor() {
    switch (seat.status) {
      case SeatStatus.available:
        return seat.type == SeatType.vip
            ? AppTheme.seatVIP
            : AppTheme.seatAvailable;
      case SeatStatus.selected:
        return AppTheme.seatSelected;
      case SeatStatus.booked:
        return AppTheme.seatBooked;
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<BookingViewModel>();

    return GestureDetector(
      onTap: () => viewModel.toggleSeat(seat),
      child: Container(
        width: 28,
        height: 28,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: _getSeatColor(),
          borderRadius: BorderRadius.circular(6),
          boxShadow: seat.status == SeatStatus.selected
              ? [
                  BoxShadow(
                    color: AppTheme.seatSelected.withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: seat.status == SeatStatus.booked
            ? const Icon(
                Icons.close,
                size: 16,
                color: Colors.white,
              )
            : seat.status == SeatStatus.selected
                ? const Icon(
                    Icons.check,
                    size: 16,
                    color: Colors.white,
                  )
                : null,
      ),
    );
  }
}
