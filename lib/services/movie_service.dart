import 'package:dio/dio.dart';
import '../models/movie.dart';
import '../models/cast.dart';
import '../utils/constants.dart';
import 'dio_client.dart';

class MovieService {
  final DioClient _dioClient = DioClient();

  // Fetch movies for different categories
  Future<List<Movie>> getNowPlaying({int page = 1}) async {
    return _fetchMovies(AppConstants.nowPlayingEndpoint, page);
  }

  Future<List<Movie>> getUpcoming({int page = 1}) async {
    return _fetchMovies(AppConstants.upcomingEndpoint, page);
  }

  Future<List<Movie>> getTopRated({int page = 1}) async {
    return _fetchMovies(AppConstants.topRatedEndpoint, page);
  }

  // Fetch multiple categories in parallel
  Future<Map<String, List<Movie>>> getHomeMovies() async {
    try {
      final responses = await _dioClient.parallelRequests([
        AppConstants.nowPlayingEndpoint,
        AppConstants.upcomingEndpoint,
        AppConstants.topRatedEndpoint,
      ]);

      return {
        'nowPlaying': _parseMovieList(responses[0].data),
        'upcoming': _parseMovieList(responses[1].data),
        'topRated': _parseMovieList(responses[2].data),
      };
    } catch (e) {
      throw Exception('Failed to load movies: $e');
    }
  }

  // Fetch movie details
  Future<MovieDetail> getMovieDetail(int movieId) async {
    try {
      final response = await _dioClient.dio.get(
        '${AppConstants.movieDetailEndpoint}/$movieId',
      );

      return MovieDetail.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load movie detail: $e');
    }
  }

  // Fetch movie cast
  Future<List<Cast>> getMovieCast(int movieId) async {
    try {
      final response = await _dioClient.dio.get(
        '${AppConstants.movieDetailEndpoint}/$movieId${AppConstants.creditsEndpoint}',
      );

      final castList = response.data['cast'] as List;
      return castList
          .map((cast) => Cast.fromJson(cast))
          .take(15) // Limit to top 15 cast members
          .toList();
    } catch (e) {
      throw Exception('Failed to load cast: $e');
    }
  }

  // Search movies
  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    try {
      final response = await _dioClient.dio.get(
        '/search/movie',
        queryParameters: {
          'query': query,
          'page': page,
        },
      );

      return _parseMovieList(response.data);
    } catch (e) {
      throw Exception('Failed to search movies: $e');
    }
  }

  // Private helper methods
  Future<List<Movie>> _fetchMovies(String endpoint, int page) async {
    try {
      final response = await _dioClient.dio.get(
        endpoint,
        queryParameters: {'page': page},
      );

      return _parseMovieList(response.data);
    } catch (e) {
      throw Exception('Failed to fetch movies: $e');
    }
  }

  List<Movie> _parseMovieList(Map<String, dynamic> data) {
    final results = data['results'] as List;
    return results.map((movie) => Movie.fromJson(movie)).toList();
  }
}
