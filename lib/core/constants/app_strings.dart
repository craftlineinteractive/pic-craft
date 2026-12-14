import 'app_constants.dart';

/// Every user-visible string used by the Home, History, Settings and Premium
/// screens.
abstract final class AppStrings {
  // Shared.
  static const String appTitle = AppConstants.appName;

  static const String pro = 'PRO';

  static const String close = 'Close';

  static const String cancel = 'Cancel';

  static const String back = 'Back';

  static String comingSoon(String feature) => '$feature is coming soon.';

  // Navigation.
  static const String navHome = 'Home';

  static const String navHistory = 'History';

  static const String navSettings = 'Settings';

  // Home.
  static const String selectImage = 'Select an Image';

  static const String selectImageBody =
      'Open any photo to edit, resize, or export';

  static const String chooseImage = 'Choose Image';

  static const String browseFiles = 'Browse Files';

  static const String recentImages = 'Recent Images';

  static const String viewAll = 'View All';

  static const String noRecentImages = 'No recent images';

  static const String noRecentImagesBody =
      'Your edited images will appear here.';

  static const String camera = 'Camera';

  static const String browse = 'Browse';

  // History.
  static const String historyTitle = 'History';

  static const String searchHistory = 'Search history';

  static const String historyOptionsLabel = 'History options';

  static const String searchPlaceholder = 'Search images...';

  static const String clearSearch = 'Clear search';

  static const String filterAll = 'All';

  static const String filterEdited = 'Edited';

  static const String filterExported = 'Exported';

  static const String filterFavorites = 'Favorites';

  static const String groupToday = 'Today';

  static const String groupYesterday = 'Yesterday';

  static const String groupEarlier = 'Earlier';

  static const String noHistory = 'No history yet';

  static const String noHistoryBody =
      'Your edited and exported images will appear here.';

  static const String noMatchingImages = 'No matching images';

  static const String noMatchingImagesBody =
      'Try a different search or filter.';

  static const String openInEditor = 'Open in Editor';

  static const String share = 'Share';

  static const String saveToGallery = 'Save to Gallery';

  static const String viewImageDetails = 'View Image Details';

  static const String deleteFromHistory = 'Delete from History';

  static const String historyOptionsTitle = 'History Options';

  static const String sortByNewest = 'Sort by Newest';

  static const String sortByOldest = 'Sort by Oldest';

  static const String clearHistory = 'Clear History';

  static const String clearHistoryQuestion = 'Clear History?';

  static const String clearHistoryBody =
      'This removes all entries from History. Exported files on your device '
      'will not be deleted.';

  static const String clear = 'Clear';

  static String moreActionsFor(String fileName) => 'More actions for $fileName';

  // Settings.
  static const String settingsTitle = 'Settings';

  static const String proTitle = 'PicCraft PRO';

  static const String proCardBody =
      'Unlock all premium features and enjoy an ad-free experience.';

  static const String managePremium = 'Manage Premium';

  static const String appearance = 'Appearance';

  static const String theme = 'Theme';

  static const String language = 'Language';

  static const String systemDefault = 'System Default';

  static const String light = 'Light';

  static const String dark = 'Dark';

  static const String processing = 'Processing';

  static const String defaultImageQuality = 'Default Image Quality';

  static const String defaultExportFormat = 'Default Export Format';

  static const String preserveMetadata = 'Preserve Metadata';

  static const String preserveMetadataBody =
      'Keep image information when exporting.';

  static const String removeGps = 'Remove GPS Information';

  static const String removeGpsBody =
      'Remove location information from exported images.';

  static const String saveLocation = 'Save Location';

  static const String confirmOverwrite = 'Confirm Before Overwrite';

  static const String preferences = 'Preferences';

  static const String hapticFeedback = 'Haptic Feedback';

  static const String hapticFeedbackBody = 'Enable vibration for interactions.';

  static const String keepScreenAwake = 'Keep Screen Awake';

  static const String keepScreenAwakeBody =
      'Prevent screen timeout during processing.';

  static const String premiumPurchases = 'Premium & Purchases';

  static const String manageSubscription = 'Manage Subscription';

  static const String restorePurchases = 'Restore Purchases';

  static const String purchaseHistory = 'Purchase History';

  static const String privacy = 'Privacy';

