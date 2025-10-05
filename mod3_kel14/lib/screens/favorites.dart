import 'package:flutter/material.dart';
import 'home.dart';
import 'detail.dart';

class FavoritesPage extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final bool isDarkMode;

  const FavoritesPage({
    super.key,
    this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  String _sortOption = 'A-Z';

  void _sortFavorites() {
    final favorites = FavoriteManager.instance.favorites;
    setState(() {
      switch (_sortOption) {
        case 'A-Z':
          favorites.sort((a, b) => a.name.compareTo(b.name));
          break;
        case 'Z-A':
          favorites.sort((a, b) => b.name.compareTo(a.name));
          break;
        case 'Region':
          favorites.sort((a, b) => a.region.compareTo(b.region));
          break;
        case 'Population':
          favorites.sort((a, b) => b.population.compareTo(a.population));
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final favorites = FavoriteManager.instance.favorites;
    final theme = Theme.of(context);
    final isDark = widget.isDarkMode;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        elevation: 2,
        backgroundColor:
            isDark ? Colors.grey[900] : Colors.blueAccent.shade100,
        title: const Text(
          'Favorite Countries',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: Icon(
              widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: isDark ? Colors.amber : Colors.white,
            ),
            onPressed: widget.onToggleTheme,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort, color: Colors.white),
            onSelected: (value) {
              setState(() {
                _sortOption = value;
                _sortFavorites();
              });
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'A-Z', child: Text('Sort A → Z')),
              PopupMenuItem(value: 'Z-A', child: Text('Sort Z → A')),
              PopupMenuItem(value: 'Region', child: Text('Sort by Region')),
              PopupMenuItem(
                  value: 'Population', child: Text('Sort by Population')),
            ],
          ),
        ],
      ),
      body: favorites.isEmpty
          ? Center(
              child: Text(
                'No favorite countries yet.',
                style: TextStyle(
                  color: isDark ? Colors.grey[400] : Colors.grey[700],
                  fontSize: 16,
                ),
              ),
            )
          : ListView.builder(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final country = favorites[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: country.flagsPng != null
                          ? Image.network(
                              country.flagsPng!,
                              width: 60,
                              height: 40,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 60,
                              height: 40,
                              color: Colors.grey[300],
                            ),
                    ),
                    title: Text(
                      country.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? Colors.white
                            : Colors.grey.shade900,
                      ),
                    ),
                    subtitle: Text(
                      country.region,
                      style: TextStyle(
                        color:
                            isDark ? Colors.grey[400] : Colors.grey[700],
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 18,
                      color: Colors.grey,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DetailPage(country: country),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

/// Singleton penyimpan daftar favorit
class FavoriteManager {
  FavoriteManager._();
  static final FavoriteManager instance = FavoriteManager._();

  final List<Country> _favorites = [];

  List<Country> get favorites => _favorites;

  void toggleFavorite(Country country) {
    if (_favorites.any((c) => c.name == country.name)) {
      _favorites.removeWhere((c) => c.name == country.name);
    } else {
      _favorites.add(country);
    }
  }

  bool isFavorite(Country country) {
    return _favorites.any((c) => c.name == country.name);
  }
}
