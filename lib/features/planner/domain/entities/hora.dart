import 'package:equatable/equatable.dart';

/// Hora del día (HH:mm). Es Dart puro para no depender de Flutter
/// dentro de la capa de dominio.
class Hora extends Equatable implements Comparable<Hora> {
  final int hora;
  final int minuto;

  const Hora(this.hora, this.minuto)
      : assert(hora >= 0 && hora < 24),
        assert(minuto >= 0 && minuto < 60);

  /// Acepta "08:30" o "08:30:00".
  factory Hora.parse(String texto) {
    final partes = texto.split(':');
    return Hora(int.parse(partes[0]), int.parse(partes[1]));
  }

  int get totalMinutos => hora * 60 + minuto;

  bool esAntesDe(Hora otra) => totalMinutos < otra.totalMinutos;

  /// "08:30"
  String get formato =>
      '${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';

  @override
  int compareTo(Hora other) => totalMinutos.compareTo(other.totalMinutos);

  @override
  List<Object?> get props => [hora, minuto];

  @override
  String toString() => formato;
}
