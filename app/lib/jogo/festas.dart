/// Calendário de presentes das festas de fim de ano: um presente por dia, de 14/12/2026 a 3/1/2027.
/// Cada dia pode ser pego no próprio dia ou depois, até o fim do calendário (não perde quem esqueceu um dia).
class PresenteDeFesta {
  const PresenteDeFesta({required this.gemas, this.baus = 0, this.nome});

  final int gemas, baus;

  /// Nome do dia especial (Natal, Réveillon...); `null` nos dias comuns.
  final String? nome;
}

abstract final class Festas {
  /// Primeiro dia do calendário e quantos dias ele tem (14/12 a 3/1 = 21).
  static final inicio = DateTime(2026, 12, 14);
  static const dias = 21;

  /// Fim exclusivo (4/1/2027 à meia-noite).
  static final fim = DateTime(2027, 1, 4);

  static bool ativa(DateTime agora) => !agora.isBefore(inicio) && agora.isBefore(fim);

  /// Data do dia [i] (0 a 20) do calendário.
  static DateTime data(int i) => DateTime(inicio.year, inicio.month, inicio.day + i);

  /// Chave aaaammdd do dia [i], usada para guardar o que já foi pego.
  static int chave(int i) {
    final d = data(i);
    return d.year * 10000 + d.month * 100 + d.day;
  }

  /// Quantos dias do calendário já abriram em [agora] (0 antes de começar, até [dias]).
  static int abertos(DateTime agora) {
    if (agora.isBefore(inicio)) return 0;
    final d = DateTime(agora.year, agora.month, agora.day).difference(inicio).inDays + 1;
    return d > dias ? dias : d;
  }

  static const _natal = PresenteDeFesta(gemas: 50, baus: 1, nome: 'Natal');

  /// O presente do dia [i]: 5 gemas nos dias comuns, 10 a cada 7º dia e prêmios grandes nas datas especiais.
  static PresenteDeFesta presente(int i) {
    final d = data(i);
    if (d.month == 12 && d.day == 24) return const PresenteDeFesta(gemas: 20, baus: 1, nome: 'Véspera de Natal');
    if (d.month == 12 && d.day == 25) return _natal;
    if (d.month == 12 && d.day == 31) return const PresenteDeFesta(gemas: 30, baus: 1, nome: 'Réveillon');
    if (d.month == 1 && d.day == 1) return const PresenteDeFesta(gemas: 100, baus: 1, nome: 'Ano Novo');
    return PresenteDeFesta(gemas: i % 7 == 6 ? 10 : 5);
  }
}
