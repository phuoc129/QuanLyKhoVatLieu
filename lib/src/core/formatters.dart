import 'package:intl/intl.dart';

final NumberFormat _moneyVi = NumberFormat.decimalPattern('vi_VN');
final NumberFormat _numberVi = NumberFormat.decimalPattern('vi_VN');

String formatMoney(num value) => '${_moneyVi.format(value)}đ';

String formatNumber(num value) => _numberVi.format(value);
