import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('ur'),
  ];

  static const Map<String, Map<String, String>> _values = {
    'en': {
      'appName': 'Bazaar2Door',
      'tagline': 'Your daily needs at your doorstep',
      'login': 'Login',
      'register': 'Register',
      'logout': 'Logout',
      'email': 'Email',
      'password': 'Password',
      'confirmPassword': 'Confirm Password',
      'fullName': 'Full Name',
      'phone': 'Phone Number',
      'forgotPassword': 'Forgot Password?',
      'dontHaveAccount': "Don't have an account? ",
      'alreadyHaveAccount': 'Already have an account? ',
      'createAccount': 'Create Account',
      'resetPassword': 'Reset Password',
      'sendResetLink': 'Send Reset Link',
      'home': 'Home',
      'categories': 'Categories',
      'cart': 'Cart',
      'orders': 'Orders',
      'profile': 'Profile',
      'searchHint': 'Search products...',
      'featuredProducts': 'Featured Products',
      'allProducts': 'All Products',
      'seeAll': 'See All',
      'addToCart': 'Add to Cart',
      'outOfStock': 'Out of Stock',
      'inStock': 'In Stock',
      'description': 'Description',
      'myCart': 'My Cart',
      'emptyCart': 'Your cart is empty',
      'subtotal': 'Subtotal',
      'deliveryFee': 'Delivery Fee',
      'total': 'Total',
      'proceedToCheckout': 'Proceed to Checkout',
      'checkout': 'Checkout',
      'deliveryAddress': 'Delivery Address',
      'cashOnDelivery': 'Cash on Delivery',
      'placeOrder': 'Place Order',
      'orderSummary': 'Order Summary',
      'myOrders': 'My Orders',
      'trackOrder': 'Track Order',
      'processing': 'Processing',
      'outForDelivery': 'Out for Delivery',
      'delivered': 'Delivered',
      'orderId': 'Order ID',
      'orderDate': 'Order Date',
      'orderTotal': 'Order Total',
      'noOrders': 'No orders yet',
      'myProfile': 'My Profile',
      'editProfile': 'Edit Profile',
      'darkMode': 'Dark Mode',
      'settings': 'Settings',
      'address': 'Address',
      'saveChanges': 'Save Changes',
      'adminDashboard': 'Admin Dashboard',
      'manageProducts': 'Manage Products',
      'manageOrders': 'Manage Orders',
      'manageUsers': 'Users',
      'analytics': 'Analytics',
      'addProduct': 'Add Product',
      'editProduct': 'Edit Product',
      'deleteProduct': 'Delete Product',
      'totalProducts': 'Total Products',
      'totalOrders': 'Total Orders',
      'pendingOrders': 'Pending Orders',
      'totalRevenue': 'Total Revenue',
      'deliveryDashboard': 'Delivery Dashboard',
      'assignedOrders': 'Assigned Orders',
      'viewOnMap': 'View on Map',
      'markDelivered': 'Mark as Delivered',
      'chat': 'Chat',
      'typeMessage': 'Type a message...',
      'send': 'Send',
      'assignDriver': 'Assign Driver',
      'selectDriver': 'Select Driver',
      'updateStatus': 'Update Status',
      'errorGeneral': 'Something went wrong. Please try again.',
      'errorNoInternet': 'No internet connection.',
      'confirm': 'Confirm',
      'cancel': 'Cancel',
      'delete': 'Delete',
      'yes': 'Yes',
      'no': 'No',
      'loading': 'Loading...',
      'retry': 'Retry',
      'pkr': 'PKR',
      'language': 'Language',
      'english': 'English',
      'urdu': 'Urdu',
      'role': 'Role',
      'customer': 'Customer',
      'driver': 'Driver',
      'admin': 'Admin',
    },
    'ur': {
      'appName': 'بازار ٹو ڈور',
      'tagline': 'آپ کی روزمرہ ضروریات آپ کے دروازے پر',
      'login': 'لاگ ان',
      'register': 'رجسٹر کریں',
      'logout': 'لاگ آؤٹ',
      'email': 'ای میل',
      'password': 'پاس ورڈ',
      'confirmPassword': 'پاس ورڈ کی تصدیق',
      'fullName': 'پورا نام',
      'phone': 'فون نمبر',
      'forgotPassword': 'پاس ورڈ بھول گئے؟',
      'dontHaveAccount': 'اکاؤنٹ نہیں ہے؟ ',
      'alreadyHaveAccount': 'پہلے سے اکاؤنٹ ہے؟ ',
      'createAccount': 'اکاؤنٹ بنائیں',
      'resetPassword': 'پاس ورڈ ری سیٹ کریں',
      'sendResetLink': 'ری سیٹ لنک بھیجیں',
      'home': 'ہوم',
      'categories': 'اقسام',
      'cart': 'کارٹ',
      'orders': 'آرڈرز',
      'profile': 'پروفائل',
      'searchHint': 'مصنوعات تلاش کریں...',
      'featuredProducts': 'نمایاں مصنوعات',
      'allProducts': 'تمام مصنوعات',
      'seeAll': 'سب دیکھیں',
      'addToCart': 'کارٹ میں شامل کریں',
      'outOfStock': 'اسٹاک میں نہیں',
      'inStock': 'اسٹاک میں ہے',
      'description': 'تفصیل',
      'myCart': 'میرا کارٹ',
      'emptyCart': 'آپ کا کارٹ خالی ہے',
      'subtotal': 'ذیلی کل',
      'deliveryFee': 'ڈیلیوری فیس',
      'total': 'کل',
      'proceedToCheckout': 'چیک آؤٹ کریں',
      'checkout': 'چیک آؤٹ',
      'deliveryAddress': 'ڈیلیوری کا پتہ',
      'cashOnDelivery': 'ادائیگی بوقت ڈیلیوری',
      'placeOrder': 'آرڈر دیں',
      'orderSummary': 'آرڈر کا خلاصہ',
      'myOrders': 'میرے آرڈرز',
      'trackOrder': 'آرڈر ٹریک کریں',
      'processing': 'پروسیسنگ',
      'outForDelivery': 'ڈیلیوری پر',
      'delivered': 'پہنچا دیا گیا',
      'orderId': 'آرڈر آئی ڈی',
      'orderDate': 'آرڈر کی تاریخ',
      'orderTotal': 'آرڈر کل',
      'noOrders': 'ابھی تک کوئی آرڈر نہیں',
      'myProfile': 'میرا پروفائل',
      'editProfile': 'پروفائل ترمیم کریں',
      'darkMode': 'ڈارک موڈ',
      'settings': 'ترتیبات',
      'address': 'پتہ',
      'saveChanges': 'تبدیلیاں محفوظ کریں',
      'adminDashboard': 'ایڈمن ڈیش بورڈ',
      'manageProducts': 'مصنوعات کا انتظام',
      'manageOrders': 'آرڈرز کا انتظام',
      'manageUsers': 'صارفین',
      'analytics': 'تجزیات',
      'addProduct': 'مصنوعہ شامل کریں',
      'editProduct': 'مصنوعہ ترمیم کریں',
      'deleteProduct': 'مصنوعہ حذف کریں',
      'totalProducts': 'کل مصنوعات',
      'totalOrders': 'کل آرڈرز',
      'pendingOrders': 'زیر التواء آرڈرز',
      'totalRevenue': 'کل آمدنی',
      'deliveryDashboard': 'ڈیلیوری ڈیش بورڈ',
      'assignedOrders': 'تفویض شدہ آرڈرز',
      'viewOnMap': 'نقشے پر دیکھیں',
      'markDelivered': 'ڈیلیور شدہ نشان لگائیں',
      'chat': 'چیٹ',
      'typeMessage': 'پیغام لکھیں...',
      'send': 'بھیجیں',
      'assignDriver': 'ڈرائیور تفویض کریں',
      'selectDriver': 'ڈرائیور منتخب کریں',
      'updateStatus': 'اسٹیٹس اپڈیٹ کریں',
      'errorGeneral': 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔',
      'errorNoInternet': 'انٹرنیٹ کنکشن نہیں۔',
      'confirm': 'تصدیق کریں',
      'cancel': 'منسوخ کریں',
      'delete': 'حذف کریں',
      'yes': 'ہاں',
      'no': 'نہیں',
      'loading': 'لوڈ ہو رہا ہے...',
      'retry': 'دوبارہ کوشش کریں',
      'pkr': 'روپے',
      'language': 'زبان',
      'english': 'انگریزی',
      'urdu': 'اردو',
      'role': 'کردار',
      'customer': 'گاہک',
      'driver': 'ڈرائیور',
      'admin': 'ایڈمن',
    },
  };

  String get(String key) {
    return _values[locale.languageCode]?[key] ??
        _values['en']![key] ??
        key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'ur'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
