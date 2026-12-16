import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('gu')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Shree Lauva Patel Samaj - Thorala'**
  String get appTitle;

  /// No description provided for @appShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Shree Lauva Patel Samaj'**
  String get appShortTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Unity, Service & Culture'**
  String get appTagline;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @aboutSamaj.
  ///
  /// In en, this message translates to:
  /// **'About Samaj'**
  String get aboutSamaj;

  /// No description provided for @committeeTeam.
  ///
  /// In en, this message translates to:
  /// **'Committee Team'**
  String get committeeTeam;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @vadiDetails.
  ///
  /// In en, this message translates to:
  /// **'Vadi Details'**
  String get vadiDetails;

  /// No description provided for @donations.
  ///
  /// In en, this message translates to:
  /// **'Donations'**
  String get donations;

  /// No description provided for @incomeExpense.
  ///
  /// In en, this message translates to:
  /// **'Income & Expense'**
  String get incomeExpense;

  /// No description provided for @notices.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get notices;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @adminPanel.
  ///
  /// In en, this message translates to:
  /// **'Admin Panel'**
  String get adminPanel;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreTitle;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @gujarati.
  ///
  /// In en, this message translates to:
  /// **'ગુજરાતી'**
  String get gujarati;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @currentLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get currentLanguageLabel;

  /// No description provided for @latestNotices.
  ///
  /// In en, this message translates to:
  /// **'Latest Notices'**
  String get latestNotices;

  /// No description provided for @quickMenu.
  ///
  /// In en, this message translates to:
  /// **'Quick Menu'**
  String get quickMenu;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @noDataYet.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get noDataYet;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @filterByYear.
  ///
  /// In en, this message translates to:
  /// **'Filter by Year'**
  String get filterByYear;

  /// No description provided for @allYears.
  ///
  /// In en, this message translates to:
  /// **'All Years'**
  String get allYears;

  /// No description provided for @totalDonations.
  ///
  /// In en, this message translates to:
  /// **'Total Donations'**
  String get totalDonations;

  /// No description provided for @totalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncome;

  /// No description provided for @totalExpense.
  ///
  /// In en, this message translates to:
  /// **'Total Expense'**
  String get totalExpense;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance'**
  String get currentBalance;

  /// No description provided for @monthlyReport.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthlyReport;

  /// No description provided for @yearlyReport.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearlyReport;

  /// No description provided for @currentCommittee.
  ///
  /// In en, this message translates to:
  /// **'Current Committee'**
  String get currentCommittee;

  /// No description provided for @pastCommittees.
  ///
  /// In en, this message translates to:
  /// **'Past Committees'**
  String get pastCommittees;

  /// No description provided for @upcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Events'**
  String get upcomingEvents;

  /// No description provided for @pastEvents.
  ///
  /// In en, this message translates to:
  /// **'Past Events'**
  String get pastEvents;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @openMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get openMaps;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @historyTimeline.
  ///
  /// In en, this message translates to:
  /// **'History Timeline'**
  String get historyTimeline;

  /// No description provided for @mission.
  ///
  /// In en, this message translates to:
  /// **'Mission'**
  String get mission;

  /// No description provided for @rulesBylaws.
  ///
  /// In en, this message translates to:
  /// **'Rules & Bylaws'**
  String get rulesBylaws;

  /// No description provided for @bookingRules.
  ///
  /// In en, this message translates to:
  /// **'Booking Rules'**
  String get bookingRules;

  /// No description provided for @charges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get charges;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @contactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact Person'**
  String get contactPerson;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get aboutApp;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @adminLogin.
  ///
  /// In en, this message translates to:
  /// **'Admin Login'**
  String get adminLogin;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @previewModeBanner.
  ///
  /// In en, this message translates to:
  /// **'Preview Mode: Showing offline Gujarati sample data. Connect Firebase later for live cloud updates.'**
  String get previewModeBanner;

  /// No description provided for @step3ReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Step 3 Ready: Theme, Gujarati default & localization are working!'**
  String get step3ReadyMessage;

  /// No description provided for @bannerWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Shree Lauva Patel Samaj - Thorala'**
  String get bannerWelcomeTitle;

  /// No description provided for @bannerWelcomeSub.
  ///
  /// In en, this message translates to:
  /// **'Digital hub for community unity, heritage & transparency'**
  String get bannerWelcomeSub;

  /// No description provided for @bannerVadiTitle.
  ///
  /// In en, this message translates to:
  /// **'Samaj Vadi & Community Hall'**
  String get bannerVadiTitle;

  /// No description provided for @bannerVadiSub.
  ///
  /// In en, this message translates to:
  /// **'Hall booking rules, facilities & contact details'**
  String get bannerVadiSub;

  /// No description provided for @bannerFinanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Transparent Donations & Accounts'**
  String get bannerFinanceTitle;

  /// No description provided for @bannerFinanceSub.
  ///
  /// In en, this message translates to:
  /// **'Full record of community donations, income & expenses'**
  String get bannerFinanceSub;

  /// No description provided for @sampleNoticeOne.
  ///
  /// In en, this message translates to:
  /// **'Annual Samaj Snehmilan & Scholarship Distribution program will be held soon at Thorala Vadi.'**
  String get sampleNoticeOne;

  /// No description provided for @sampleNoticeTwo.
  ///
  /// In en, this message translates to:
  /// **'Members are requested to keep the Vadi campus clean during family functions.'**
  String get sampleNoticeTwo;

  /// No description provided for @sampleNoticeThree.
  ///
  /// In en, this message translates to:
  /// **'All Samaj donation and expense records are updated transparently every month.'**
  String get sampleNoticeThree;

  /// No description provided for @comingInNextStep.
  ///
  /// In en, this message translates to:
  /// **'This section will be built in the next step with full details and live Firestore support.'**
  String get comingInNextStep;

  /// No description provided for @village.
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get village;

  /// No description provided for @termYear.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get termYear;

  /// No description provided for @noPhoneAvailable.
  ///
  /// In en, this message translates to:
  /// **'Phone number not available'**
  String get noPhoneAvailable;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open link on this device'**
  String get couldNotOpenLink;

  /// No description provided for @eventDetails.
  ///
  /// In en, this message translates to:
  /// **'Event Details'**
  String get eventDetails;

  /// No description provided for @place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get place;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @noUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events'**
  String get noUpcomingEvents;

  /// No description provided for @noPastEvents.
  ///
  /// In en, this message translates to:
  /// **'No past events'**
  String get noPastEvents;

  /// No description provided for @photoGallery.
  ///
  /// In en, this message translates to:
  /// **'Photo Gallery'**
  String get photoGallery;

  /// No description provided for @swipeToView.
  ///
  /// In en, this message translates to:
  /// **'Swipe left or right to view photos'**
  String get swipeToView;

  /// No description provided for @callToBook.
  ///
  /// In en, this message translates to:
  /// **'Call for Booking'**
  String get callToBook;

  /// No description provided for @searchDonorsHint.
  ///
  /// In en, this message translates to:
  /// **'Search donor name or purpose...'**
  String get searchDonorsHint;

  /// No description provided for @donorName.
  ///
  /// In en, this message translates to:
  /// **'Donor Name'**
  String get donorName;

  /// No description provided for @purpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get purpose;

  /// No description provided for @donorsCount.
  ///
  /// In en, this message translates to:
  /// **'Donors'**
  String get donorsCount;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @netBalance.
  ///
  /// In en, this message translates to:
  /// **'Net Balance'**
  String get netBalance;

  /// No description provided for @incomeVsExpense.
  ///
  /// In en, this message translates to:
  /// **'Income vs Expense'**
  String get incomeVsExpense;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @allMonths.
  ///
  /// In en, this message translates to:
  /// **'All Months'**
  String get allMonths;

  /// No description provided for @publishedOn.
  ///
  /// In en, this message translates to:
  /// **'Published on'**
  String get publishedOn;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @officeAddress.
  ///
  /// In en, this message translates to:
  /// **'Samaj Office / Vadi Address'**
  String get officeAddress;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send Email'**
  String get sendEmail;

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// No description provided for @appInfoSection.
  ///
  /// In en, this message translates to:
  /// **'Application Info'**
  String get appInfoSection;

  /// No description provided for @offlineCacheNote.
  ///
  /// In en, this message translates to:
  /// **'Firestore offline cache keeps recently viewed data available without internet.'**
  String get offlineCacheNote;

  /// No description provided for @adminAccess.
  ///
  /// In en, this message translates to:
  /// **'Committee Admin Access'**
  String get adminAccess;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Admin Email'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Committee admins can sign in with their registered Firebase Email & Password.'**
  String get signInSubtitle;

  /// No description provided for @notAuthorizedAdmin.
  ///
  /// In en, this message translates to:
  /// **'This account is not listed in the Firestore \'admins\' collection.'**
  String get notAuthorizedAdmin;

  /// No description provided for @firebaseNotConnectedAdmin.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not connected yet. Complete Step 2 (FlutterFire CLI) to enable Admin login and live cloud editing.'**
  String get firebaseNotConnectedAdmin;

  /// No description provided for @addRecord.
  ///
  /// In en, this message translates to:
  /// **'Add New'**
  String get addRecord;

  /// No description provided for @editRecord.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editRecord;

  /// No description provided for @deleteRecord.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteRecord;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDelete;

  /// No description provided for @confirmDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this item?'**
  String get confirmDeleteMsg;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @savedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved successfully'**
  String get savedSuccess;

  /// No description provided for @deletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Deleted successfully'**
  String get deletedSuccess;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @titleGu.
  ///
  /// In en, this message translates to:
  /// **'Title (Gujarati)'**
  String get titleGu;

  /// No description provided for @titleEn.
  ///
  /// In en, this message translates to:
  /// **'Title (English)'**
  String get titleEn;

  /// No description provided for @descriptionGu.
  ///
  /// In en, this message translates to:
  /// **'Description (Gujarati)'**
  String get descriptionGu;

  /// No description provided for @descriptionEn.
  ///
  /// In en, this message translates to:
  /// **'Description (English)'**
  String get descriptionEn;

  /// No description provided for @nameGu.
  ///
  /// In en, this message translates to:
  /// **'Name (Gujarati)'**
  String get nameGu;

  /// No description provided for @nameEn.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get nameEn;

  /// No description provided for @roleGu.
  ///
  /// In en, this message translates to:
  /// **'Role (Gujarati)'**
  String get roleGu;

  /// No description provided for @roleEn.
  ///
  /// In en, this message translates to:
  /// **'Role (English)'**
  String get roleEn;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get amountLabel;

  /// No description provided for @imageUrl.
  ///
  /// In en, this message translates to:
  /// **'Image URL (Google Drive / Cloudinary)'**
  String get imageUrl;

  /// No description provided for @imageUrlsComma.
  ///
  /// In en, this message translates to:
  /// **'Photo URLs (comma-separated)'**
  String get imageUrlsComma;

  /// No description provided for @mapLink.
  ///
  /// In en, this message translates to:
  /// **'Google Maps URL'**
  String get mapLink;

  /// No description provided for @isCurrentMember.
  ///
  /// In en, this message translates to:
  /// **'Current Committee Member'**
  String get isCurrentMember;

  /// No description provided for @isUpcomingEvent.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Event'**
  String get isUpcomingEvent;

  /// No description provided for @recordType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get recordType;

  /// No description provided for @manageAbout.
  ///
  /// In en, this message translates to:
  /// **'Samaj Info & History'**
  String get manageAbout;

  /// No description provided for @manageTeam.
  ///
  /// In en, this message translates to:
  /// **'Committee Team'**
  String get manageTeam;

  /// No description provided for @manageEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get manageEvents;

  /// No description provided for @manageGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get manageGallery;

  /// No description provided for @manageVadi.
  ///
  /// In en, this message translates to:
  /// **'Vadi Details'**
  String get manageVadi;

  /// No description provided for @manageDonations.
  ///
  /// In en, this message translates to:
  /// **'Donations'**
  String get manageDonations;

  /// No description provided for @manageFinance.
  ///
  /// In en, this message translates to:
  /// **'Income & Expense'**
  String get manageFinance;

  /// No description provided for @manageNotices.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get manageNotices;

  /// No description provided for @booking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get booking;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @communitySections.
  ///
  /// In en, this message translates to:
  /// **'All Samaj Options'**
  String get communitySections;

  /// No description provided for @latestNews.
  ///
  /// In en, this message translates to:
  /// **'Latest News & Notices'**
  String get latestNews;

  /// No description provided for @quickServices.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get quickServices;

  /// No description provided for @newBadge.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get newBadge;

  /// No description provided for @samajHighlights.
  ///
  /// In en, this message translates to:
  /// **'Community Highlights'**
  String get samajHighlights;

  /// No description provided for @needHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Need Vadi Booking or Help?'**
  String get needHelpTitle;

  /// No description provided for @needHelpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Contact committee or check Samaj office details'**
  String get needHelpSubtitle;

  /// No description provided for @homeBhavanTitle.
  ///
  /// In en, this message translates to:
  /// **'Samaj Bhavan & Vadi, Thorala'**
  String get homeBhavanTitle;

  /// No description provided for @homeBhavanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Home for community events & unity'**
  String get homeBhavanSubtitle;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @villageName.
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get villageName;

  /// No description provided for @bloodGroupOptional.
  ///
  /// In en, this message translates to:
  /// **'Blood Group (Optional)'**
  String get bloodGroupOptional;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (Optional)'**
  String get emailOptional;

  /// No description provided for @photoUrlOptional.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo URL (Optional)'**
  String get photoUrlOptional;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @myAccountSection.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get myAccountSection;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get myBookings;

  /// No description provided for @myBookingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View or request Vadi bookings'**
  String get myBookingsSubtitle;

  /// No description provided for @familyMembers.
  ///
  /// In en, this message translates to:
  /// **'Family Members'**
  String get familyMembers;

  /// No description provided for @familyMembersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add and manage your family list'**
  String get familyMembersSubtitle;

  /// No description provided for @addBooking.
  ///
  /// In en, this message translates to:
  /// **'Add Booking Request'**
  String get addBooking;

  /// No description provided for @bookingPurpose.
  ///
  /// In en, this message translates to:
  /// **'Event / Purpose'**
  String get bookingPurpose;

  /// No description provided for @hallSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Hall / Section'**
  String get hallSectionLabel;

  /// No description provided for @bookingStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get bookingStatusConfirmed;

  /// No description provided for @bookingStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get bookingStatusPending;

  /// No description provided for @noBookingsYet.
  ///
  /// In en, this message translates to:
  /// **'No bookings added yet'**
  String get noBookingsYet;

  /// No description provided for @addFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Add Family Member'**
  String get addFamilyMember;

  /// No description provided for @relationLabel.
  ///
  /// In en, this message translates to:
  /// **'Relation (e.g. Spouse, Son, Father)'**
  String get relationLabel;

  /// No description provided for @noFamilyMembersYet.
  ///
  /// In en, this message translates to:
  /// **'No family members added yet'**
  String get noFamilyMembersYet;

  /// No description provided for @notificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSection;

  /// No description provided for @allNotifications.
  ///
  /// In en, this message translates to:
  /// **'All Notifications'**
  String get allNotifications;

  /// No description provided for @allNotificationsSub.
  ///
  /// In en, this message translates to:
  /// **'Turn all app notifications on or off'**
  String get allNotificationsSub;

  /// No description provided for @eventNotifications.
  ///
  /// In en, this message translates to:
  /// **'Event Alerts'**
  String get eventNotifications;

  /// No description provided for @noticeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Samaj Notices'**
  String get noticeNotifications;

  /// No description provided for @bookingNotifications.
  ///
  /// In en, this message translates to:
  /// **'Booking Updates'**
  String get bookingNotifications;

  /// No description provided for @fontSizeSection.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get fontSizeSection;

  /// No description provided for @fontScaleSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get fontScaleSmall;

  /// No description provided for @fontScaleNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get fontScaleNormal;

  /// No description provided for @fontScaleLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get fontScaleLarge;

  /// No description provided for @fontScaleExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra Large'**
  String get fontScaleExtraLarge;

  /// No description provided for @fontPreviewText.
  ///
  /// In en, this message translates to:
  /// **'Shree Lauva Patel Samaj Thorala — Easy to read text'**
  String get fontPreviewText;

  /// No description provided for @appMoreSection.
  ///
  /// In en, this message translates to:
  /// **'App & Legal'**
  String get appMoreSection;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get shareApp;

  /// No description provided for @shareAppSub.
  ///
  /// In en, this message translates to:
  /// **'Invite Samaj families to join the app'**
  String get shareAppSub;

  /// No description provided for @shareAppMessage.
  ///
  /// In en, this message translates to:
  /// **'Download the official Shree Lauva Patel Samaj Thorala app for community news, events, Vadi booking, and transparent donation updates.'**
  String get shareAppMessage;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Invite message copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get rateApp;

  /// No description provided for @rateAppSub.
  ///
  /// In en, this message translates to:
  /// **'Share your feedback with the committee'**
  String get rateAppSub;

  /// No description provided for @rateAppQuestion.
  ///
  /// In en, this message translates to:
  /// **'How was your experience with our Samaj app?'**
  String get rateAppQuestion;

  /// No description provided for @thankYouRating.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your rating!'**
  String get thankYouRating;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicySub.
  ///
  /// In en, this message translates to:
  /// **'How your data & privacy are protected'**
  String get privacyPolicySub;

  /// No description provided for @privacyPolicyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: December 2026'**
  String get privacyPolicyUpdated;

  /// No description provided for @privacyPolicyContent.
  ///
  /// In en, this message translates to:
  /// **'1. Personal Profile Data:\nYour name, mobile number, village, optional blood group, optional email, and family member entries are stored safely on your own device.\n\n2. Community Data & Security:\nEvents, notices, Vadi details, donations, and accounts are served securely through Google Firebase. Members can browse freely without mandatory login.\n\n3. External Actions:\nCall, WhatsApp, and Google Maps buttons only launch standard apps on your device when tapped by you.\n\n4. Questions:\nFor any privacy or account query, please reach out through the Contact Us section.'**
  String get privacyPolicyContent;

  /// No description provided for @notificationsNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get notificationsNew;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @allCaughtUpTitle.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up'**
  String get allCaughtUpTitle;

  /// No description provided for @noEarlierNotifications.
  ///
  /// In en, this message translates to:
  /// **'No earlier notifications yet'**
  String get noEarlierNotifications;

  /// No description provided for @viewEarlierNotifications.
  ///
  /// In en, this message translates to:
  /// **'View Earlier'**
  String get viewEarlierNotifications;

  /// No description provided for @allMarkedReadSnack.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read'**
  String get allMarkedReadSnack;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'gu'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
