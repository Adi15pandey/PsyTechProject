import 'package:intl/intl.dart';

class DateHelper {
  static const List<String> hindiMonths = [
    'जनवरी',
    'फरवरी',
    'मार्च',
    'अप्रैल',
    'मई',
    'जून',
    'जुलाई',
    'अगस्त',
    'सितंबर',
    'अक्टूबर',
    'नवंबर',
    'दिसंबर',
  ];

  static String getHindiDate() {
    final now = DateTime.now();
    final day = now.day;
    final monthName = hindiMonths[now.month - 1];
    return '$day $monthName';
  }

  static String getFormattedDate() {
    final now = DateTime.now();
    return DateFormat('dd MMMM', 'hi').format(now);
  }
}
