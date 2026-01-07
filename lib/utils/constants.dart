class AppConstants {
  // API Configuration
  static const String tmdbApiKey =
      '0debc675eadbb86407d0682b296ffe3c'; // Replace with your key
  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p';

  // Image Sizes
  static const String posterSize = 'w500';
  static const String backdropSize = 'w780';
  static const String profileSize = 'w185';

  // Endpoints
  static const String nowPlayingEndpoint = '/movie/now_playing';
  static const String upcomingEndpoint = '/movie/upcoming';
  static const String topRatedEndpoint = '/movie/top_rated';
  static const String movieDetailEndpoint = '/movie';
  static const String creditsEndpoint = '/credits';

  // Seat Pricing
  static const double standardSeatPrice = 100000; // 100k VND
  static const double vipSeatPrice = 150000; // 150k VND

  // Booking Configuration
  static const int maxSeatsPerBooking = 10;
  static const int theaterRows = 8;
  static const int theaterColumns = 10;

  // Local Storage Keys
  static const String bookingHistoryKey = 'booking_history';

  // Helper Methods
  static String getImageUrl(String path, {String size = 'w500'}) {
    return '$tmdbImageBaseUrl/$size$path';
  }

  static String getPosterUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    return getImageUrl(path, size: posterSize);
  }

  static String getBackdropUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    return getImageUrl(path, size: backdropSize);
  }

  static String getProfileUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    return getImageUrl(path, size: profileSize);
  }
}
