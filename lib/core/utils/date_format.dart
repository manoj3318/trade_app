String _two(int v) => v.toString().padLeft(2, '0');

/// `10 Dec 2026, 19:42:05` without pulling in package:intl.
String formatDateTime(DateTime t) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${t.day} ${months[t.month - 1]} ${t.year}, '
      '${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)}';
}
