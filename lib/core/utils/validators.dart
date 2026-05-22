/// Input validators for forms.
class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    if (value.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) return 'Username is required';
    final regex = RegExp(r'^[a-zA-Z0-9_]{3,20}$');
    if (!regex.hasMatch(value.trim())) {
      return 'Username: 3-20 chars, letters, numbers, underscores only';
    }
    return null;
  }

  static String? url(String? value) {
    if (value == null || value.trim().isEmpty) return 'URL is required';
    final regex = RegExp(
      r'^https?:\/\/([\w-]+\.)+[\w-]+(\/[\w\-._~:/?#\[\]@!$&()*+,;=%]*)?$',
    );
    if (!regex.hasMatch(value.trim())) return 'Enter a valid URL';
    return null;
  }

  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required';
    return null;
  }

  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) return 'Price is required';
    final price = double.tryParse(value.trim());
    if (price == null || price < 0) return 'Enter a valid price';
    return null;
  }
}