  static const String privacyPolicy = 'Privacy Policy';

  static const String dataPermissions = 'Data & Permissions';

  static const String adPrivacyChoices = 'Ad Privacy Choices';

  static const String support = 'Support';

  static const String contactSupport = 'Contact Support';

  static const String rateApp = 'Rate App';

  static const String shareApp = 'Share App';

  static const String faq = 'Frequently Asked Questions';

  static const String about = 'About';

  static const String appVersion = 'App Version';

  static const String termsOfService = 'Terms of Service';

  static const String versionLine = 'Version ${AppConstants.appVersion}';

  static const String formatOriginal = 'Original';

  static const String formatJpg = 'JPG';

  static const String formatPng = 'PNG';

  static const String formatWebp = 'WebP';

  static const String english = 'English';

  static const String languageSheetNote = 'More languages coming later.';

  static const String percent = '%';

  // Premium.
  static const String premiumTitle = 'PicCraft PRO';

  static const String premiumIntro = 'Unlock Your Creative Potential';

  static const String premiumIntroBody =
      'Get more control, more tools and an uninterrupted editing experience.';

  static const String everythingYouNeed = 'Everything You Need';

  static const String chooseYourPlan = 'Choose Your Plan';

  static const String bestValue = 'BEST VALUE';

  static const String flexiblePlan = 'Flexible Plan';

  static const String planYearly = 'Yearly';

  static const String planMonthly = 'Monthly';

  static const String planWeekly = 'Weekly';

  static const String periodYearly =
      'Every year · Monthly equivalent via Play Billing';

  static const String periodMonthly = 'Every month · Standard pricing';

  static const String periodWeekly = 'Every 7 days';

  static const String googlePlay = 'Google Play';

  static const String largestSavings = 'Largest savings';

  static const String regularRate = 'Regular rate';

  static const String localCurrency = 'Local currency';

  static const String continueWithPro = 'Continue with PRO · ';

  static const String loadingPrice = 'Loading price';

  static const String priceUnavailable = 'Unavailable';

  static const String perYear = 'per year';

  static const String perMonth = 'per month';

  static const String perWeek = 'per week';

  static const String periodYearlyPlain = 'Every year';

  static const String plansErrorTitle = "Couldn't load plans";

  static const String plansErrorBody = 'Check your connection and try again.';

  static const String retry = 'Retry';

  static String aboutMonthly(String price) => 'about $price / month';

  static String billingDisclosure(String period) =>
      'Billed $period via Google Play. Subscription automatically renews '
      'unless cancelled. You can manage or cancel your subscription through '
      'Google Play.';

  static const String secureBilling = 'Secure Google Play Billing';

  static const String cancelAnytime = 'Cancel anytime';

  static const String dotSeparator = '·';

  // Editor.
  static const String editorTitle = 'Edit Image';

  // Export flow.
  static const String exportImageTitle = 'Export Image';

  static const String exportBackToEditor = 'Back to editor';

  static const String exportFileFormat = 'File Format';

  static const String exportFileName = 'File Name';

  static const String exportFormatGroup = 'File format';

  static const String processingTitle = 'Processing your image';

  static const String processingSubtitle =
      'Please wait while we prepare your image.';

  static const String processingCancel = 'Cancel Processing';

  static const String processingExporting = 'Exporting';

  static const String progressLabel = 'Export progress';

  static const String exportSuccessTitle = 'Image Exported Successfully';

  static const String exportSuccessSubtitle = 'Your image is ready.';

  static const String exportShareImage = 'Share Image';

  static const String exportEditAgain = 'Edit Again';

  static const String exportDone = 'Done';

  static const String editorExport = 'Export';

  static const String editorUndo = 'Undo';

  static const String editorRedo = 'Redo';

  static const String editorFit = 'Fit';

  static const String editorCanvasSuffix = 'editing canvas';

  static String editorCanvasLabel(String fileName) =>
      '$fileName $editorCanvasSuffix';

  static const String resetAdjustment = 'Reset adjustment';

  static const String lockAspectRatio = 'Lock aspect ratio';

  static const String widthShort = 'W';

  static const String heightShort = 'H';

  static const String discardChangesQuestion = 'Discard changes?';

  static const String discardChangesBody = 'Your edits will be lost.';

  static const String discard = 'Discard';
}
