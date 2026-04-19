
import 'package:mongo_dart/mongo_dart.dart';

class MongoConnection {
  static final MongoConnection _instance = MongoConnection._internal();

  factory MongoConnection() => _instance;
  MongoConnection._internal();

  // Reemplaza con tu cadena de conexión de Atlas
  // La encuentras en Atlas → Connect → Drivers → Connection string
  static const String _connectionString =
      'mongodb+srv://hamisan36_db_user:rDHYsqgkeehMaInI@cluster0.lfprjwc.mongodb.net/clinica?retryWrites=true&w=majority';

  static const String _database = 'clinica';

  Db? _db;

  Future<Db> getDatabase() async {
    if (_db != null && _db!.isConnected) return _db!;

    _db = await Db.create(_connectionString);
    await _db!.open();
    return _db!;
  }

  Future<DbCollection> getCollection(String collectionName) async {
    final db = await getDatabase();
    return db.collection(collectionName);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}