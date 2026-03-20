class UserRole {
  static const int employee = 0;
  static const int accountant = 1;
  static const int admin = 2;

  static String label(int role) {
    switch (role) {
      case employee:
        return 'Работник';
      case accountant:
        return 'Бухгалтер';
      case admin:
        return 'Администратор';
      default:
        return 'Неизвестно';
    }
  }

  static bool isAtLeastAccountant(int role) => role >= accountant;
}
