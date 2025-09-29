import 'package:hive/hive.dart';

part 'lugar.g.dart';

@HiveType(typeId: 0)
class Lugar extends HiveObject {
  @HiveField(0)
  String nombre;

  @HiveField(1)
  String ciudad;

  @HiveField(2)
  String descripcion;

  @HiveField(3)
  String imagen;

  Lugar({
    required this.nombre,
    required this.ciudad,
    required this.descripcion,
    required this.imagen,
  });
}
