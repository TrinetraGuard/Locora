import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:location/location.dart' as loc;
import 'package:locora/ads/ads_config.dart';
import 'package:locora/screens/widgets/weather_card.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/consistent_app_bar.dart';
import 'widgets/greeting_section.dart';
import 'widgets/location_card.dart';
import 'widgets/saved_locations_section.dart';

class HomeScreen extends StatefulWidget {
  final String? userName;
  final String? profilePicUrl;

  const HomeScreen({super.key, this.userName, this.profilePicUrl});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _displayName;
  double? _latitude;
  double? _longitude;

  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _hydrateUser();
    _fetchLocation();
    _loadBannerAd();
  }

  Future<void> _hydrateUser() async {
    try {
      String? name = widget.userName;
      final current = FirebaseAuth.instance.currentUser;

      if (current != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(current.uid)
            .get();

        if ((name == null || name.isEmpty) && doc.data()?['name'] != null) {
          name = doc['name'] as String?;
        }
      }

      if ((name == null || name.isEmpty) && current?.displayName != null) {
        name = current!.displayName!;
      }

      if (!mounted) return;
      setState(() {
        _displayName = name?.trim();
      });
    } catch (_) {
      final current = FirebaseAuth.instance.currentUser;
      if (!mounted) return;
      setState(() {
        _displayName = current?.displayName;
      });
    }
  }

  Future<void> _fetchLocation() async {
    try {
      final location = loc.Location();
      final permission = await location.hasPermission();
      if (permission == loc.PermissionStatus.denied ||
          permission == loc.PermissionStatus.deniedForever) {
        await location.requestPermission();
      }

      final serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        await location.requestService();
      }

      final currentPermission = await location.hasPermission();
      if (currentPermission == loc.PermissionStatus.granted ||
          currentPermission == loc.PermissionStatus.grantedLimited) {
        final pos = await location.getLocation();
        if (mounted) {
          setState(() {
            _latitude = pos.latitude;
            _longitude = pos.longitude;
          });
        }
      }
    } catch (e) {
      debugPrint("Failed to get location: $e");
    }
  }

  void _loadBannerAd() {
    final banner = BannerAd(
      adUnitId: AdsConfig.bannerAdUnitIdAndroid,
      size: AdSize.banner,
      request: AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _bannerAd = ad as BannerAd;
            _isBannerAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('BannerAd failed to load: $error');
          ad.dispose();
        },
      ),
    );
    banner.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  String _nameOrBuddy() => (_displayName?.isNotEmpty == true)
      ? _displayName!
      : (widget.userName?.isNotEmpty == true ? widget.userName! : "Buddy");

  Widget _buildLocationLoadingCard() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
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
              colorScheme.surface,
              colorScheme.surfaceVariant.withOpacity(0.3),
            ],
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header with location loading indicator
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
                        width: 140,
                        height: 20,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 100,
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
                    Icons.gps_fixed_rounded,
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
                        width: 120,
                        height: 18,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 100,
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
                  _buildLocationDetailSkeleton(colorScheme, Icons.water_drop_rounded),
                  const SizedBox(width: 24),
                  _buildLocationDetailSkeleton(colorScheme, Icons.air_rounded),
                  const SizedBox(width: 24),
                  _buildLocationDetailSkeleton(colorScheme, Icons.speed_rounded),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationDetailSkeleton(ColorScheme colorScheme, IconData icon) {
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

  Widget _buildRateUsCard() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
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
              colorScheme.primaryContainer.withOpacity(0.3),
              colorScheme.primaryContainer.withOpacity(0.1),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Star Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.star_rounded,
                color: colorScheme.primary,
                size: 28,
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Enjoying Locora?",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Rate us on the App Store and help others discover our app!",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Rate Button
            ElevatedButton(
              onPressed: _rateApp,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text(
                "Rate Us",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _rateApp() async {
    // For iOS
    const iosUrl = 'https://apps.apple.com/app/id1234567890'; // Replace with your actual App Store ID
    // For Android
    const androidUrl = 'https://play.google.com/store/apps/details?id=com.caygnus.locora'; // Replace with your actual package name
    
    final url = Theme.of(context).platform == TargetPlatform.iOS ? iosUrl : androidUrl;
    
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Could not open app store'),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: const ConsistentAppBar(),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 16),
                    child: GreetingSection(userName: _nameOrBuddy()),
                  ),
                  if (_latitude != null && _longitude != null)
                    WeatherCard(latitude: _latitude!, longitude: _longitude!)
                  else
                    _buildLocationLoadingCard(),
                  const SizedBox(height: 16),
                  const LocationCard(),
                  const SizedBox(height: 16),
                  const SavedLocationsSection(),
                  const SizedBox(height: 16),
                  _buildRateUsCard(),
                  const SizedBox(height: 80), // extra bottom padding
                ],
              ),
            ),
            if (_isBannerAdLoaded)
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  color: Colors.transparent,
                  child: AdWidget(ad: _bannerAd!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
