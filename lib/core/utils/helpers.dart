import 'package:intl/intl.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class Helpers {
  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static String formatPrice(double price) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return 'PKR ${formatter.format(price)}';
  }

  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  static String getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  static String generateOrderId() {
    final now = DateTime.now();
    return 'B2D${now.millisecondsSinceEpoch.toString().substring(5)}';
  }
}
