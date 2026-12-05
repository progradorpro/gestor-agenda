import '../../../../core/errors/failures.dart';
import '../entities/evento.dart';

/// Reglas de negocio que debe cumplir un evento antes de guardarse.
void validarEvento(Evento evento) {
  if (evento.titulo.trim().isEmpty) {
    throw const ValidationFailure('El título es obligatorio');
  }
  final fin = evento.horaFin;
  if (fin != null && !evento.horaInicio.esAntesDe(fin)) {
    throw const ValidationFailure(
      'La hora de fin debe ser posterior a la hora de inicio',
    );
  }
}
