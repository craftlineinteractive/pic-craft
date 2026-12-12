import 'app_constants.dart';

/// Every user-visible string used by the Home, History, Settings and Premium
/// screens.
abstract final class AppStrings {
  // Shared.
  /// Product name.
  static const String appTitle = AppConstants.appName;

  /// Label of the PRO pill.
  static const String pro = 'PRO';

  /// Close action label.
  static const String close = 'Close';

  /// Cancel action label.
  static const String cancel = 'Cancel';

  /// Back action label.
  static const String back = 'Back';

  /// Message shown for actions that belong to a later prompt.
  static String comingSoon(String feature) => '$feature is coming soon.';

  // Navigation.
  /// Home tab label.
  static const String navHome = 'Home';

  /// History tab label.
  static const String navHistory = 'History';

  /// Settings tab label.
  static const String navSettings = 'Settings';

  // Home.
  /// Home select card heading.
  static const String selectImage = 'Select an Image';

  /// Home select card body.
  static const String selectImageBody =
      'Open any photo to edit, resize, or export';

  /// Primary get-image button.
  static const String chooseImage = 'Choose Image';

  /// Secondary browse button.
  static const String browseFiles = 'Browse Files';

  /// Recent images heading.
  static const String recentImages = 'Recent Images';

  /// View all link.
  static const String viewAll = 'View All';

  /// Empty recent heading.
  static const String noRecentImages = 'No recent images';

  /// Empty recent body.
  static const String noRecentImagesBody =
      'Your edited images will appear here.';

  /// Camera action.
  static const String camera = 'Camera';

  /// Browse action.
  static const String browse = 'Browse';

  // History.
  /// History screen title.
  static const String historyTitle = 'History';

  /// Search button label.
  static const String searchHistory = 'Search history';

  /// History options button label.
  static const String historyOptionsLabel = 'History options';

  /// Search field placeholder.
  static const String searchPlaceholder = 'Search images...';

  /// Clear search label.
  static const String clearSearch = 'Clear search';

  /// All filter label.
  static const String filterAll = 'All';

  /// Edited filter label.
  static const String filterEdited = 'Edited';

  /// Exported filter label.
  static const String filterExported = 'Exported';

  /// Favorites filter label.
  static const String filterFavorites = 'Favorites';

  /// Today group label.
  static const String groupToday = 'Today';

  /// Yesterday group label.
  static const String groupYesterday = 'Yesterday';

  /// Earlier group label.
  static const String groupEarlier = 'Earlier';

  /// Empty history heading.
  static const String noHistory = 'No history yet';

  /// Empty history body.
  static const String noHistoryBody =
      'Your edited and exported images will appear here.';

  /// No search or filter match heading.
  static const String noMatchingImages = 'No matching images';

  /// No search or filter match body.
  static const String noMatchingImagesBody =
      'Try a different search or filter.';

  /// Open in editor action.
  static const String openInEditor = 'Open in Editor';

  /// Share action.
  static const String share = 'Share';

  /// Save to gallery action.
  static const String saveToGallery = 'Save to Gallery';

  /// Image details action.
  static const String viewImageDetails = 'View Image Details';

  /// Delete action.
  static const String deleteFromHistory = 'Delete from History';

  /// History options sheet title.
  static const String historyOptionsTitle = 'History Options';

  /// Sort newest action.
  static const String sortByNewest = 'Sort by Newest';

  /// Sort oldest action.
  static const String sortByOldest = 'Sort by Oldest';

  /// Clear history action.
  static const String clearHistory = 'Clear History';

  /// Clear history dialog title.
  static const String clearHistoryQuestion = 'Clear History?';

  /// Clear history dialog body.
  static const String clearHistoryBody =
      'This removes all entries from History. Exported files on your device '
      'will not be deleted.';

  /// Confirm clear label.
  static const String clear = 'Clear';

  /// More actions label prefix.
  static String moreActionsFor(String fileName) => 'More actions for $fileName';

  // Settings.
  /// Settings screen title.
  static const String settingsTitle = 'Settings';

  /// Premium card heading.
  static const String proTitle = 'PicCraft PRO';

  /// Premium card body.
  static const String proCardBody =
      'Unlock all premium features and enjoy an ad-free experience.';

  /// Manage premium button.
  static const String managePremium = 'Manage Premium';

  /// Appearance section header.
  static const String appearance = 'Appearance';

  /// Theme row.
  static const String theme = 'Theme';

  /// Language row.
  static const String language = 'Language';

  /// System default theme option.
  static const String systemDefault = 'System Default';

  /// Light theme option.
  static const String light = 'Light';

  /// Dark theme option.
  static const String dark = 'Dark';

  /// Processing section header.
  static const String processing = 'Processing';

  /// Default image quality row.
  static const String defaultImageQuality = 'Default Image Quality';

  /// Default export format row.
  static const String defaultExportFormat = 'Default Export Format';

  /// Preserve metadata row.
  static const String preserveMetadata = 'Preserve Metadata';

