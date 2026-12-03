import 'package:aplicacion_estudiante/features/codigo_qr/domain/entities/vinculacion_qr_offline.dart';
import 'package:aplicacion_estudiante/shared/utils/input_sanitizer.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pruebas unitarias del examen U3: verifican clases propias de la app,
/// sin emulador, sin red y sin pantallas.
void main() {
  group('InputSanitizer (validación del login)', () {
    test('acepta un código institucional de 10 dígitos aunque traiga '
        'espacios, y rechaza los que no cumplen la regla', () {
      expect(
        InputSanitizer.esCodigoInstitucionalValido(' 2020 000 000 '),
        isTrue,
      );
      expect(InputSanitizer.esCodigoInstitucionalValido('202000000'), isFalse);
      expect(InputSanitizer.esCodigoInstitucionalValido('20200000AB'), isFalse);
      expect(InputSanitizer.esCodigoInstitucionalValido(null), isFalse);
    });

    test('limpia caracteres de control y espacios repetidos del texto', () {
      const entrada = '  Juan\u0007   Pérez \t Gómez\n ';

      expect(InputSanitizer.sanitize(entrada), 'Juan Pérez Gómez');
      expect(InputSanitizer.sanitize(null), '');
    });
  });

  group('VinculacionQrOffline (QR sin conexión)', () {
    test('genera el mismo QR que el vector de prueba del backend', () {
      const vinculacion = VinculacionQrOffline(
        usuarioId: 7,
        dispositivoId: 123,
        secreto: 'AQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQE',
        periodoSegundos: 15,
        desfaseRelojMs: 0,
      );
      const paso = 119341442;
      final ahora = DateTime.fromMillisecondsSinceEpoch(paso * 15000 + 7);

      final codigo = vinculacion.generar(ahora);

      expect(codigo.otp, '510600');
      expect(codigo.pasoTiempo, paso);
      expect(
        codigo.contenido,
        'upt_offline_v2.123.119341442.510600.'
        'Iw4NAut3QRiHJ0gAD-EeLHe2m6EYzEql0vZ32X2uLZc',
      );
      expect(
        codigo.expiraEn,
        DateTime.fromMillisecondsSinceEpoch((paso + 1) * 15000),
      );
    });
  });
}
