import 'package:flutter/material.dart';
import 'package:location/location.dart' as loc;
import 'package:shared_preferences/shared_preferences.dart';

class LocationPermissionScreen extends StatefulWidget {
  final VoidCallback onLocationGranted;

  const LocationPermissionScreen({
    super.key,
    required this.onLocationGranted,
  });

  @override
  State<LocationPermissionScreen> createState() => _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  bool _isCheckingPermission = false;
  bool _hasPermission = false;
  String _statusMessage = "Location access is required to provide you with weather information and location-based features.";

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    
    _animationController.forward();
    _checkLocationPermission();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _checkLocationPermission() async {
    setState(() {
      _isCheckingPermission = true;
    });

    try {
      final location = loc.Location();
      final permission = await location.hasPermission();
      
      if (permission == loc.PermissionStatus.denied ||
          permission == loc.PermissionStatus.deniedForever) {
        setState(() {
          _hasPermission = false;
          _statusMessage = "Location access is required to provide you with weather information and location-based features.";
        });
      } else if (permission == loc.PermissionStatus.granted ||
                 permission == loc.PermissionStatus.grantedLimited) {
        setState(() {
          _hasPermission = true;
          _statusMessage = "Location access granted! You can now use all features of Locora.";
        });
        
        // Save that location permission has been granted
        await _saveLocationPermissionGranted();
        
        // Wait a moment to show success message
        await Future.delayed(const Duration(seconds: 1));
        
        // Navigate to main app
        widget.onLocationGranted();
      }
    } catch (e) {
      setState(() {
        _statusMessage = "Error checking location permission. Please try again.";
      });
    } finally {
      setState(() {
        _isCheckingPermission = false;
      });
    }
  }

  Future<void> _requestLocationPermission() async {
    setState(() {
      _isCheckingPermission = true;
      _statusMessage = "Requesting location permission...";
    });

    try {
      final location = loc.Location();
      final permission = await location.requestPermission();
      
      if (permission == loc.PermissionStatus.denied ||
          permission == loc.PermissionStatus.deniedForever) {
        setState(() {
          _hasPermission = false;
          _statusMessage = "Location permission is required to use Locora. Please enable it in your device settings.";
        });
      } else if (permission == loc.PermissionStatus.granted ||
                 permission == loc.PermissionStatus.grantedLimited) {
        setState(() {
          _hasPermission = true;
          _statusMessage = "Location access granted! You can now use all features of Locora.";
        });
        
        // Save that location permission has been granted
        await _saveLocationPermissionGranted();
        
        // Wait a moment to show success message
        await Future.delayed(const Duration(seconds: 1));
        
        // Navigate to main app
        widget.onLocationGranted();
      }
    } catch (e) {
      setState(() {
        _statusMessage = "Error requesting location permission. Please try again.";
      });
    } finally {
      setState(() {
        _isCheckingPermission = false;
      });
    }
  }

  Future<void> _saveLocationPermissionGranted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('location_permission_granted', true);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _openAppSettings() async {
    try {
      final location = loc.Location();
      await location.requestService();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Could not open app settings'),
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.05, // 5% of screen width
                  vertical: screenHeight * 0.03, // 3% of screen height
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // App Logo/Icon
                      Container(
                        width: screenWidth * 0.25, // 25% of screen width
                        height: screenWidth * 0.25,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              colorScheme.primary,
                              colorScheme.primaryContainer,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.location_on_rounded,
                          size: screenWidth * 0.12, // 12% of screen width
                          color: Colors.white,
                        ),
                      ),
                      
                      SizedBox(height: screenHeight * 0.04), // 4% of screen height
                      
                      // Title
                      Text(
                        "Welcome to Locora",
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      SizedBox(height: screenHeight * 0.015), // 1.5% of screen height
                      
                      // Subtitle
                      Text(
                        "Your Personal Location & Weather Companion",
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.7),
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      SizedBox(height: screenHeight * 0.04), // 4% of screen height
                      
                      // Location Icon
                      Container(
                        padding: EdgeInsets.all(screenWidth * 0.05), // 5% of screen width
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.gps_fixed_rounded,
                          size: screenWidth * 0.12, // 12% of screen width
                          color: colorScheme.primary,
                        ),
                      ),
                      
                      SizedBox(height: screenHeight * 0.025), // 2.5% of screen height
                      
                      // Status Message
                      Container(
                        padding: EdgeInsets.all(screenWidth * 0.04), // 4% of screen width
                        decoration: BoxDecoration(
                          color: _hasPermission 
                              ? colorScheme.primaryContainer.withOpacity(0.2)
                              : colorScheme.surfaceVariant.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _hasPermission 
                                ? colorScheme.primary.withOpacity(0.2)
                                : colorScheme.outline.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _hasPermission ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                              color: _hasPermission ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.7),
                              size: 20,
                            ),
                            SizedBox(width: screenWidth * 0.03), // 3% of screen width
                            Expanded(
                              child: Text(
                                _statusMessage,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: _hasPermission 
                                      ? colorScheme.primary 
                                      : colorScheme.onSurface.withOpacity(0.8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      SizedBox(height: screenHeight * 0.04), // 4% of screen height
                      
                      // Action Buttons
                      if (!_hasPermission) ...[
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isCheckingPermission ? null : _requestLocationPermission,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.018), // 1.8% of screen height
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 2,
                            ),
                            child: _isCheckingPermission
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onPrimary),
                                        ),
                                      ),
                                      SizedBox(width: screenWidth * 0.03), // 3% of screen width
                                      const Text("Checking Permission..."),
                                    ],
                                  )
                                : const Text(
                                    "Enable Location Access",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                        
                        SizedBox(height: screenHeight * 0.015), // 1.5% of screen height
                        
                        TextButton(
                          onPressed: _openAppSettings,
                          child: Text(
                            "Open App Settings",
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ] else ...[
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: widget.onLocationGranted,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.018), // 1.8% of screen height
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 2,
                            ),
                            child: const Text(
                              "Continue to App",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                      
                      SizedBox(height: screenHeight * 0.025), // 2.5% of screen height
                      
                      // Features List
                      Container(
                        padding: EdgeInsets.all(screenWidth * 0.05), // 5% of screen width
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceVariant.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            _buildFeatureItem(
                              icon: Icons.wb_sunny_rounded,
                              title: "Real-time Weather",
                              description: "Get current weather for your location",
                              colorScheme: colorScheme,
                              screenWidth: screenWidth,
                            ),
                            SizedBox(height: screenHeight * 0.015), // 1.5% of screen height
                            _buildFeatureItem(
                              icon: Icons.location_on_rounded,
                              title: "Save Locations",
                              description: "Bookmark your favorite places",
                              colorScheme: colorScheme,
                              screenWidth: screenWidth,
                            ),
                            SizedBox(height: screenHeight * 0.015), // 1.5% of screen height
                            _buildFeatureItem(
                              icon: Icons.navigation_rounded,
                              title: "Quick Directions",
                              description: "Navigate to saved locations instantly",
                              colorScheme: colorScheme,
                              screenWidth: screenWidth,
                            ),
                          ],
                        ),
                      ),
                      
                      // Bottom padding to ensure content doesn't overlap
                      SizedBox(height: screenHeight * 0.05), // 5% of screen height
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
    required ColorScheme colorScheme,
    required double screenWidth,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(screenWidth * 0.02), // 2% of screen width
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: screenWidth * 0.05, // 5% of screen width
            color: colorScheme.primary,
          ),
        ),
        SizedBox(width: screenWidth * 0.03), // 3% of screen width
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
