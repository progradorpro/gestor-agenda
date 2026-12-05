/// Validaciones de los formularios.
abstract final class Validators {
  static String? titulo(String? value) {
    final texto = value?.trim() ?? '';
    if (texto.isEmpty) return 'El título es obligatorio';
    if (texto.length > 120) return 'Máximo 120 caracteres';
    return null;
  }

  static String? maxLength(String? value, int max) {
    if ((value?.length ?? 0) > max) return 'Máximo $max caracteres';
    return null;
  }
}
