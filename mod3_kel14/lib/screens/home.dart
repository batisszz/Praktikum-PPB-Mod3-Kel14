import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'detail.dart';
import 'favorites.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final bool isDarkMode;

  const HomePage({super.key, this.onToggleTheme, required this.isDarkMode});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Country>> countries;
  List<Country> allCountries = [];
  List<Country> filteredCountries = [];
  final TextEditingController searchController = TextEditingController();
  String _sortOption = 'A-Z';

  @override
  void initState() {
    super.initState();
    countries = fetchCountries();
  }

  Future<List<Country>> fetchCountries() async {
    final uri = Uri.parse('https://www.apicountries.com/countries');
    final request = await HttpClient().getUrl(uri);
    final response = await request.close();

    if (response.statusCode == 200) {
      final respBody = await response.transform(utf8.decoder).join();
      final List<dynamic> jsonData = jsonDecode(respBody);
      allCountries = jsonData.map((j) => Country.fromJson(j)).toList();
      _applySorting();
      filteredCountries = allCountries;
      return allCountries;
    } else {
      throw Exception('Failed to load countries: ${response.statusCode}');
    }
  }

  void _applySorting() {
    setState(() {
      switch (_sortOption) {
        case 'A-Z':
          allCountries.sort((a, b) => a.name.compareTo(b.name));
          break;
        case 'Z-A':
          allCountries.sort((a, b) => b.name.compareTo(a.name));
          break;
        case 'Region':
          allCountries.sort((a, b) => a.region.compareTo(b.region));
          break;
        case 'Population':
          allCountries.sort((a, b) => b.population.compareTo(a.population));
          break;
      }
      filteredCountries = List.from(allCountries);
      _searchCountry(searchController.text);
    });
  }

  void _searchCountry(String query) {
    setState(() {
      filteredCountries = allCountries
          .where((c) => c.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _toggleFavorite(Country country) {
    setState(() {
      FavoriteManager.instance.toggleFavorite(country);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = widget.isDarkMode;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        elevation: 2,
        backgroundColor:
            isDark ? Colors.grey[900] : Colors.blueAccent.shade100,
        title: const Text(
          'Countries',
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
                _applySorting();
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
      body: FutureBuilder<List<Country>>(
        future: countries,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(strokeWidth: 3));
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No countries found'));
          }

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceVariant.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: _searchCountry,
                  decoration: const InputDecoration(
                    hintText: 'Search countries...',
                    prefixIcon: Icon(Icons.search),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(14),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  itemCount: filteredCountries.length,
                  itemBuilder: (context, i) {
                    final country = filteredCountries[i];
                    final isFav =
                        FavoriteManager.instance.isFavorite(country);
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
                            color: isDark
                                ? Colors.grey[400]
                                : Colors.grey[700],
                          ),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            isFav ? Icons.star_rounded : Icons.star_border,
                            color: isFav ? Colors.amber : Colors.grey,
                          ),
                          onPressed: () => _toggleFavorite(country),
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
              ),
            ],
          );
        },
      ),
    );
  }
}

class Country {
  final String name;
  final String region;
  final String? capital;
  final int population;
  final String? flagsPng;
  final List<String>? languages;
  final List<String>? currencies;

  Country({
    required this.name,
    required this.region,
    required this.population,
    this.capital,
    this.flagsPng,
    this.languages,
    this.currencies,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    List<String>? langs;
    if (json['languages'] != null) {
      langs =
          (json['languages'] as List).map((l) => l['name'].toString()).toList();
    }

    List<String>? cur;
    if (json['currencies'] != null) {
      cur =
          (json['currencies'] as List).map((c) => c['name'].toString()).toList();
    }

    return Country(
      name: json['name'] ?? 'N/A',
      region: json['region'] ?? 'N/A',
      population: json['population'] ?? 0,
      capital: json['capital'],
      flagsPng: json['flags'] != null ? json['flags']['png'] : null,
      languages: langs,
      currencies: cur,
    );
  }
}
