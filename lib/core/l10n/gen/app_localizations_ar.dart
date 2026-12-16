// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'فلاتر ستارتر';

  @override
  String get commonRetry => 'حاول مرة أخرى';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonUploading => 'جارٍ الرفع…';

  @override
  String get commonClear => 'مسح';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonShowPassword => 'إظهار كلمة المرور';

  @override
  String get commonHidePassword => 'إخفاء كلمة المرور';

  @override
  String get errorTitle => 'حدث خطأ';

  @override
  String get errorNoConnection =>
      'لا يوجد اتصال بالإنترنت. تحقّق من الشبكة وحاول مرة أخرى.';

  @override
  String get errorTimeout =>
      'استغرق الخادم وقتًا طويلًا للرد. يرجى المحاولة مرة أخرى.';

  @override
  String get errorUnauthorized =>
      'انتهت صلاحية الجلسة. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errorServer => 'حدث خطأ في الخادم. يرجى المحاولة لاحقًا.';

  @override
  String get errorFileTooLarge => 'الملف أكبر من المسموح.';

  @override
  String errorFileTooLargeMax(String max) {
    return 'يجب أن يكون حجم الملف أقل من $max.';
  }

  @override
  String get errorCache => 'تعذّرت قراءة البيانات المحفوظة.';

  @override
  String get errorUnexpected => 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';

  @override
  String get validationRequired => 'هذا الحقل مطلوب';

  @override
  String get validationEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String validationMinLength(int min) {
    String _temp0 = intl.Intl.pluralLogic(
      min,
      locale: localeName,
      other: 'يجب ألا يقل عن $min حرف',
      many: 'يجب ألا يقل عن $min حرفًا',
      few: 'يجب ألا يقل عن $min أحرف',
      two: 'يجب ألا يقل عن حرفين',
      one: 'يجب ألا يقل عن حرف واحد',
    );
    return '$_temp0';
  }

  @override
  String get notFoundTitle => 'الصفحة غير موجودة';

  @override
  String get notFoundMessage => 'الصفحة التي تبحث عنها غير موجودة.';

  @override
  String get notFoundAction => 'العودة إلى الرئيسية';

  @override
  String get splashTagline => 'أساس نظيف لتطبيقك القادم';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get signInSubtitle => 'أدخل بيانات الدخول للمتابعة';

  @override
  String get signInUsernameLabel => 'اسم المستخدم';

  @override
  String get signInUsernameHint => 'أدخل اسم المستخدم';

  @override
  String get signInPasswordLabel => 'كلمة المرور';

  @override
  String get signInPasswordHint => 'أدخل كلمة المرور';

  @override
  String get signInSubmit => 'تسجيل الدخول';

  @override
  String get productsTitle => 'المنتجات';

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج',
      many: '$count منتجًا',
      few: '$count منتجات',
      two: 'منتجان',
      one: 'منتج واحد',
      zero: 'لا توجد منتجات',
    );
    return '$_temp0';
  }

  @override
  String get productsSearchTooltip => 'البحث في المنتجات';

  @override
  String get productsSearchHint => 'ابحث عن منتج';

  @override
  String get productsSearchIdleTitle => 'عمّ تبحث؟';

  @override
  String get productsSearchIdleMessage =>
      'اكتب حرفين على الأقل: اسمًا أو علامة تجارية أو فئة.';

  @override
  String get productsSearchEmptyTitle => 'لا توجد نتائج';

  @override
  String productsSearchEmptyMessage(String query) {
    return 'لا شيء يطابق «$query». جرّب كلمة أخرى.';
  }

  @override
  String productsSearchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: 'لا نتائج',
    );
    return '$_temp0';
  }

  @override
  String get productsEmptyTitle => 'لا توجد منتجات بعد';

  @override
  String get productsEmptyMessage => 'عُد لاحقًا، أو حاول مرة أخرى الآن.';

  @override
  String get productDetailsTitle => 'تفاصيل المنتج';

  @override
  String get productDetailsDescription => 'الوصف';

  @override
  String productDetailsReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييم',
      many: '$count تقييمًا',
      few: '$count تقييمات',
      two: 'تقييمان',
      one: 'تقييم واحد',
      zero: 'لا توجد تقييمات',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAppearanceSection => 'المظهر';

  @override
  String get settingsThemeSystem => 'حسب النظام';

  @override
  String get settingsThemeLight => 'فاتح';

  @override
  String get settingsThemeDark => 'داكن';

  @override
  String get settingsLanguageSection => 'اللغة';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsAccountSection => 'الحساب';

  @override
  String get settingsSignOut => 'تسجيل الخروج';

  @override
  String get settingsSignOutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get settingsSignOutConfirmMessage =>
      'ستحتاج إلى تسجيل الدخول مرة أخرى لعرض المنتجات.';

  @override
  String get commonLoading => 'جارٍ التحميل';

  @override
  String get commonOtpLabel => 'رمز التحقق';

  @override
  String get commonViewFullScreen => 'عرض بملء الشاشة';

  @override
  String get timeJustNow => 'الآن';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      many: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      many: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يوم',
      many: 'منذ $count يومًا',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'أمس',
    );
    return '$_temp0';
  }

  @override
  String get validationPhone => 'أدخل رقم جوال صحيحًا';

  @override
  String get validationMismatch => 'القيمتان غير متطابقتين';

  @override
  String validationMaxLength(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'يجب ألا يزيد عن $max حرف',
      many: 'يجب ألا يزيد عن $max حرفًا',
      few: 'يجب ألا يزيد عن $max أحرف',
      two: 'يجب ألا يزيد عن حرفين',
      one: 'يجب ألا يزيد عن حرف واحد',
    );
    return '$_temp0';
  }

  @override
  String productDetailsImageLabel(int index, int count) {
    return 'الصورة $index من $count';
  }
}
