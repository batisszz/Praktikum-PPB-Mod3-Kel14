import 'package:flutter/material.dart';
import 'home.dart';

class DetailPage extends StatelessWidget {
  final Country country;

  const DetailPage({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        elevation: 2,
        backgroundColor:
            isDark ? Colors.grey[900] : Colors.blueAccent.shade100,
        title: Text(
          country.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🌍 Flag
            if (country.flagsPng != null)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    country.flagsPng!,
                    width: 220,
                    height: 140,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            const SizedBox(height: 20),

            // 📄 Info Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Region',
                      value: country.region,
                      isDark: isDark,
                    ),
                    _buildInfoRow(
                      icon: Icons.flag_outlined,
                      label: 'Capital',
                      value: country.capital ?? 'N/A',
                      isDark: isDark,
                    ),
                    _buildInfoRow(
                      icon: Icons.people_alt_outlined,
                      label: 'Population',
                      value: country.population.toString(),
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),
                    _buildDivider(isDark),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      icon: Icons.language_outlined,
                      label: 'Languages',
                      value: country.languages?.join(', ') ?? 'N/A',
                      isDark: isDark,
                    ),
                    _buildInfoRow(
                      icon: Icons.monetization_on_outlined,
                      label: 'Currencies',
                      value: country.currencies?.join(', ') ?? 'N/A',
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ),

            // ⭐ Favorite hint
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                child: Text(
                  "You can favorite this country from the home page.",
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[700],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: isDark ? Colors.amber : Colors.blueAccent, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 16,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: isDark ? Colors.grey[400] : Colors.grey[700],
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      color: isDark ? Colors.grey[700] : Colors.grey[300],
      thickness: 1,
      height: 1,
    );
  }
}
