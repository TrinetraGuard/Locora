// Template file for ads configuration
// Copy this file to ads_config.dart and replace the placeholder values with your actual ad unit IDs

class AdsConfig {
  // Toggle this flag to switch between test and production ads
  static const bool isTestMode = true;

  // App IDs
  static String get appIdAndroid => isTestMode
      ? 'ca-app-pub-3940256099942544~3347511713' // Test App ID
      : 'YOUR_PRODUCTION_APP_ID_HERE';
  
  // Banner IDs
  static String get bannerAdUnitIdAndroid => isTestMode
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'YOUR_PRODUCTION_BANNER_AD_UNIT_ID_HERE';
  
  // Rewarded IDs
  static String get rewardedAdUnitIdAndroid => isTestMode
      ? 'ca-app-pub-3940256099942544/5224354917'
      : 'YOUR_PRODUCTION_REWARDED_AD_UNIT_ID_HERE';
}

/*
SETUP INSTRUCTIONS:
1. Copy this file to ads_config.dart
2. Replace the placeholder values with your actual AdMob ad unit IDs
3. Set isTestMode to false for production
4. Never commit the actual ads_config.dart file to version control

For development, you can keep isTestMode = true to use test ad IDs.
*/
