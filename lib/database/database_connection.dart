import 'dart:io';
import 'package:postgres/postgres.dart';


class DatabaseConnection {
  static final DatabaseConnection _instance = DatabaseConnection._internal();

  factory DatabaseConnection() {
    return _instance;
  }

  DatabaseConnection._internal();

  late Connection connection;

  Future<Connection> getConnection() async {
    final host = Platform.isAndroid ? '10.0.2.2' : 'localhost';

    connection = await Connection.open( 
      Endpoint(
        host: host,
        port: 5432,
        database: 'clinica',
        username: 'postgres',
        password: 'mach.312',
      ),
      settings: ConnectionSettings(sslMode: SslMode.disable),
    );

    return connection;
  }
}