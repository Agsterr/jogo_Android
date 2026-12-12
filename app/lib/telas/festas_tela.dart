import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../idioma.dart';
import '../jogo/festas.dart';
import '../servicos/servicos.dart';
import '../tema.dart';
import '../widgets/dicas.dart';
import '../widgets/doce.dart';
import '../widgets/peca_widget.dart';

/// Calendário de presentes de fim de ano: um por dia, de 14/12 a 3/1.
class FestasTela extends StatelessWidget {
  const FestasTela({super.key, required this.servicos});

  final Servicos servicos;

  Future<void> _pegar(BuildContext context, int i) async {
    final p = await servicos.progresso.pegarPresenteDeFesta(i, servicos.hoje());
    if (p == null || !context.mounted) return;
    final texto = p.baus > 0 ? t('🎁 +{0} gemas e um baú!', [p.gemas]) : t('🎁 +{0} gemas!', [p.gemas]);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final p = servicos.progresso;
    return Scaffold(
      body: FundoJogo(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: p,
            builder: (context, _) {
              final agora = servicos.hoje();
              final abertos = Festas.abertos(agora);
              final pegas = p.festasPegas;
              final prontas = p.festasProntas(agora);
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: t('Voltar'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: TextoContornado(t('Festas de fim de ano'), tamanho: 24),
                        ),
                      ),
                      IconButton(
                        tooltip: t('Dica'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => mostrarDica(context, Dicas.festas),
                        icon: const Icon(Icons.help_outline_rounded),
                      ),
                      GemasChip(gemas: p.gemas),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CartaoVidro(
                    cores: const [Color(0xFFE53935), Color(0xFFFFB300)],
                    child: Row(
                      children: [
                        const Icon(Icons.redeem_rounded, color: Cores.ouro, size: 34),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            prontas > 0
                                ? t(prontas == 1 ? '{0} presente para pegar!' : '{0} presentes para pegar!', [prontas])
                                : t('Tudo pego por hoje. Volte amanhã!'),
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      t('Um presente por dia, de 14/12 a 3/1. Esqueceu um dia? Dá para pegar depois, até o fim.'),
                      style: const TextStyle(color: Cores.textoFraco, fontSize: 14, height: 1.3),
                    ),
                  ),
                  LayoutBuilder(
                    builder: (context, c) {
                      const colunas = 3;
                      final lado = (c.maxWidth - 10 * (colunas - 1)) / colunas;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (var i = 0; i < Festas.dias; i++)
                            SizedBox(
                              width: lado,
                              child: _CartaDoDia(
                                indice: i,
                                aberto: i < abertos,
                                pego: pegas.contains(Festas.chave(i)),
                                hoje: i == abertos - 1,
                                dobro: p.assinante,
                                aoTocar: () => _pegar(context, i),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CartaDoDia extends StatelessWidget {
  const _CartaDoDia({
    required this.indice,
    required this.aberto,
    required this.pego,
    required this.hoje,
    required this.dobro,
    required this.aoTocar,
  });

  final int indice;
  final bool aberto, pego, hoje, dobro;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final presente = Festas.presente(indice);
    final data = Festas.data(indice);
    final dia = '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}';
    final especial = presente.nome != null;
    final pegavel = aberto && !pego;
    final gemas = presente.gemas * (dobro ? 2 : 1);
    final corBorda = pegavel ? Cores.ouro : (especial ? const Color(0xFFE53935) : Colors.white24);
    return Semantics(
      button: pegavel,
      label: '$dia ${presente.nome == null ? '' : t(presente.nome!)}',
      child: GestureDetector(
        onTap: pegavel ? aoTocar : null,
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
          decoration: BoxDecoration(
            color: pego ? Cores.painel.withValues(alpha: 0.45) : Cores.painel.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: corBorda, width: pegavel ? 3 : (especial ? 2 : 1.5)),
            boxShadow: [if (pegavel) BoxShadow(color: Cores.ouro.withValues(alpha: 0.45), blurRadius: 12)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  hoje ? '${t('Hoje')} · $dia' : dia,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: hoje ? Cores.ouro : Cores.textoFraco,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 34,
                child: Center(
                  child: pego
                      ? const Icon(Icons.check_circle_rounded, color: Color(0xFF00E08A), size: 30)
                      : !aberto
                      ? const Icon(Icons.lock_rounded, color: Color(0xFFCFC8F0), size: 26)
                      : Icon(
                          presente.baus > 0 ? Icons.inventory_2_rounded : Icons.redeem_rounded,
                          color: especial ? const Color(0xFFFF6B6B) : Cores.ouro,
                          size: 30,
                        ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const IconeGema(tamanho: 14),
                    Text(' +$gemas', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              SizedBox(
                height: 18,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      especial ? t(presente.nome!) : (presente.baus > 0 ? '+${t('baú')}' : ''),
                      style: const TextStyle(fontSize: 11, color: Cores.textoFraco),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
