class Validators {
  static String? required(String? value, [String label = 'Այս դաշտը']) =>
      value == null || value.trim().isEmpty ? '$label պարտադիր է' : null;
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Մուտքագրեք էլ. հասցեն';
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())
        ? null
        : 'Մուտքագրեք վավեր էլ. հասցե';
  }

  static String? password(String? value) => value == null || value.length < 6
      ? 'Գաղտնաբառը պետք է լինի առնվազն 6 նիշ'
      : null;
}
