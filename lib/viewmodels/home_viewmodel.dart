import 'package:flutter/foundation.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';

class HomeViewModel extends ChangeNotifier {
  final MovieService _movieService = MovieService();

  List<Movie> _nowPlayingMovies = [];
  List<Movie> _upcomingMovies = [];
  List<Movie> _topRatedMovies = [];

  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Movie> get nowPlayingMovies => _nowPlayingMovies;
  List<Movie> get upcomingMovies => _upcomingMovies;
  List<Movie> get topRatedMovies => _topRatedMovies;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all home movies in parallel
  Future<void> loadHomeMovies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final movies = await _movieService.getHomeMovies();

      _nowPlayingMovies = movies['nowPlaying'] ?? [];
      _upcomingMovies = movies['upcoming'] ?? [];
      _topRatedMovies = movies['topRated'] ?? [];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Refresh data (for pull-to-refresh)
  Future<void> refresh() async {
    await loadHomeMovies();
  }

  // Load more movies for a specific category (pagination)
  Future<void> loadMoreNowPlaying(int page) async {
    try {
      final movies = await _movieService.getNowPlaying(page: page);
      _nowPlayingMovies.addAll(movies);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading more now playing: $e');
    }
  }

  Future<void> loadMoreUpcoming(int page) async {
    try {
      final movies = await _movieService.getUpcoming(page: page);
      _upcomingMovies.addAll(movies);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading more upcoming: $e');
    }
  }

  Future<void> loadMoreTopRated(int page) async {
    try {
      final movies = await _movieService.getTopRated(page: page);
      _topRatedMovies.addAll(movies);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading more top rated: $e');
    }
  }
}
