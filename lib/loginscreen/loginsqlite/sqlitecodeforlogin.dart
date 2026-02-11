import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../../importantvariable/variables.dart';

class LoginSQLiteHelper {
  static Database? _database;

  // Get database instance
  static Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    print('🔄 Initializing SQLite database...');
    _database = await _initDatabase();
    print('✅ Database initialization completed');
    return _database!;
  }

  // Initialize database
  static Future<Database> _initDatabase() async {
    try {
      String dbPath = path.join(await getDatabasesPath(), 'hostelia_login.db');
      print('📍 Database path: $dbPath');

      final db = await openDatabase(
        dbPath,
        version: 7,
        onCreate: (Database db, int version) async {
          print('🆕 onCreate: Creating tables...');
          await _createLoginTable(db);
          await _createDeviceTable(db);
        },
        onOpen: (Database db) async {
          print('📂 onOpen: Ensuring tables exist...');
          await _createLoginTable(db);
          await _createDeviceTable(db);
        },
        onUpgrade: (Database db, int oldVersion, int newVersion) async {
          print('⬆️ onUpgrade: Upgrading database...');
          if (oldVersion < 7) {
            await _createDeviceTable(db);
          }
        },
      );

      // Test database connectivity
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table'",
      );
      print('📋 Available tables: $tables');

      return db;
    } catch (e) {
      print('❌ Database initialization error: $e');
      rethrow;
    }
  }

  // Helper method to create login_data table
  static Future<void> _createLoginTable(Database db) async {
    try {
      // Create table with columns matching the provided login response keys
      await db.execute('''
        CREATE TABLE IF NOT EXISTS login_data (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          vrid INTEGER,
          fname TEXT,
          disabledReason TEXT,
          vpid INTEGER,
          vmid INTEGER,
          mobileNumber TEXT,
          roleHierachy TEXT,
          companyName TEXT,
          subscribedService TEXT,
          subscribedServiceMenuHierarchy TEXT,
          vuid INTEGER,
          invalidPasswordAttempts INTEGER,
          rolemenu TEXT,
          createdDate TEXT,
          mtypeId INTEGER,
          rootCompId INTEGER,
          createdBy TEXT,
          email TEXT,
          subscribedServiceMenus TEXT,
          status INTEGER,
          ssoGroupId INTEGER,
          statusCode TEXT,
          statusdescription TEXT,
          errorCode TEXT,
          errordescription TEXT,
          errorType TEXT,
          vsid TEXT,
          vmTypeId INTEGER,
          vpoid INTEGER,
          vbpid INTEGER,
          vsubid INTEGER,
          vdistid INTEGER,
          walletId INTEGER,
          commissionGroupId INTEGER,
          unitName TEXT,
          vcid INTEGER,
          idcardurl TEXT,
          designation TEXT,
          designationId INTEGER,
          vpidpo INTEGER,
          vpidbp INTEGER,
          ceoid INTEGER,
          unitTypeid INTEGER,
          messages TEXT,
          unitid INTEGER,
          subUnitName TEXT,
          subUnitid INTEGER,
          profileImage TEXT,
          platformlogo TEXT,
          password TEXT,
          vptemplateID INTEGER,
          login_date TEXT
        )
      ''');
      print('✅ SQLite login_data table created/verified successfully');
    } catch (e) {
      print('❌ Error creating login_data table: $e');
      rethrow;
    }
  }

  // Helper method to create device_info table
  static Future<void> _createDeviceTable(Database db) async {
    try {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS device_info (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          device_id TEXT UNIQUE,
          registered_date TEXT
        )
      ''');
      print('✅ SQLite device_info table created/verified successfully');
    } catch (e) {
      print('❌ Error creating device_info table: $e');
      rethrow;
    }
  }

  // Save login response data to SQLite
  static Future<void> saveLoginResponseData(
    Map<String, dynamic> responseBody,
    String mobileNumber,
    String password,
  ) async {
    try {
      final db = await database;
      await _createLoginTable(db); // Ensure table exists

      // Extract response data
      final responseData =
          responseBody['responseData'] as Map<String, dynamic>? ?? {};

      // Helper to extract a value from responseData or top-level responseBody,
      // trying multiple key variants (different casings) and returning a fallback.
      dynamic getField(List<String> keys, [dynamic fallback]) {
        for (final k in keys) {
          if (responseData.containsKey(k)) return responseData[k];
          if (responseBody.containsKey(k)) return responseBody[k];
        }
        return fallback;
      }

      // Helper to get a normalized string: prefer responseData then responseBody,
      // convert literal string 'null' (case-insensitive) to an empty string.
      String getStringField(List<String> keys, [String fallback = '']) {
        final val = getField(keys, fallback);
        if (val == null) return fallback;
        final s = val.toString();
        if (s.trim().toLowerCase() == 'null') return fallback;
        return s;
      }

      // Clear existing data and insert new data
      await db.transaction((txn) async {
        await txn.delete('login_data');
        print('🗑️ Cleared existing login data');

        // Build login data map using values from responseData when available
        // but fallback to top-level responseBody when a field is returned there.
        final loginData = {
          'vrid': responseData['vrid'] ?? responseBody['vrid'] ?? 0,
          'fname': getStringField(['fname']),
          'disabledReason': getStringField(['disabledReason']),
          'vpid': (responseData['vpid'] ?? responseBody['vpid']) is int
              ? (responseData['vpid'] ?? responseBody['vpid'])
              : int.tryParse(
                      (responseData['vpid'] ?? responseBody['vpid'] ?? '')
                          .toString(),
                    ) ??
                    0,
          'vmid': responseData['vmid'] ?? responseBody['vmid'] ?? 0,
          'mobileNumber': getStringField(['mobileNumber'], mobileNumber),
          'roleHierachy': getStringField(['roleHierachy']),
          'companyName': getStringField(['companyName']),
          'subscribedService': getStringField(['subscribedService']),
          'subscribedServiceMenuHierarchy': jsonEncode(
            responseData['subscribedServiceMenuHierarchy'] ??
                responseBody['subscribedServiceMenuHierarchy'] ??
                {},
          ),
          'vuid': responseData['vuid'] ?? responseBody['vuid'] ?? 0,
          'invalidPasswordAttempts':
              responseData['invalidPasswordAttempts'] ??
              responseBody['invalidPasswordAttempts'] ??
              0,
          'rolemenu': getStringField(['rolemenu']),
          'createdDate': getStringField(['createdDate']),
          'mtypeId': responseData['mtypeId'] ?? responseBody['mtypeId'] ?? 0,
          'rootCompId':
              responseData['rootCompId'] ?? responseBody['rootCompId'] ?? 0,
          'createdBy': getStringField(['createdBy']),
          'email': getStringField(['email']),
          'subscribedServiceMenus': jsonEncode(
            responseData['subscribedServiceMenus'] ??
                responseBody['subscribedServiceMenus'] ??
                {},
          ),
          'status': responseData['status'] ?? responseBody['status'] ?? 0,
          'ssoGroupId':
              responseData['ssoGroupId'] ?? responseBody['ssoGroupId'] ?? 0,
          'statusCode': getStringField(['statusCode', 'statuscode']),
          'statusdescription': getStringField([
            'statusdescription',
            'statusDescription',
          ]),
          'errorCode': getStringField(['errorCode', 'errorcode']),
          'errordescription': getStringField(['errordescription']),
          'errorType': getStringField(['errorType', 'errortype']),
          'vsid': getStringField(['vsid']),
          'vmTypeId':
              responseData['vmTypeId'] ??
              responseBody['vmTypeId'] ??
              responseBody['vmTypeid'] ??
              0,
          'vpoid': getField(['vpoid', 'vpoId', 'vpoID'], 0) ?? 0,
          'vbpid': getField(['vbpid', 'vbpId', 'vbpid'], 0) ?? 0,
          'vsubid': responseData['vsubid'] ?? responseBody['vsubid'] ?? 0,
          'vdistid': responseData['vdistid'] ?? responseBody['vdistid'] ?? 0,
          'walletId': responseData['walletId'] ?? responseBody['walletId'] ?? 0,
          'commissionGroupId':
              responseData['commissionGroupId'] ??
              responseBody['commissionGroupId'] ??
              0,
          'unitName': getStringField(['unitName']),
          'vcid': responseData['vcid'] ?? responseBody['vcid'] ?? 0,
          'idcardurl': getStringField([
            'idcardurl',
            'idCardUrl',
            'idCardurl',
            'idcardUrl',
          ]),
          'designation': getStringField(['designation']),
          'designationId':
              responseData['designationId'] ??
              responseBody['designationId'] ??
              0,
          'vpidpo': responseData['vpidpo'] ?? responseBody['vpidpo'] ?? 0,
          'vpidbp': responseData['vpidbp'] ?? responseBody['vpidbp'] ?? 0,
          'ceoid': responseData['ceoid'] ?? responseBody['ceoid'] ?? 0,
          'unitTypeid':
              responseData['unitTypeid'] ?? responseBody['unitTypeid'] ?? 0,
          'messages': getStringField(['messages']),
          'unitid': responseData['unitid'] ?? responseBody['unitid'] ?? 0,
          'subUnitName': getStringField(['subUnitName']),
          'subUnitid':
              responseData['subUnitid'] ?? responseBody['subUnitid'] ?? 0,
          'profileImage': getStringField([
            'profileImage',
            'profileimage',
            'profile_image',
          ]),
          'platformlogo': getStringField([
            'platformlogo',
            'platformLogo',
            'platform_logo',
          ]),
          'password': password,
          'vptemplateID':
              getField([
                'vptemplateID',
                'vptemplateId',
                'vpTemplateId',
              ], vptemplateID) ??
              0,
          'login_date': DateTime.now().toIso8601String(),
        };

        globalloginData = loginData;

        // Populate global variables immediately for the current session
        vSID = loginData['vsid'];
        vpoid = loginData['vpoid'];
        vpid = loginData['vpid'];
        vbpid = loginData['vbpid'];
        vmid = loginData['vmid'];
        vptemplateID = loginData['vptemplateID'];
        // vptemplateID is already a global variable, but if we are restoring from DB or getting from somewhere else, we might want to set it.
        // However, here we are SAVING it. If it was null, we saved 0.
        // But importantly, if we just logged in, vptemplateID was already set by baseurl API call.
        // vSID is the critical one missing.
        print(
          '✅ Global variables updated: vSID=$vSID, vpoid=$vpoid, vpid=$vpid, vptemplateID=$vptemplateID',
        );

        // Pretty-print the global login data so the console shows full structure
        try {
          final pretty = const JsonEncoder.withIndent(
            '  ',
          ).convert(globalloginData);
          final msg = 'Global login data set (pretty):\n$pretty';
          // Print in small chunks to avoid truncation in Android logcat / Flutter logs
          const int chunkSize = 200;
          for (var i = 0; i < msg.length; i += chunkSize) {
            final end = (i + chunkSize < msg.length)
                ? i + chunkSize
                : msg.length;
            debugPrint(msg.substring(i, end), wrapWidth: 1024);
          }
        } catch (e) {
          // Fallback: print the raw map in chunks
          final msg = 'Global login data set: $globalloginData';
          const int chunkSize = 200;
          for (var i = 0; i < msg.length; i += chunkSize) {
            final end = (i + chunkSize < msg.length)
                ? i + chunkSize
                : msg.length;
            debugPrint(msg.substring(i, end), wrapWidth: 1024);
          }
        }

        print('📝 Saving login response data to SQLite...');
        final insertResult = await txn.insert(
          'login_data',
          loginData,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        // Verify the data was saved within the same transaction
        final savedData = await txn.query(
          'login_data',
          where: 'id = ?',
          whereArgs: [insertResult],
          limit: 1,
        );

        if (savedData.isNotEmpty) {
          print(
            '🎉 Login response data saved to SQLite successfully with ID: $insertResult',
          );
          print(
            '🔍 Verification - Name: ${savedData.first['fname']}, Email: ${savedData.first['email']}',
          );
        } else {
          print('⚠️ Warning: Data verification failed after insert');
        }
      });
    } catch (e) {
      print('❌ Error saving login response data: $e');
      if (e.toString().contains('database_closed')) {
        _database = null;
      }
    }
  }

  // Get login data from SQLite
  static Future<Map<String, dynamic>?> getLoginData() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'login_data',
        orderBy: 'id DESC',
        limit: 1,
      );

      if (maps.isNotEmpty) {
        print('✅ Login data retrieved from SQLite');
        return maps.first;
      } else {
        print('⚠️ No login data found in SQLite');
        return null;
      }
    } catch (e) {
      print('❌ Error retrieving login data: $e');
      return null;
    }
  }

  // Clear login data from SQLite
  static Future<void> clearLoginData() async {
    try {
      final db = await database;
      await db.delete('login_data');
      print('🗑️ All login data cleared from SQLite');
    } catch (e) {
      print('❌ Error clearing login data: $e');
    }
  }

  // Close database connection
  static Future<void> closeDatabase() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
      print('🔒 Database connection closed');
    }
  }

  // Save device ID to SQLite
  static Future<void> saveDeviceID(String deviceId) async {
    try {
      final db = await database;
      await db.insert('device_info', {
        'device_id': deviceId,
        'registered_date': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      print('📱 Device ID saved to SQLite: $deviceId');
    } catch (e) {
      print('❌ Error saving device ID: $e');
    }
  }

  // Get device ID from SQLite
  static Future<String?> getDeviceID() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'device_info',
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return maps.first['device_id'] as String?;
      }
      return null;
    } catch (e) {
      print('❌ Error retrieving device ID: $e');
      return null;
    }
  }
}
