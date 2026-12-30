/// [text] as an address to send to; null when it can't be one. The server
/// has the last word.
String? emailAddress(String text) {
  final email = text
      // Come along when an address is copied out of Hebrew text.
      .replaceAll(RegExp('[\u200e\u200f\u202a-\u202e\u2066-\u2069\ufeff]'), '')
      .trim();
  return _shape.hasMatch(email) && email.length <= 254 ? email : null;
}

final _shape = RegExp(r'^[^\s@<>()",;:\\\[\]]+@[^\s@.]+(\.[^\s@.]+)+$');

/// What [email] was likely meant to be; null for one with no known slip.
String? likelyMeant(String email) {
  final at = email.lastIndexOf('@');
  final domain = _slips[email.substring(at + 1).toLowerCase()];
  return domain == null ? null : '${email.substring(0, at + 1)}$domain';
}

const _slips = {
  'gmial.com': 'gmail.com',
  'gmai.com': 'gmail.com',
  'gmal.com': 'gmail.com',
  'gmail.con': 'gmail.com',
  'gmail.co': 'gmail.com',
  'gamil.com': 'gmail.com',
  'gnail.com': 'gmail.com',
  'hotmial.com': 'hotmail.com',
  'hotmail.con': 'hotmail.com',
  'yaho.com': 'yahoo.com',
  'yahoo.con': 'yahoo.com',
  'outlok.com': 'outlook.com',
  'outlook.con': 'outlook.com',
  'iclod.com': 'icloud.com',
  'icloud.con': 'icloud.com',
};
