class ObjectTypes {
  static const String apartment = 'Квартира';
  static const String house = 'Дом';
  static const String commercial = 'Коммерция';

  static const List<String> all = [
    apartment,
    house,
    commercial,
  ];
}

class ObjectStatus {
  static const String active = 'Активен';
  static const String sold = 'Продан';

  static const List<String> all = [
    active,
    sold,
  ];
}

class ClientTypes {
  static const String buyer = 'Покупатель';
  static const String seller = 'Продавец';

  static const List<String> all = [
    buyer,
    seller,
  ];
}

class DealStatus {
  static const String negotiation = 'Переговоры';
  static const String completed = 'Завершена';
  static const String cancelled = 'Отменена';

  static const List<String> all = [
    negotiation,
    completed,
    cancelled,
  ];
}