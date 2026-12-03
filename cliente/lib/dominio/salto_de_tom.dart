/// Salto de tom entre duas músicas seguidas da setlist: conta a distância
/// no círculo das quintas (o menor vale como o seu relativo maior, Am = C).
/// C → G é vizinho e soa natural; C → F# fica do outro lado e soa brusco.

const _semitons = {
  'C': 0, 'B#': 0, 'C#': 1, 'Db': 1, 'D': 2, 'D#': 3, 'Eb': 3, 'E': 4, //
  'Fb': 4, 'F': 5, 'E#': 5, 'F#': 6, 'Gb': 6, 'G': 7, 'G#': 8, 'Ab': 8,
  'A': 9, 'A#': 10, 'Bb': 10, 'B': 11, 'Cb': 11,
};

// "C#m7" → C# e menor; "Em" → E e menor; "Cmaj7" → C maior.
final _inicioDoTom = RegExp(r'^\s*([A-G][#b]?)(m(?!aj))?');

/// A partir de quantos passos no círculo (de 0 a 6) o salto avisa.
const passosDeSaltoBrusco = 5;

/// Posição no círculo das quintas (0 a 11); nulo se não é um tom.
int? _noCirculo(String? tom) {
  final partes = _inicioDoTom.firstMatch(tom ?? '');
  final nota = partes == null ? null : _semitons[partes[1]];
  if (nota == null) return null;
  // Menor: o relativo maior está 3 semitons acima.
  final maior = partes![2] == null ? nota : nota + 3;
  return maior * 7 % 12;
}

/// "G → C#" quando sair de [anterior] para [atual] é um salto brusco; nulo
/// quando soa natural ou quando falta saber um dos tons.
String? saltoDeTom(String? anterior, String? atual) {
  final de = _noCirculo(anterior);
  final para = _noCirculo(atual);
  if (de == null || para == null) return null;
  final volta = (de - para).abs();
  final passos = volta > 6 ? 12 - volta : volta;
  return passos >= passosDeSaltoBrusco
      ? '${anterior!.trim()} → ${atual!.trim()}'
      : null;
}
