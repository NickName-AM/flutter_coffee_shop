/// Shared inline-validation helpers for the auth forms.
library;

final _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

bool isValidEmail(String value) => _emailPattern.hasMatch(value.trim());
