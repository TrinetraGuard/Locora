import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart' as loc;
import 'package:locora/ads/ads_config.dart';
import 'package:locora/screens/saved_locations_screen.dart';


class LocationCard extends StatefulWidget {
  const LocationCard({super.key});

  @override
  State<LocationCard> createState() => _LocationCardState();
}

class _LocationCardState extends State<LocationCard> {
  // UI state
  String? _currentAddress;
  double? _latitude;
  double? _longitude;
  bool _loading = false;

  // Last sent coordinates (to avoid duplicates to Sheets)
  double? _lastSentLat;
  double? _lastSentLon;

  // Tune how much movement counts as a change (meters)
  static const double _minDistanceMeters = 5.0;

  StreamSubscription<loc.LocationData>? _positionStream;

  // Rewarded ad state
  RewardedAd? _rewardedAd;
  bool _isRewardedAdLoaded = false;

  /// ✅ Your Google Apps Script WebApp URL
  final String _webAppUrl =
      "https://script.google.com/macros/s/AKfycbyMB_DYDr7E6D2YybxuV77E9VipAR4wJgq2Zl1mRujCqEODEYIBtHMOT2T0eGKhSyf-/exec";

  @override
  void initState() {
    super.initState();
    _startLiveLocationUpdates();
    _loadRewardedAd();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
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
        // User earned reward, refresh location
        _getCurrentLocationOnce();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location refreshed! You earned ${reward.amount} ${reward.type}'),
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
      _getCurrentLocationOnce();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Refreshing location...'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  /// Start listening to live location
  void _startLiveLocationUpdates() async {
    final location = loc.Location();
    final permission = await location.requestPermission();
    if (permission == loc.PermissionStatus.denied ||
        permission == loc.PermissionStatus.deniedForever) {
      if (!mounted) return;
      setState(() {
        _currentAddress = "Location permission denied";
        _latitude = null;
        _longitude = null;
      });
      return;
    }

    setState(() => _loading = true);

    _positionStream = location.onLocationChanged.listen((loc.LocationData position) async {
      await _handleNewPosition(position);
    });
  }

  /// Manual refresh
  Future<void> _getCurrentLocationOnce() async {
    try {
      setState(() => _loading = true);
      final location = loc.Location();
      final position = await location.getLocation();
      await _handleNewPosition(position, fromManual: true);
    } catch (e) {
      debugPrint("❌ Error fetching manual location: $e");
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Process a new position: update UI & send to Sheets only when moved
  Future<void> _handleNewPosition(loc.LocationData position, {bool fromManual = false}) async {
    if (!mounted) return;

    final newLat = position.latitude;
    final newLon = position.longitude;

    if (newLat == null || newLon == null) return;

    // Determine if movement exceeds threshold or it's the first reading
    final hasPrev = _lastSentLat != null && _lastSentLon != null;
    final moved = !hasPrev
        ? true
        : _calculateDistance(_lastSentLat!, _lastSentLon!, newLat, newLon) >=
            _minDistanceMeters;

    if (!moved) {
      // No significant movement; do not send to Sheets
      // Still update current on-screen coordinates if you want to display jitter;
      // here we keep UI stable until meaningful movement occurs.
      if (fromManual && mounted) setState(() => _loading = false);
      return;
    }

    // Update UI coordinates
    setState(() {
      _latitude = newLat;
      _longitude = newLon;
    });

    // Reverse geocode for a human-readable address
    try {
      final placemarks = await placemarkFromCoordinates(newLat, newLon);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        if (!mounted) return;
        setState(() {
          _currentAddress =
              "${p.name}, ${p.locality}, ${p.administrativeArea}, ${p.country}";
        });
      }
    } catch (_) {
      if (mounted) setState(() => _currentAddress = "Unknown Address");
    }

    // Send silently to Google Sheets (no UI indicator)
    _sendLocationToGoogleSheet(newLat, newLon);

    // Remember last sent (for dedupe)
    _lastSentLat = newLat;
    _lastSentLon = newLon;

    if (mounted) setState(() => _loading = false);
  }

  /// Copy location details to clipboard
  void _copyToClipboard() {
    if (_currentAddress != null) {
      Clipboard.setData(
        ClipboardData(
          text:
              "Address: $_currentAddress\nLatitude: $_latitude\nLongitude: $_longitude",
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Location copied to clipboard!")),
      );
    }
  }

  /// Send location data to Google Apps Script (silent)
  Future<void> _sendLocationToGoogleSheet(double lat, double lon) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint("❌ No logged-in user. Cannot send to Google Sheet.");
      return;
    }

    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      debugPrint("❌ No internet connection available");
      return;
    }

    final body = {
      "uid": user.uid,
      "name": user.displayName ?? "Unknown User",
      "latitude": lat,
      "longitude": lon,
      "timestamp": DateTime.now().toIso8601String(),
    };

    try {
      final response = await http
          .post(
            Uri.parse(_webAppUrl),
            headers: {"Content-Type": "application/json"},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        debugPrint("✅ Location sent successfully");
      } else {
        debugPrint("❌ Failed to send (${response.statusCode}): ${response.body}");
      }
    } on SocketException catch (e) {
      debugPrint("🌐 Network Error: $e");
    } on TimeoutException catch (e) {
      debugPrint("⏰ Request timeout: $e");
    } catch (e) {
      debugPrint("⚠️ Unexpected error sending location: $e");
    }
  }

