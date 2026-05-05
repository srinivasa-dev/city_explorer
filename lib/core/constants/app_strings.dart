/// Localization-ready string constants.
/// All user-facing strings are centralized here for easy migration
/// to NSLocalizedString or equivalent in iOS.
class AppStrings {
  AppStrings._();

  // ── General ──
  static const String appName = 'City Explorer';
  static const String ok = 'OK';
  static const String cancel = 'Cancel';
  static const String retry = 'Retry';
  static const String loading = 'Loading...';
  static const String error = 'Something went wrong';
  static const String noData = 'No data available';
  static const String search = 'Search';

  // ── Home ──
  static const String homeTitle = 'Explore';
  static const String homeWelcome = 'Welcome to City Explorer';
  static const String homeSubtitle = 'Discover people, posts & weather';

  // ── Users ──
  static const String usersTitle = 'People';
  static const String userDetailTitle = 'Profile';
  static const String usersEmpty = 'No users found';
  static const String usersSearchHint = 'Search by name...';

  // ── Posts ──
  static const String postsTitle = 'Posts';
  static const String postDetailTitle = 'Post';
  static const String createPostTitle = 'Create Post';
  static const String postsEmpty = 'No posts yet';
  static const String postTitleHint = 'Enter post title';
  static const String postBodyHint = 'Write your post...';
  static const String postSubmit = 'Publish';
  static const String postCreated = 'Post published successfully!';
  static const String postFailed = 'Failed to publish post';
  static const String loadMore = 'Load More';

  // ── Weather ──
  static const String weatherTitle = 'Weather';
  static const String weatherSearchHint = 'Search city...';
  static const String weatherEmpty = 'Search for a city to see weather';
  static const String weatherCurrent = 'Current';
  static const String weatherHourly = 'Hourly Forecast';
  static const String weatherUseLocation = 'Use My Location';

  // ── Converter ──
  static const String converterTitle = 'Converter';
  static const String converterTemperature = 'Temperature';
  static const String converterLength = 'Length';
  static const String converterWeight = 'Weight';

  // ── Permissions ──
  static const String permissionsTitle = 'Device Features';
  static const String permissionCamera = 'Camera';
  static const String permissionLocation = 'Location';
  static const String permissionPhotos = 'Photo Library';
  static const String permissionStorage = 'File Storage';
  static const String permissionGranted = 'Granted';
  static const String permissionDenied = 'Denied';
  static const String permissionNotRequested = 'Not Requested';
  static const String permissionRequest = 'Request';
  static const String permissionOpenSettings = 'Open Settings';
  static const String permissionPermanentlyDenied =
      'Permission permanently denied. Please enable in Settings.';

  // ── Settings ──
  static const String settingsTitle = 'Settings';
  static const String settingsTheme = 'Theme';
  static const String settingsLightMode = 'Light Mode';
  static const String settingsDarkMode = 'Dark Mode';
  static const String settingsSystemMode = 'System Default';
  static const String settingsAbout = 'About';
  static const String settingsVersion = 'Version';
  static const String settingsDeviceInfo = 'Device Info';

  // ── Validation ──
  static const String validationRequired = 'This field is required';
  static const String validationMinLength = 'Must be at least 3 characters';
  static const String validationEmail = 'Enter a valid email address';
}
