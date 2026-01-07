import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/home_viewmodel.dart';
import '../models/movie.dart';
import '../utils/app_theme.dart';
import '../widgets/movie_card.dart';
import 'movie_detail_screen.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  String _selectedCategory = 'Now Playing';
  final List<String> _categories = ['Now Playing', 'Upcoming', 'Top Rated'];
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Load movies if not already loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<HomeViewModel>();
      if (viewModel.nowPlayingMovies.isEmpty) {
        viewModel.loadHomeMovies();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore) {
        _loadMoreMovies();
      }
    }
  }

  Future<void> _loadMoreMovies() async {
    setState(() {
      _isLoadingMore = true;
      _currentPage++;
    });

    final viewModel = context.read<HomeViewModel>();

    try {
      switch (_selectedCategory) {
        case 'Now Playing':
          await viewModel.loadMoreNowPlaying(_currentPage);
          break;
        case 'Upcoming':
          await viewModel.loadMoreUpcoming(_currentPage);
          break;
        case 'Top Rated':
          await viewModel.loadMoreTopRated(_currentPage);
          break;
      }
    } finally {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  List<Movie> _getMoviesByCategory(HomeViewModel viewModel) {
    switch (_selectedCategory) {
      case 'Now Playing':
        return viewModel.nowPlayingMovies;
      case 'Upcoming':
        return viewModel.upcomingMovies;
      case 'Top Rated':
        return viewModel.topRatedMovies;
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse Movies'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Tabs
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedCategory = category;
                          _currentPage = 1;
                        });
                      }
                    },
                    selectedColor: AppTheme.primaryRed,
                    backgroundColor: AppTheme.cardBackground,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),

          // Movies Grid
          Expanded(
            child: Consumer<HomeViewModel>(
              builder: (context, viewModel, child) {
                if (viewModel.isLoading && _currentPage == 1) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (viewModel.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error: ${viewModel.errorMessage}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => viewModel.loadHomeMovies(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final movies = _getMoviesByCategory(viewModel);

                if (movies.isEmpty) {
                  return const Center(
                    child: Text('No movies found'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    setState(() => _currentPage = 1);
                    await viewModel.refresh();
                  },
                  child: GridView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.6,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: movies.length + (_isLoadingMore ? 2 : 0),
                    itemBuilder: (context, index) {
                      if (index >= movies.length) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      final movie = movies[index];
                      return MovieCard(
                        movie: movie,
                        width: double.infinity,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MovieDetailScreen(movie: movie),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
