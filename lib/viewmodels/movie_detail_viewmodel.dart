import 'package:flutter/foundation.dart';
import '../models/movie.dart';
import '../models/cast.dart';
import '../services/movie_service.dart';

class MovieDetailViewModel extends ChangeNotifier {
  final MovieService _movieService = MovieService();

  MovieDetail? _movieDetail;
  List<Cast> _cast = [];

  bool _isLoadingDetail = false;
  bool _isLoadingCast = false;
  String? _errorMessage;

  // Getters
  MovieDetail? get movieDetail => _movieDetail;
  List<Cast> get cast => _cast;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isLoadingCast => _isLoadingCast;
  String? get errorMessage => _errorMessage;

  // Load movie detail and cast in parallel
  Future<void> loadMovieData(int movieId) async {
    _isLoadingDetail = true;
    _isLoadingCast = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Fetch detail and cast in parallel
      final results = await Future.wait([
        _movieService.getMovieDetail(movieId),
        _movieService.getMovieCast(movieId),
      ]);

      _movieDetail = results[0] as MovieDetail;
      _cast = results[1] as List<Cast>;

      _isLoadingDetail = false;
      _isLoadingCast = false;
      notifyListeners();
    } catch (e) {
      _isLoadingDetail = false;
      _isLoadingCast = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Lazy load cast only (if needed separately)
  Future<void> loadCast(int movieId) async {
    if (_cast.isNotEmpty) return; // Already loaded

    _isLoadingCast = true;
    notifyListeners();

    try {
      _cast = await _movieService.getMovieCast(movieId);
      _isLoadingCast = false;
      notifyListeners();
    } catch (e) {
      _isLoadingCast = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Format runtime to hours and minutes
  String getFormattedRuntime() {
    if (_movieDetail == null || _movieDetail!.runtime == 0) {
      return 'N/A';
    }

    final hours = _movieDetail!.runtime ~/ 60;
    final minutes = _movieDetail!.runtime % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  // Get genres as comma-separated string
  String getGenresString() {
    if (_movieDetail == null || _movieDetail!.genres.isEmpty) {
      return 'N/A';
    }
    return _movieDetail!.genres.map((g) => g.name).join(', ');
  }

  // Clear data when leaving screen
  void clearData() {
    _movieDetail = null;
    _cast = [];
    _errorMessage = null;
  }
}
