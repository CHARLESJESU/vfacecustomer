import 'dart:convert';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import '../../importantvariable/variables.dart';

class LoginSQLiteHelper {
  static Database? _database;

  // Get database instance
  static Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialize database
  static Future<Database> _initDatabase() async {
    String dbPath = path.join(await getDatabasesPath(), 'hostelia_login.db');
    return await openDatabase(
      dbPath,
      version: 10,
      onCreate: (db, version) async {
        await _createLoginTable(db);
        await _createDeviceTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute('DROP TABLE IF EXISTS login_data');
        await db.execute('DROP TABLE IF EXISTS device_info');
        await _createLoginTable(db);
        await _createDeviceTable(db);
      },
    );
  }

  // Create login_data table
  static Future<void> _createLoginTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS login_data (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vrid INTEGER,
        fname TEXT,
        vpoid INTEGER,
        vbpId INTEGER,
        vmid INTEGER,
        vmTypeId INTEGER,
        unitid INTEGER,
        vptemplateID INTEGER,
        login_date TEXT,
        vsid TEXT
      )
    ''');
  }

  // Create device_info table
  static Future<void> _createDeviceTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS device_info (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        device_id TEXT UNIQUE,
        registered_date TEXT,
        vpid TEXT,
        vptemplateID TEXT,
        vmid TEXT,
        vuid TEXT
      )
    ''');
  }

  // Save login data
  static Future<void> saveLoginResponseData(
    Map<String, dynamic> responseBody,
    String mobileNumber,
    String password,
  ) async {
    final db = await database;
    final responseData =
        responseBody['responseData'] as Map<String, dynamic>? ?? {};

    // Clear and insert
    await db.delete('login_data');

    final loginData = {
      'vrid': responseData['vrid'] ?? responseBody['vrid'] ?? 0,
      'fname': responseData['fname'] ?? responseBody['fname'] ?? '',
      'vpoid': responseData['vpoid'] ?? responseBody['vpoid'] ?? 0,
      'vbpId': responseData['vbpId'] ?? responseBody['vbpId'] ?? 0,
      'vmid': responseData['vmid'] ?? responseBody['vmid'] ?? 0,
      'vmTypeId': responseData['vmTypeId'] ?? responseBody['vmTypeId'] ?? 0,
      'unitid': responseData['unitid'] ?? responseBody['unitid'] ?? 0,
      'vptemplateID':
          responseData['vptemplateID'] ??
          responseData['vptemplateId'] ??
          responseBody['vptemplateID'] ??
          0,
      'vsid': responseData['vsid'] ?? responseBody['vsid'] ?? '',
      'login_date': DateTime.now().toIso8601String(),
    };

    await db.insert(
      'login_data',
      loginData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Update global variables
    globalloginData = {
      ...loginData,
      'vpid': responseData['vpid'] ?? responseBody['vpid'] ?? 0,
      'vbpid':
          responseData['vbpid'] ??
          responseData['vbpId'] ??
          responseBody['vbpid'] ??
          0,
    };
  }

  // Get login data
  static Future<Map<String, dynamic>?> getLoginData() async {
    final db = await database;
    final maps = await db.query('login_data', orderBy: 'id DESC', limit: 1);
    return maps.isNotEmpty ? maps.first : null;
  }

  // Clear login data
  static Future<void> clearLoginData() async {
    final db = await database;
    await db.delete('login_data');
  }

  // Save device ID
  static Future<void> saveDeviceID(String deviceId, String responseBody) async {
    final db = await database;
    final parsedResponse = jsonDecode(responseBody);
    final responseData = parsedResponse['responseData'];

    if (responseData == null) return;

    await db.insert('device_info', {
      'device_id': deviceId,
      'registered_date': DateTime.now().toIso8601String(),
      'vpid': responseData['vpid']?.toString() ?? '',
      'vptemplateID': responseData['vptemplateId']?.toString() ?? '',
      'vmid': responseData['vmid']?.toString() ?? '',
      'vuid': responseData['vuid']?.toString() ?? '',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Get device ID
  static Future<String?> getDeviceID() async {
    final db = await database;
    final maps = await db.query('device_info', limit: 1);
    return maps.isNotEmpty ? maps.first['device_id'] as String? : null;
  }
}
