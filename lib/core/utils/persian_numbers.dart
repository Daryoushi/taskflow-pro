String toPersianDigits(Object value) {
  const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  var out = value.toString();
  for (var i = 0; i < english.length; i++) {
    out = out.replaceAll(english[i], persian[i]);
  }
  return out;
}

String formatTimePersian(DateTime dateTime) {
  final hour = dateTime.hour.toString().padLeft(2, '0');
  final minute = dateTime.minute.toString().padLeft(2, '0');
  return toPersianDigits('$hour:$minute');
}
