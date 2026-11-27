class Jugador {
  int? id;
  final String nombre;
  final int numero;
  final String posicion;

  Jugador({
    this.id,
    required this.nombre,
    required this.numero,
    required this.posicion,
  });
}

const List<String> posiciones = [
  'Acomodador',
  'Punta',
  'Central',
  'Opuesto',
  'Líbero',
];