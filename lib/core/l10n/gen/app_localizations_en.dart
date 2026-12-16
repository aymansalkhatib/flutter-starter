// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flutter Starter';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonUploading => 'Uploading…';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorNoConnection =>
      'No internet connection. Check your network and try again.';

  @override
  String get errorTimeout =>
      'The server took too long to respond. Please try again.';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorServer =>
      'Something went wrong on our side. Please try again later.';

  @override
  String get errorFileTooLarge => 'The file is too large.';

  @override
  String errorFileTooLargeMax(String max) {
    return 'The file must be smaller than $max.';
  }

  @override
  String get errorCache => 'Saved data could not be read.';

  @override
  String get errorUnexpected => 'Something went wrong. Please try again.';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationEmail => 'Enter a valid email address';

  @override
  String validationMinLength(int min) {
    String _temp0 = intl.Intl.pluralLogic(
      min,
      locale: localeName,
      other: 'Must be at least $min characters',
      one: 'Must be at least 1 character',
    );
    return '$_temp0';
  }

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage => 'The page you are looking for does not exist.';

  @override
  String get notFoundAction => 'Go to home';

  @override
  String get splashTagline => 'A clean foundation for your next app';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle => 'Enter your credentials to continue';

  @override
  String get signInUsernameLabel => 'Username';

  @override
  String get signInUsernameHint => 'Enter your username';

  @override
  String get signInPasswordLabel => 'Password';

  @override
  String get signInPasswordHint => 'Enter your password';

  @override
  String get signInSubmit => 'Sign in';

  @override
  String get productsTitle => 'Products';

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
      zero: 'No products',
    );
    return '$_temp0';
  }

  @override
  String get productsSearchTooltip => 'Search products';

  @override
  String get productsSearchHint => 'Search products';

  @override
  String get productsSearchIdleTitle => 'What are you looking for?';

  @override
  String get productsSearchIdleMessage =>
      'Type at least 2 letters: a name, a brand or a category.';

  @override
  String get productsSearchEmptyTitle => 'No results';

  @override
  String productsSearchEmptyMessage(String query) {
    return 'Nothing matches “$query”. Try another word.';
  }

  @override
  String productsSearchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get productsEmptyTitle => 'No products yet';

  @override
  String get productsEmptyMessage => 'Check back later, or try again now.';

  @override
  String get productDetailsTitle => 'Product details';

  @override
  String get productDetailsDescription => 'Description';

  @override
  String productDetailsReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
      zero: 'No reviews',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutConfirmTitle => 'Sign out?';

  @override
  String get settingsSignOutConfirmMessage =>
      'You will need to sign in again to see your products.';

  @override
  String get commonLoading => 'Loading';

  @override
  String get commonOtpLabel => 'Verification code';

  @override
  String get commonViewFullScreen => 'View full screen';

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'Yesterday',
    );
    return '$_temp0';
  }

  @override
  String get validationPhone => 'Enter a valid phone number';

  @override
  String get validationMismatch => 'The values do not match';

  @override
  String validationMaxLength(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Must be at most $max characters',
      one: 'Must be at most 1 character',
    );
    return '$_temp0';
  }

  @override
  String productDetailsImageLabel(int index, int count) {
    return 'Image $index of $count';
  }
}
