import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:realestatepro/database/tables.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // ---------- DB INIT ----------
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('realtor.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 2, // ⚠️ Повышаем версию для миграции!
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Миграция: добавление новых колонок
          await db.execute('ALTER TABLE ${Tables.objects} ADD COLUMN ${ObjectFields.photos} TEXT');
          await db.execute('ALTER TABLE ${Tables.objects} ADD COLUMN ${ObjectFields.district} TEXT');
          await db.execute('ALTER TABLE ${Tables.clients} ADD COLUMN ${ClientFields.isVip} INTEGER DEFAULT 0');
          await db.execute('ALTER TABLE ${Tables.deals} ADD COLUMN ${DealFields.reminder} TEXT');
          await db.execute('ALTER TABLE ${Tables.users} ADD COLUMN isActive INTEGER DEFAULT 1');
        }
      },
    );
  }

  // ---------- CREATE TABLES ----------
  Future<void> _createDB(Database db, int version) async {
    // Objects
    await db.execute('''
      CREATE TABLE ${Tables.objects} (
        ${ObjectFields.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${ObjectFields.address} TEXT NOT NULL,
        ${ObjectFields.price} INTEGER NOT NULL,
        ${ObjectFields.type} TEXT NOT NULL,
        ${ObjectFields.status} TEXT NOT NULL,
        ${ObjectFields.photos} TEXT,
        ${ObjectFields.district} TEXT
      )
    ''');

    // Clients
    await db.execute('''
      CREATE TABLE ${Tables.clients} (
        ${ClientFields.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${ClientFields.name} TEXT NOT NULL,
        ${ClientFields.phone} TEXT NOT NULL,
        ${ClientFields.email} TEXT NOT NULL,
        ${ClientFields.type} TEXT NOT NULL,
        ${ClientFields.isVip} INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Deals
    await db.execute('''
      CREATE TABLE ${Tables.deals} (
        ${DealFields.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DealFields.objectId} INTEGER NOT NULL,
        ${DealFields.clientId} INTEGER NOT NULL,
        ${DealFields.status} TEXT NOT NULL,
        ${DealFields.date} TEXT NOT NULL,
        ${DealFields.commission} REAL NOT NULL,
        ${DealFields.reminder} TEXT
      )
    ''');

    // Notes
    await db.execute('''
      CREATE TABLE ${Tables.notes} (
        ${NoteFields.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${NoteFields.text} TEXT NOT NULL,
        ${NoteFields.date} TEXT,
        ${NoteFields.objectId} INTEGER,
        ${NoteFields.clientId} INTEGER,
        ${NoteFields.dealId} INTEGER,
        ${NoteFields.category} TEXT,
        ${NoteFields.reminder} TEXT
      )
    ''');

    // Users
    await db.execute('''
      CREATE TABLE ${Tables.users} (
        ${UserFields.id} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${UserFields.username} TEXT NOT NULL UNIQUE,
        ${UserFields.password} TEXT NOT NULL,
        ${UserFields.role} TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');
  }

  // ---------- USERS CRUD ----------
  Future<int> insertUser(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(Tables.users, data);
  }

  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    final db = await database;
    final result = await db.query(
      Tables.users,
      where: '${UserFields.username} = ?',
      whereArgs: [username],
    );
    if (result.isNotEmpty) return result.first;
    return null;
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query(Tables.users);
  }

  Future<int> updateUser(Map<String, dynamic> data, int id) async {
    final db = await database;
    return await db.update(
      Tables.users,
      data,
      where: '${UserFields.id} = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteUser(int id) async {
    return deleteRow(Tables.users, UserFields.id, id);
  }

  Future<bool> validateUser(String username, String password) async {
    final user = await getUserByUsername(username);
    if (user == null) return false;
    return user[UserFields.password] == password && (user['isActive'] as int?) == 1;
  }

  // ---------- OBJECTS CRUD ----------
  Future<int> insertObject(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(Tables.objects, data);
  }

  Future<List<Map<String, dynamic>>> getObjects() async {
    final db = await database;
    return await db.query(Tables.objects, orderBy: '${ObjectFields.id} DESC');
  }

  Future<int> updateObject(Map<String, dynamic> data, int id) async {
    final db = await database;
    return await db.update(
      Tables.objects,
      data,
      where: '${ObjectFields.id} = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteObject(int id) async {
    return deleteRow(Tables.objects, ObjectFields.id, id);
  }

  // ---------- CLIENTS CRUD ----------
  Future<int> insertClient(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(Tables.clients, data);
  }

  Future<List<Map<String, dynamic>>> getClients() async {
    final db = await database;
    return await db.query(Tables.clients, orderBy: '${ClientFields.id} DESC');
  }

  Future<int> updateClient(Map<String, dynamic> data, int id) async {
    final db = await database;
    return await db.update(
      Tables.clients,
      data,
      where: '${ClientFields.id} = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteClient(int id) async {
    return deleteRow(Tables.clients, ClientFields.id, id);
  }

  // ---------- DEALS CRUD ----------
  Future<int> insertDeal(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(Tables.deals, data);
  }

  Future<List<Map<String, dynamic>>> getDeals() async {
    final db = await database;
    return await db.query(Tables.deals, orderBy: '${DealFields.id} DESC');
  }

  Future<int> updateDeal(Map<String, dynamic> data, int id) async {
    final db = await database;
    return await db.update(
      Tables.deals,
      data,
      where: '${DealFields.id} = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteDeal(int id) async {
    return deleteRow(Tables.deals, DealFields.id, id);
  }

  // ---------- NOTES CRUD ----------
  Future<int> insertNote(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(Tables.notes, data);
  }

  Future<List<Map<String, dynamic>>> getNotes() async {
    final db = await database;
    return await db.query(Tables.notes, orderBy: '${NoteFields.id} DESC');
  }

  Future<int> updateNote(Map<String, dynamic> data, int id) async {
    final db = await database;
    return await db.update(
      Tables.notes,
      data,
      where: '${NoteFields.id} = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteNote(int id) async {
    return deleteRow(Tables.notes, NoteFields.id, id);
  }

  // ---------- HELPER ----------
  Future<int> deleteRow(String table, String idField, int id) async {
    final db = await database;
    return await db.delete(table, where: '$idField = ?', whereArgs: [id]);
  }
}