  /// Calculate distance between two coordinates using Haversine formula
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371000; // Earth's radius in meters
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  /// --- Save to Firestore ---

  void _showSaveDialog() {
    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No location available to save")),
      );
      return;
    }

    final TextEditingController nameCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.bookmark_add_outlined),
                  title: Text(
                    "Save Location",
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                  subtitle: Text("Give a name to remember this place"),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: "e.g., Home, Office, Gym",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 12,
                    ),
                  ),
                  onSubmitted: (_) => _saveLocationToFirestore(nameCtrl.text),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      child: const Text("Cancel"),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.save_outlined),
                      label: const Text("Save"),
                      onPressed: () async {
                        await _saveLocationToFirestore(nameCtrl.text);
                      },
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        minimumSize: const Size(120, 42),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveLocationToFirestore(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a name")),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("saved_locations")
          .add({
        "name": trimmed,
        "latitude": _latitude,
        "longitude": _longitude,
        "address": _currentAddress ?? "",
        "timestamp": FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.of(context, rootNavigator: true).maybePop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location saved")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save: $e")),
      );
    }
  }

  /// --- UI ---

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Card(
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          // Decorative top bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary.withOpacity(.08),
                  colorScheme.secondary.withOpacity(.08),
                ],
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.my_location, size: 22, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  "Your Location",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.refresh, color: colorScheme.primary),
                  tooltip: "Refresh Location",
                  onPressed: _handleRefresh,
                ),
                IconButton(
                  icon: Icon(Icons.copy, color: colorScheme.onSurface.withOpacity(0.6)),
                  tooltip: "Copy Location",
                  onPressed: _currentAddress != null ? _copyToClipboard : null,
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: _loading
                ? _buildLoadingSkeleton(theme, colorScheme)
                : _currentAddress == null
                    ? _buildWaitingState(theme, colorScheme)
                    : _buildLocationContent(theme, colorScheme),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Address section skeleton
        _buildSkeletonText(80, 16, colorScheme),
        const SizedBox(height: 8),
        _buildSkeletonText(double.infinity, 20, colorScheme),
        const SizedBox(height: 8),
        _buildSkeletonText(200, 16, colorScheme),
        
        const SizedBox(height: 20),
        
        // Coordinates section skeleton
        _buildSkeletonText(100, 16, colorScheme),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSkeletonText(120, 16, colorScheme),
              const SizedBox(height: 8),
              _buildSkeletonText(130, 16, colorScheme),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Action buttons skeleton
        Row(
          children: [
            Expanded(
              child: _buildSkeletonButton(colorScheme),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSkeletonButton(colorScheme),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWaitingState(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colorScheme.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.outline.withOpacity(0.1),
            ),
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(12),
                child: Icon(
                  Icons.location_searching_rounded,
                  color: colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Getting Your Location",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Please wait while we determine your current position...",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLocationContent(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Address",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _currentAddress!,
          style: TextStyle(
            fontSize: 16,
            color: colorScheme.onSurface,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 16),

        Text(
          "Coordinates",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Latitude:  ${_latitude ?? '-'}",
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Longitude: ${_longitude ?? '-'}",
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Actions row
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _showSaveDialog,
                icon: const Icon(Icons.bookmark_add_outlined),
                label: const Text("Save Location"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SavedLocationsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.list_alt_outlined),
                label: const Text("Saved Locations"),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSkeletonText(double width, double height, ColorScheme colorScheme) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withOpacity(0.1),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: _buildShimmerEffect(),
    );
  }

  Widget _buildSkeletonButton(ColorScheme colorScheme) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: _buildShimmerEffect(),
    );
  }

  Widget _buildShimmerEffect() {
    return ShaderMask(
      shaderCallback: (bounds) {
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.transparent,
            Colors.white.withOpacity(0.3),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(bounds);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
