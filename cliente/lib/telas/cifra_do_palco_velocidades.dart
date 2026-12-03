part of 'cifra_do_palco.dart';

// Velocidades da rolagem automática: a tabela do controle e o "auto", que
// passa a cifra inteira no tempo da música.

const _chaveVelocidade = 'leitor_velocidade_vezes';
// Antes das velocidades lentas, guardava só 1 a 5 (1x a 5x).
const _chaveVelocidadeAntiga = 'leitor_velocidade';
// Cada velocidade da rolagem automática e os pixels por segundo dela.
const _velocidades = [
  (vezes: .5, pixels: 6.0),
  (vezes: .75, pixels: 9.0),
  (vezes: 1.0, pixels: 12.0),
  (vezes: 2.0, pixels: 20.0),
  (vezes: 3.0, pixels: 30.0),
  (vezes: 4.0, pixels: 45.0),
  (vezes: 5.0, pixels: 65.0),
];
const _velocidadeInicial = 2; // 1x

int _indiceDaVelocidade(num vezes) {
  final indice = _velocidades.indexWhere((v) => v.vezes == vezes);
  return indice < 0 ? _velocidadeInicial : indice;
}

/// "0,5x", "0,75x" ou "2x".
String _rotuloDaVelocidade(double vezes) => vezes == vezes.roundToDouble()
    ? '${vezes.round()}x'
    : '${'$vezes'.replaceAll('.', ',')}x';

/// Pixels por segundo para a cifra inteira passar no tempo da música,
/// entre a velocidade mais lenta e a mais rápida do controle.
double pixelsNoRitmo(double alturaQueRola, Duration duracao) =>
    duracao.inSeconds <= 0
        ? _velocidades[_velocidadeInicial].pixels
        : (alturaQueRola / duracao.inSeconds)
            .clamp(_velocidades.first.pixels, _velocidades.last.pixels);
