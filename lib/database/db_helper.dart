import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/lugar.dart';
import '../models/user.dart';

class DbHelper {
  static const String boxLugares = "lugaresBox";
  static const String boxUsuarios = "usuariosBox";

  /// Inicializar Hive y abrir cajas
  static Future<void> init() async {
    await Hive.initFlutter();

    // Registrar adaptadores de modelos
    Hive.registerAdapter(LugarAdapter());
    Hive.registerAdapter(UserAdapter());

    // Abrir cajas
    await Hive.openBox<Lugar>(boxLugares);
    await Hive.openBox<User>(boxUsuarios);
  }

  // ------------------ LUGARES ------------------
  Future<void> insertarLugar(Lugar lugar) async {
    final box = Hive.box<Lugar>(boxLugares);
    await box.add(lugar);
  }

  Future<List<Lugar>> obtenerLugares() async {
    final box = Hive.box<Lugar>(boxLugares);
    return box.values.toList();
  }

  Future<void> actualizarLugar(int index, Lugar lugar) async {
    final box = Hive.box<Lugar>(boxLugares);
    await box.putAt(index, lugar);
  }

  Future<void> eliminarLugar(int index) async {
    final box = Hive.box<Lugar>(boxLugares);
    await box.deleteAt(index);
  }

  // ------------------ USUARIOS ------------------
  Future<void> registrarUsuario(User user) async {
    final box = Hive.box<User>(boxUsuarios);
    await box.add(user);
  }

  Future<User?> validarUsuario(String username, String password) async {
    final box = Hive.box<User>(boxUsuarios);
    try {
      return box.values.firstWhere(
        (u) => u.username == username && u.password == password,
      );
    } catch (_) {
      return null; // si no existe usuario
    }
  }
}
