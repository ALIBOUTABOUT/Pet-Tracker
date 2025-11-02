import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/pet.dart';
import '../models/appointment.dart';
import '../models/feeding.dart';
import '../models/activity.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();
  
  Future<void> init() async {
    // Initialize the database
    await database;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'pet_tracker.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDb,
    );
  }

  Future<void> _createDb(Database db, int version) async {
    // Create pets table
    await db.execute('''
      CREATE TABLE pets(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        species TEXT NOT NULL,
        breed TEXT NOT NULL,
        birthDate INTEGER NOT NULL,
        weight REAL NOT NULL,
        photoPath TEXT,
        notes TEXT
      )
    ''');

    // Create appointments table
    await db.execute('''
      CREATE TABLE appointments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        petId INTEGER NOT NULL,
        title TEXT NOT NULL,
        dateTime INTEGER NOT NULL,
        location TEXT,
        notes TEXT,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (petId) REFERENCES pets (id) ON DELETE CASCADE
      )
    ''');

    // Create feedings table
    await db.execute('''
      CREATE TABLE feedings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        petId INTEGER NOT NULL,
        dateTime INTEGER NOT NULL,
        amount REAL NOT NULL,
        foodType TEXT NOT NULL,
        notes TEXT,
        FOREIGN KEY (petId) REFERENCES pets (id) ON DELETE CASCADE
      )
    ''');

    // Create activities table
    await db.execute('''
      CREATE TABLE activities(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        petId INTEGER NOT NULL,
        type INTEGER NOT NULL,
        dateTime INTEGER NOT NULL,
        durationMinutes INTEGER NOT NULL,
        notes TEXT,
        FOREIGN KEY (petId) REFERENCES pets (id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for better query performance
    await db.execute('CREATE INDEX idx_appointments_petId ON appointments(petId)');
    await db.execute('CREATE INDEX idx_appointments_dateTime ON appointments(dateTime)');
    await db.execute('CREATE INDEX idx_appointments_isCompleted ON appointments(isCompleted)');
    await db.execute('CREATE INDEX idx_feedings_petId ON feedings(petId)');
    await db.execute('CREATE INDEX idx_feedings_dateTime ON feedings(dateTime)');
    await db.execute('CREATE INDEX idx_activities_petId ON activities(petId)');
    await db.execute('CREATE INDEX idx_activities_dateTime ON activities(dateTime)');
  }

  // Pet CRUD operations
  Future<int> insertPet(Pet pet) async {
    final db = await database;
    return await db.insert('pets', pet.toMap());
  }

  Future<List<Pet>> getPets() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('pets');
    return List.generate(maps.length, (i) => Pet.fromMap(maps[i]));
  }

  Future<Pet?> getPet(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pets',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Pet.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updatePet(Pet pet) async {
    final db = await database;
    return await db.update(
      'pets',
      pet.toMap(),
      where: 'id = ?',
      whereArgs: [pet.id],
    );
  }

  Future<int> deletePet(int id) async {
    final db = await database;
    return await db.delete(
      'pets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Appointment CRUD operations
  Future<int> insertAppointment(Appointment appointment) async {
    final db = await database;
    return await db.insert('appointments', appointment.toMap());
  }

  Future<List<Appointment>> getAppointments() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'appointments',
      orderBy: 'dateTime DESC',
    );
    return List.generate(maps.length, (i) => Appointment.fromMap(maps[i]));
  }

  Future<List<Appointment>> getPetAppointments(int petId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'appointments',
      where: 'petId = ?',
      whereArgs: [petId],
      orderBy: 'dateTime DESC',
    );
    return List.generate(maps.length, (i) => Appointment.fromMap(maps[i]));
  }

  Future<List<Appointment>> getRecentAppointments({int limit = 10}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'appointments',
      orderBy: 'dateTime DESC',
      limit: limit,
    );
    return List.generate(maps.length, (i) => Appointment.fromMap(maps[i]));
  }

  Future<int> updateAppointment(Appointment appointment) async {
    final db = await database;
    return await db.update(
      'appointments',
      appointment.toMap(),
      where: 'id = ?',
      whereArgs: [appointment.id],
    );
  }

  Future<int> deleteAppointment(int id) async {
    final db = await database;
    return await db.delete(
      'appointments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Feeding CRUD operations
  Future<int> insertFeeding(Feeding feeding) async {
    final db = await database;
    return await db.insert('feedings', feeding.toMap());
  }

  Future<List<Feeding>> getFeedings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'feedings',
      orderBy: 'dateTime DESC',
    );
    return List.generate(maps.length, (i) => Feeding.fromMap(maps[i]));
  }

  Future<List<Feeding>> getPetFeedings(int petId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'feedings',
      where: 'petId = ?',
      whereArgs: [petId],
    );
    return List.generate(maps.length, (i) => Feeding.fromMap(maps[i]));
  }

  Future<int> updateFeeding(Feeding feeding) async {
    final db = await database;
    return await db.update(
      'feedings',
      feeding.toMap(),
      where: 'id = ?',
      whereArgs: [feeding.id],
    );
  }

  Future<int> deleteFeeding(int id) async {
    final db = await database;
    return await db.delete(
      'feedings',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Activity CRUD operations
  Future<int> insertActivity(Activity activity) async {
    final db = await database;
    return await db.insert('activities', activity.toMap());
  }

  Future<List<Activity>> getActivities() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'activities',
      orderBy: 'dateTime DESC',
    );
    return List.generate(maps.length, (i) => Activity.fromMap(maps[i]));
  }

  Future<List<Activity>> getPetActivities(int petId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'activities',
      where: 'petId = ?',
      whereArgs: [petId],
    );
    return List.generate(maps.length, (i) => Activity.fromMap(maps[i]));
  }

  Future<int> updateActivity(Activity activity) async {
    final db = await database;
    return await db.update(
      'activities',
      activity.toMap(),
      where: 'id = ?',
      whereArgs: [activity.id],
    );
  }

  Future<int> deleteActivity(int id) async {
    final db = await database;
    return await db.delete(
      'activities',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('activities');
    await db.delete('feedings');
    await db.delete('appointments');
    await db.delete('pets');
  }
}