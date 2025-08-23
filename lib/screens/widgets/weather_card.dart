import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:http/http.dart' as http;
import 'package:locora/ads/ads_config.dart';

/// A reusable widget that displays weather info for a given latitude & longitude.
/// Requires an OpenWeatherMap API key.
class WeatherCard extends StatefulWidget {
  final double latitude;
  final double longitude;

  const WeatherCard({
    Key? key,
    required this.latitude,
    required this.longitude,
  }) : super(key: key);

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard>
    with TickerProviderStateMixin {
  Map<String, dynamic>? _weatherData;
  bool _loading = false;
  String? _error;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  RewardedAd? _rewardedAd;
  bool _isRewardedAdLoaded = false;

  // Replace with your OpenWeatherMap API key
  final String _apiKey = "a8259a7141f80462e4a06e44d66f7f65";

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    
    _fetchWeather();
    _loadRewardedAd();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _rewardedAd?.dispose();
    super.dispose();
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: AdsConfig.rewardedAdUnitIdAndroid,
      request: AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          setState(() {
            _rewardedAd = ad;
            _isRewardedAdLoaded = true;
          });
        },
        onAdFailedToLoad: (error) {
          debugPrint('RewardedAd failed to load: $error');
          setState(() {
            _isRewardedAdLoaded = false;
          });
        },
      ),
    );
  }

  void _showRewardedAd() {
    if (_rewardedAd == null) {
      debugPrint('Warning: Attempt to show rewarded ad before loaded.');
      return;
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadRewardedAd(); // Load the next ad
        setState(() {
          _isRewardedAdLoaded = false;
        });
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Failed to show rewarded ad: $error');
        ad.dispose();
        _loadRewardedAd(); // Load the next ad
        setState(() {
          _isRewardedAdLoaded = false;
        });
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (_, reward) {
        // User earned reward, refresh weather
        _fetchWeather();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Weather refreshed! You earned ${reward.amount} ${reward.type}'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      },
    );
  }

  void _handleRefresh() {
    if (_isRewardedAdLoaded) {
      _showRewardedAd();
    } else {
      // If no rewarded ad is loaded, refresh directly
      _fetchWeather();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Refreshing weather...'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  Future<void> _fetchWeather() async {
    if (_apiKey.isEmpty) {
      setState(() {
        _error = "Missing OpenWeatherMap API Key";
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final url =
          "https://api.openweathermap.org/data/2.5/weather?lat=${widget.latitude}&lon=${widget.longitude}&appid=$_apiKey&units=metric";
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        setState(() {
          _weatherData = json.decode(response.body);
        });
        _animationController.forward();
      } else {
        setState(() {
          _error = "Failed to load weather (${response.statusCode})";
        });
      }
    } catch (e) {
      setState(() {
        _error = "Error: $e";
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_loading) {
      return _buildLoadingState(theme, colorScheme);
    }
    
    if (_error != null) {
      return _buildErrorState(theme, colorScheme);
    }
    
    if (_weatherData == null) {
      return const SizedBox(); // no data yet
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: _buildWeatherCard(theme, colorScheme),
      ),
    );
  }

  Widget _buildLoadingState(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: 2,
      shadowColor: colorScheme.shadow.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.primary.withOpacity(0.05),
              colorScheme.primaryContainer.withOpacity(0.03),
            ],
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header with loading indicator
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.location_on_rounded,
                    color: colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 120,
                        height: 20,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 80,
                        height: 14,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_sync_rounded,
                    color: colorScheme.primary,
                    size: 18,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Main weather info with modern loading design
            Row(
              children: [
                // Weather icon placeholder
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.cloud_rounded,
                    color: colorScheme.primary.withOpacity(0.6),
                    size: 40,
                  ),
                ),
                
                const SizedBox(width: 20),
                
                // Temperature and description placeholders
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 80,
                        height: 32,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 100,
                        height: 18,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 90,
                        height: 16,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Weather details with modern loading design
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colorScheme.outline.withOpacity(0.1),
                ),
              ),
              child: Row(
                children: [
                  _buildModernWeatherDetailSkeleton(colorScheme, Icons.water_drop_rounded),
                  const SizedBox(width: 24),
                  _buildModernWeatherDetailSkeleton(colorScheme, Icons.air_rounded),
                  const SizedBox(width: 24),
                  _buildModernWeatherDetailSkeleton(colorScheme, Icons.speed_rounded),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernWeatherDetailSkeleton(ColorScheme colorScheme, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            color: colorScheme.primary.withOpacity(0.6),
            size: 24,
          ),
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 16,
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 50,
            height: 12,
            decoration: BoxDecoration(
              color: colorScheme.onSurface.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: 2,
      shadowColor: colorScheme.shadow.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.errorContainer.withOpacity(0.1),
              colorScheme.error.withOpacity(0.05),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: colorScheme.errorContainer,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(12),
              child: Icon(
                Icons.error_outline_rounded,
                color: colorScheme.error,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Weather Unavailable",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _handleRefresh,
              icon: Icon(
                Icons.refresh_rounded,
                color: colorScheme.primary,
              ),
              tooltip: "Retry",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherCard(ThemeData theme, ColorScheme colorScheme) {
    final temp = _weatherData!["main"]["temp"];
    final desc = _weatherData!["weather"][0]["description"];
    final icon = _weatherData!["weather"][0]["icon"];
    final humidity = _weatherData!["main"]["humidity"];
    final wind = _weatherData!["wind"]["speed"];
    final cityName = _weatherData!["name"];
    final feelsLike = _weatherData!["main"]["feels_like"];
    final pressure = _weatherData!["main"]["pressure"];

    // Determine weather condition for gradient
    final weatherCondition = _getWeatherCondition(desc.toString().toLowerCase());
    final gradientColors = _getWeatherGradient(weatherCondition, colorScheme);

    return Card(
      elevation: 2,
      shadowColor: colorScheme.shadow.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradientColors[0].withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header with city name and refresh button
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.location_on_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    cityName ?? "Current Location",
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: _handleRefresh,
                    icon: Icon(
                      Icons.refresh_rounded,
                      color: Colors.white.withOpacity(0.9),
                      size: 20,
                    ),
                    tooltip: "Refresh weather",
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Main weather info
            Row(
              children: [
                // Weather icon
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Image.network(
                    "https://openweathermap.org/img/wn/$icon@2x.png",
                    width: 60,
                    height: 60,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        _getWeatherIcon(weatherCondition),
                        size: 60,
                        color: Colors.white,
                      );
                    },
                  ),
                ),
                
                const SizedBox(width: 20),
                
                // Temperature and description
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${temp.round()}°C",
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        desc.toString().toUpperCase(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Feels like ${feelsLike.round()}°C",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Weather details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  _buildWeatherDetail(
                    icon: Icons.water_drop_rounded,
                    label: "Humidity",
                    value: "$humidity%",
                    theme: theme,
                  ),
                  const SizedBox(width: 24),
                  _buildWeatherDetail(
                    icon: Icons.air_rounded,
                    label: "Wind",
                    value: "${wind.toStringAsFixed(1)} m/s",
                    theme: theme,
                  ),
                  const SizedBox(width: 24),
                  _buildWeatherDetail(
                    icon: Icons.speed_rounded,
                    label: "Pressure",
                    value: "${pressure} hPa",
                    theme: theme,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetail({
    required IconData icon,
    required String label,
    required String value,
    required ThemeData theme,
  }) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            color: Colors.white.withOpacity(0.9),
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  String _getWeatherCondition(String description) {
    if (description.contains('rain') || description.contains('drizzle')) {
      return 'rainy';
    } else if (description.contains('snow')) {
      return 'snowy';
    } else if (description.contains('cloud')) {
      return 'cloudy';
    } else if (description.contains('clear')) {
      return 'clear';
    } else if (description.contains('thunder')) {
      return 'stormy';
    } else if (description.contains('fog') || description.contains('mist')) {
      return 'foggy';
    } else {
      return 'clear';
    }
  }

  List<Color> _getWeatherGradient(String condition, ColorScheme colorScheme) {
    switch (condition) {
      case 'rainy':
        return [
          colorScheme.primary.withOpacity(0.8),
          colorScheme.primaryContainer.withOpacity(0.6),
        ];
      case 'snowy':
        return [
          colorScheme.surfaceVariant.withOpacity(0.8),
          colorScheme.surface.withOpacity(0.6),
        ];
      case 'cloudy':
        return [
          colorScheme.outline.withOpacity(0.6),
          colorScheme.outline.withOpacity(0.4),
        ];
      case 'stormy':
        return [
          colorScheme.error.withOpacity(0.7),
          colorScheme.errorContainer.withOpacity(0.5),
        ];
      case 'foggy':
        return [
          colorScheme.outline.withOpacity(0.5),
          colorScheme.surfaceVariant.withOpacity(0.3),
        ];
      case 'clear':
      default:
        return [
          colorScheme.primary.withOpacity(0.9),
          colorScheme.primaryContainer.withOpacity(0.7),
        ];
    }
  }

  IconData _getWeatherIcon(String condition) {
    switch (condition) {
      case 'rainy':
        return Icons.water_drop_rounded;
      case 'snowy':
        return Icons.ac_unit_rounded;
      case 'cloudy':
        return Icons.cloud_rounded;
      case 'stormy':
        return Icons.thunderstorm_rounded;
      case 'foggy':
        return Icons.cloud_rounded; // Using cloud icon for fog since fog_rounded doesn't exist
      case 'clear':
      default:
        return Icons.wb_sunny_rounded;
    }
  }
}
