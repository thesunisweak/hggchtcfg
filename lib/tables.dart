class Tables {
  // ---------- Table names ----------
  static const String objects = 'objects';
  static const String clients = 'clients';
  static const String deals = 'deals';
  static const String notes = 'notes';
  static const String users = 'users';
}

class ObjectFields {
  static const String id = 'id';
  static const String address = 'address';
  static const String price = 'price';
  static const String type = 'type';
  static const String status = 'status';
  static const String photos = 'photos';       // ← ДОБАВЛЕНО
  static const String district = 'district';   // ← ДОБАВЛЕНО
}

class ClientFields {
  static const String id = 'id';
  static const String name = 'name';
  static const String phone = 'phone';
  static const String email = 'email';
  static const String type = 'type';
  static const String isVip = 'isVip'; // используется в модели и будет в таблице
  // Поля notes и objectIds НЕ хранятся в таблице clients — они вынесены в отдельные сущности или JSON-поля при необходимости
}

class DealFields {
  static const String id = 'id';
  static const String clientId = 'clientId';
  static const String objectId = 'objectId';
  static const String status = 'status';
  static const String date = 'date';
  static const String commission = 'commission';
  static const String reminder = 'reminder'; // ← ДОБАВЛЕНО
}

class NoteFields {
  static const String id = 'id';
  static const String text = 'text';
  static const String date = 'date';
  static const String objectId = 'object_id';   // snake_case для внешних ключей — допустимо
  static const String clientId = 'client_id';
  static const String dealId = 'deal_id';
  static const String category = 'category';
  static const String reminder = 'reminder';
}

class UserFields {
  static const String id = 'id';
  static const String username = 'username';
  static const String password = 'password';
  static const String role = 'role'; // admin / realtor
}