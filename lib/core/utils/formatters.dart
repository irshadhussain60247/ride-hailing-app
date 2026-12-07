import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Date, time, distance, and currency formatters.
abstract final class Formatters {
  static String currency(double amount, {String? symbol}) {
    final prefix = symbol ?? AppConstants.currencySymbol;
    return '$prefix${amount.toStringAsFixed(2)}';
  }

  static String etaMinutes(int minutes) {
    if (minutes <= 1) return '1 min';
    if (minutes < 60) return '$minutes mins';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return mins == 0 ? '${hours}h' : '${hours}h ${mins}m';
  }

  static String distanceKm(double km) {
    if (km < 1.0) {
      return '${(km * 1000).round()} m';
    }
    return '${km.toStringAsFixed(1)} km';
  }

  static String timeOfDay(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }

  static String dateTimeShort(DateTime dateTime) {
    return DateFormat('MMM d, hh:mm a').format(dateTime);
  }
}
