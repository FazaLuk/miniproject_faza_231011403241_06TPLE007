// ignore_for_file: avoid_print

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';

class DatabaseService {
  DatabaseService._privateConstructor();

  static final DatabaseService instance = DatabaseService._privateConstructor();
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'temuin.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE posts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        location TEXT,
        description TEXT,
        status TEXT,
        imagePath TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT UNIQUE,
        phone TEXT,
        password TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add imagePath column to posts table when upgrading from v1 -> v2
      await db.execute("ALTER TABLE posts ADD COLUMN imagePath TEXT");
      // Ensure users table exists as well (no-op if already created on v2 create)
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          email TEXT UNIQUE,
          phone TEXT,
          password TEXT
        )
      ''');
    }
  }

  Future<int> insertPost(Post post) async {
    final db = await database;
    return await db.insert('posts', post.toMap());
  }

  Future<List<Post>> getPosts() async {
    final db = await database;

    final maps = await db.query('posts', orderBy: 'id DESC');

    final posts = maps.map((e) => Post.fromMap(e)).toList();

    print('==============================');
    print('ISI DATABASE POSTS');
    print('==============================');

    for (var post in posts) {
      print('ID         : ${post.id}');
      print('Judul      : ${post.title}');
      print('Lokasi     : ${post.location}');
      print('Deskripsi  : ${post.description}');
      print('Status     : ${post.status}');
      print('Image Path : ${post.imagePath}');
      print('--------------------------');
    }

    return posts;
  }

  Future<int> deletePost(int id) async {
    final db = await database;
    return await db.delete('posts', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> registerUser(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;

    final results = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) {
      print('USER TIDAK DITEMUKAN');
      return null;
    }

    final user = UserModel.fromMap(results.first);

    print('==============================');
    print('USER LOGIN');
    print('==============================');
    print('ID     : ${user.id}');
    print('Nama   : ${user.name}');
    print('Email  : ${user.email}');
    print('Phone  : ${user.phone}');
    print('==============================');

    return user;
  }

  Future<UserModel?> loginUser(String email, String password) async {
    final db = await database;

    final results = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return UserModel.fromMap(results.first);
  }

  Future<bool> emailExists(String email) async {
    final db = await database;
    final results = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return results.isNotEmpty;
  }
}