  /// Preserve metadata description.
  static const String preserveMetadataBody =
      'Keep image information when exporting.';

  /// Remove GPS row.
  static const String removeGps = 'Remove GPS Information';

  /// Remove GPS description.
  static const String removeGpsBody =
      'Remove location information from exported images.';

  /// Save location row.
  static const String saveLocation = 'Save Location';

  /// Confirm before overwrite row.
  static const String confirmOverwrite = 'Confirm Before Overwrite';

  /// Preferences section header.
  static const String preferences = 'Preferences';

  /// Haptic feedback row.
  static const String hapticFeedback = 'Haptic Feedback';

  /// Haptic feedback description.
  static const String hapticFeedbackBody = 'Enable vibration for interactions.';

  /// Keep screen awake row.
  static const String keepScreenAwake = 'Keep Screen Awake';

  /// Keep screen awake description.
  static const String keepScreenAwakeBody =
      'Prevent screen timeout during processing.';

  /// Purchases section header.
  static const String premiumPurchases = 'Premium & Purchases';

  /// Manage subscription row.
  static const String manageSubscription = 'Manage Subscription';

  /// Restore purchases row.
  static const String restorePurchases = 'Restore Purchases';

  /// Purchase history row.
  static const String purchaseHistory = 'Purchase History';

  /// Privacy section header.
  static const String privacy = 'Privacy';

  /// Privacy policy row.
  static const String privacyPolicy = 'Privacy Policy';

  /// Data and permissions row.
  static const String dataPermissions = 'Data & Permissions';

  /// Ad privacy row.
  static const String adPrivacyChoices = 'Ad Privacy Choices';

  /// Support section header.
  static const String support = 'Support';

  /// Contact support row.
  static const String contactSupport = 'Contact Support';

  /// Rate app row.
  static const String rateApp = 'Rate App';

  /// Share app row.
  static const String shareApp = 'Share App';

  /// FAQ row.
  static const String faq = 'Frequently Asked Questions';

  /// About section header.
  static const String about = 'About';

  /// App version row.
  static const String appVersion = 'App Version';

  /// Terms row.
  static const String termsOfService = 'Terms of Service';

  /// Footer version line.
  static const String versionLine = 'Version ${AppConstants.appVersion}';

  /// Original format label.
  static const String formatOriginal = 'Original';

  /// JPG label.
  static const String formatJpg = 'JPG';

  /// PNG label.
  static const String formatPng = 'PNG';

  /// WebP label.
  static const String formatWebp = 'WebP';

  /// English language label.
  static const String english = 'English';

  /// Language sheet note.
  static const String languageSheetNote = 'More languages coming later.';

  /// Quality value suffix.
  static const String percent = '%';

  // Premium.
  /// Premium screen title.
  static const String premiumTitle = 'PicCraft PRO';

  /// Premium intro heading.
  static const String premiumIntro = 'Unlock Your Creative Potential';

  /// Premium intro body.
  static const String premiumIntroBody =
      'Get more control, more tools and an uninterrupted editing experience.';

  /// Benefits heading.
  static const String everythingYouNeed = 'Everything You Need';

  /// Plans heading.
  static const String chooseYourPlan = 'Choose Your Plan';

  /// Yearly badge.
  static const String bestValue = 'BEST VALUE';

  /// Weekly badge.
  static const String flexiblePlan = 'Flexible Plan';

  /// Yearly plan name.
  static const String planYearly = 'Yearly';

  /// Monthly plan name.
  static const String planMonthly = 'Monthly';

  /// Weekly plan name.
  static const String planWeekly = 'Weekly';

  /// Yearly period line.
  static const String periodYearly =
      'Every year · Monthly equivalent via Play Billing';

  /// Monthly period line.
  static const String periodMonthly = 'Every month · Standard pricing';

  /// Weekly period line.
  static const String periodWeekly = 'Every 7 days';

  /// Store name shown on plan cards.
  static const String googlePlay = 'Google Play';

  /// Yearly store caption.
  static const String largestSavings = 'Largest savings';

  /// Monthly store caption.
  static const String regularRate = 'Regular rate';

  /// Weekly store caption.
  static const String localCurrency = 'Local currency';

  /// CTA label prefix.
  static const String continueWithPro = 'Continue with PRO · ';

  /// Billing disclosure template. Use with the period phrase.
  static String billingDisclosure(String period) =>
      'Billed $period via Google Play. Subscription automatically renews '
      'unless cancelled. You can manage or cancel your subscription through '
      'Google Play.';

  /// Trust badge.
  static const String secureBilling = 'Secure Google Play Billing';

  /// Trust badge.
  static const String cancelAnytime = 'Cancel anytime';

  /// Separator used between link labels.
  static const String dotSeparator = '·';

  // Editor placeholder.
  /// Placeholder title.
  static const String editorPlaceholder = 'Editor arrives in the next prompt';

  /// Editor title.
  static const String editorTitle = 'Editor';
}
