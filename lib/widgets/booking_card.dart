import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/seat.dart';
import '../utils/constants.dart';
import '../utils/app_theme.dart';

class BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;

  const BookingCard({
    super.key,
    required this.booking,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Movie Poster
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: AppConstants.getPosterUrl(booking.moviePoster),
                  width: 80,
                  height: 120,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: AppTheme.cardBackground,
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppTheme.cardBackground,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.movie, color: Colors.white38),
                        SizedBox(height: 4),
                        Text(
                          'No Image',
                          style: TextStyle(
                            color: Colors.white38,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Booking Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Movie Title
                    Text(
                      booking.movieTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // Date & Time
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: Colors.white60,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatDate(booking.bookingDate),
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.white60,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          booking.showTime,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Seats
                    Row(
                      children: [
                        const Icon(
                          Icons.event_seat,
                          size: 14,
                          color: Colors.white60,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _getSeatsString(),
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Price and Status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Price
                        Text(
                          '${booking.totalPrice.toStringAsFixed(0)} VND',
                          style: const TextStyle(
                            color: AppTheme.primaryRed,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor().withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getStatusIcon(),
                                size: 12,
                                color: _getStatusColor(),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _getStatusText(),
                                style: TextStyle(
                                  color: _getStatusColor(),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Arrow Icon
              const Icon(
                Icons.chevron_right,
                color: Colors.white30,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == -1) {
      return 'Yesterday';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else {
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    }
  }

  String _getSeatsString() {
    if (booking.selectedSeats.isEmpty) return 'No seats';

    final sortedSeats = List<Seat>.from(booking.selectedSeats)
      ..sort((a, b) {
        if (a.row == b.row) return a.column.compareTo(b.column);
        return a.row.compareTo(b.row);
      });

    if (sortedSeats.length <= 3) {
      return sortedSeats.map((s) => s.displayName).join(', ');
    } else {
      final first = sortedSeats.take(2).map((s) => s.displayName).join(', ');
      return '$first +${sortedSeats.length - 2} more';
    }
  }

  Color _getStatusColor() {
    final showDateTime = DateTime(
      booking.bookingDate.year,
      booking.bookingDate.month,
      booking.bookingDate.day,
      int.parse(booking.showTime.split(':')[0]),
      int.parse(booking.showTime.split(':')[1]),
    );

    if (showDateTime.isBefore(DateTime.now())) {
      return Colors.grey; // Completed
    } else if (showDateTime.difference(DateTime.now()).inHours < 2) {
      return Colors.orange; // Upcoming Soon
    } else {
      return Colors.green; // Confirmed
    }
  }

  IconData _getStatusIcon() {
    final showDateTime = DateTime(
      booking.bookingDate.year,
      booking.bookingDate.month,
      booking.bookingDate.day,
      int.parse(booking.showTime.split(':')[0]),
      int.parse(booking.showTime.split(':')[1]),
    );

    if (showDateTime.isBefore(DateTime.now())) {
      return Icons.check_circle;
    } else if (showDateTime.difference(DateTime.now()).inHours < 2) {
      return Icons.schedule;
    } else {
      return Icons.verified;
    }
  }

  String _getStatusText() {
    final showDateTime = DateTime(
      booking.bookingDate.year,
      booking.bookingDate.month,
      booking.bookingDate.day,
      int.parse(booking.showTime.split(':')[0]),
      int.parse(booking.showTime.split(':')[1]),
    );

    if (showDateTime.isBefore(DateTime.now())) {
      return 'COMPLETED';
    } else if (showDateTime.difference(DateTime.now()).inHours < 2) {
      return 'SOON';
    } else {
      return 'CONFIRMED';
    }
  }
}
