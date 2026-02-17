import 'package:intl/intl.dart';

String formatDateKey(DateTime date) {
  return DateFormat('yyyy-MM-dd').format(date);
}
