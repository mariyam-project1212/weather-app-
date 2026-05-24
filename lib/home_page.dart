import 'package:flutter/material.dart';

import 'gemini_service.dart';
import 'weather_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController cityController = TextEditingController();

  String? cityName;
  double? temperature;
  String? condition;
  String? humidity;
  String? windSpeed;
  String advice = '';

  bool isLoading = false;
  bool isAdviceLoading = false;

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  Future<void> fetchWeather() async {
    final query = cityController.text.trim();
    if (query.isEmpty) {
      _showMessage('Enter a city name first.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      isLoading = true;
      isAdviceLoading = false;
      advice = '';
    });

    try {
      final data = await WeatherService.getWeather(query);
      final current = data['current'] as Map<String, dynamic>;
      final location = data['location'] as Map<String, dynamic>;
      final city = location['name'] as String? ?? query;
      final temp = (current['temp_c'] as num?)?.toDouble() ?? 0;
      final weatherCondition =
          (current['condition'] as Map<String, dynamic>)['text'] as String? ??
              'Unknown';
      final hum = current['humidity'].toString();
      final wind = current['wind_kph'].toString();

      if (!mounted) {
        return;
      }

      setState(() {
        cityName = city;
        temperature = temp;
        condition = weatherCondition;
        humidity = '$hum %';
        windSpeed = '$wind kph';
        isLoading = false;
        isAdviceLoading = true;
      });

      final aiAdvice = await GeminiService.getWeatherAdvice(
        weatherCondition,
        temp,
        city,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        advice = aiAdvice;
        isAdviceLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        isAdviceLoading = false;
      });

      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  IconData _resolveWeatherIcon(String? text) {
    final value = (text ?? '').toLowerCase();
    if (value.contains('sun') || value.contains('clear')) {
      return Icons.sunny;
    }
    if (value.contains('rain') || value.contains('drizzle')) {
      return Icons.umbrella_rounded;
    }
    if (value.contains('storm') || value.contains('thunder')) {
      return Icons.flash_on_rounded;
    }
    if (value.contains('snow') || value.contains('ice')) {
      return Icons.ac_unit_rounded;
    }
    return Icons.cloud_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasWeather = cityName != null && condition != null && temperature != null;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF19D3C5),
                  Color(0xFF6EE7E0),
                  Color(0xFFFFE27A),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            top: -50,
            right: -30,
            child: Container(
              width: 180,
              height: 180,
              decoration: const BoxDecoration(
                color: Color(0x26FFFFFF),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            left: -10,
            child: Container(
              width: 220,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Lagoon Weather',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF053B51),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'The same live weather flow, restyled with brighter tropical surfaces and softer cards.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF0C556E),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose a city',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0B4F68),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: cityController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => fetchWeather(),
                        decoration: InputDecoration(
                          hintText: 'Search for sunshine or storms',
                          prefixIcon: const Icon(Icons.place_outlined),
                          filled: true,
                          fillColor: const Color(0xFFEFFFFB),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: isLoading ? null : fetchWeather,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF007A89),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          icon: const Icon(Icons.waves_rounded),
                          label: const Text('See the weather'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (isLoading)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.86),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LinearProgressIndicator(
                          minHeight: 8,
                          borderRadius: BorderRadius.all(Radius.circular(999)),
                        ),
                        SizedBox(height: 12),
                        Text('Catching the latest weather wave...'),
                      ],
                    ),
                  ),
                if (!isLoading && !hasWeather)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.84),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Text(
                      'This version is intentionally more playful: bolder color, softer corners, and brighter stat blocks.',
                      style: TextStyle(
                        color: Color(0xFF0E5C74),
                        height: 1.5,
                      ),
                    ),
                  ),
                if (hasWeather) ...[
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(34),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cityName!,
                                    style: const TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF053B51),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE2FFFC),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      condition!,
                                      style: const TextStyle(
                                        color: Color(0xFF007A89),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 72,
                              height: 72,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFF2B4),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _resolveWeatherIcon(condition),
                                size: 36,
                                color: const Color(0xFF007A89),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF007A89),
                                Color(0xFF0FA6A6),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(26),
                          ),
                          child: Text(
                            '${temperature!.round()}°C',
                            style: const TextStyle(
                              fontSize: 56,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _LagoonMetricCard(
                                label: 'Humidity',
                                value: humidity!,
                                icon: Icons.water_drop_rounded,
                                color: const Color(0xFFE2FFFC),
                                iconColor: const Color(0xFF00A8A8),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _LagoonMetricCard(
                                label: 'Wind',
                                value: windSpeed!,
                                icon: Icons.air_rounded,
                                color: const Color(0xFFFFF3C2),
                                iconColor: const Color(0xFF00808B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: Color(0xFFE2FFFC),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.auto_awesome_rounded,
                                color: Color(0xFF007A89),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Lagoon AI advice',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0B4F68),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (isAdviceLoading)
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LinearProgressIndicator(
                                minHeight: 8,
                                borderRadius: BorderRadius.all(Radius.circular(999)),
                              ),
                              SizedBox(height: 12),
                              Text('Gemini is writing a breezy recommendation...'),
                            ],
                          )
                        else
                          Text(
                            advice,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: const Color(0xFF0F617C),
                              height: 1.55,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LagoonMetricCard extends StatelessWidget {
  const _LagoonMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.iconColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(height: 14),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF0C556E),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF053B51),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
