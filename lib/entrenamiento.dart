class Sesion {
  final String objetivo;
  final String ejercicios;
  final DateTime fecha;
  final int duracionMin;
  bool completada;

  Sesion({
    required this.objetivo,
    required this.ejercicios,
    required this.fecha,
    required this.duracionMin,
    this.completada = false,
  });
}