import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../jogo/eventos.dart';
import '../jogo/sorteio.dart';
import '../jogo/temas.dart';
import '../servicos/compras.dart';
import '../servicos/servicos.dart';
import '../tema.dart';
import '../widgets/peca_widget.dart';
import 'progresso_tela.dart';
import '../idioma.dart';

class LojaTela extends StatelessWidget {
  const LojaTela({super.key, required this.servicos});

  final Servicos servicos;

  static const gemasPorAnuncio = 5;

  /// Para não desvalorizar os pacotes nem cansar o inventário do AdMob.
  static const premiadosPorDia = 5;

  int get _dia => Sorteio.sementeDoDia(servicos.hoje());

  Future<void> _gemasComAnuncio(BuildContext context) async {
    final ganhou = await servicos.anuncios.mostrarPremiado();
    if (ganhou) {
      await servicos.progresso.registrarPremiado(_dia);
      await servicos.progresso.ganharGemas(gemasPorAnuncio);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t('Anúncio indisponível agora. Tente de novo.'))));
    }
  }

  Future<void> _escolherTema(BuildContext context, TemaDeBlocos tema) async {
    final p = servicos.progresso;
    final evento = eventoAtivo(servicos.hoje())?.id;
    if (p.temTema(tema, eventoAtivo: evento)) {
      if (tema.evento != null) await p.guardarTema(tema);
      return p.usarTema(tema);
    }
    final desconto = descontoDosTemas(servicos.hoje());
    if (await p.comprarTema(tema, preco: precoComDesconto(tema.preco, desconto))) return p.usarTema(tema);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('Gemas insuficientes.'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = servicos.progresso, compras = servicos.compras;
    return Scaffold(
      appBar: AppBar(
        title: Text(t('Loja'), style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Cores.fundoTopo,
        actions: [
          ListenableBuilder(
            listenable: p,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(child: GemasChip(gemas: p.gemas)),
            ),
          ),
        ],
      ),
      body: FundoJogo(
        child: ListenableBuilder(
          listenable: Listenable.merge([p, compras]),
          builder: (context, _) {
            String preco(String id) => compras.produtos[id]?.preco ?? '—';
            final pode = compras.disponivel;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                if (!pode) _Aviso(t('A loja do Google Play não está disponível neste aparelho.')),
                if (compras.erro case final erro?) _Aviso(erro),
                _CartaoAssinatura(
                  preco: preco(Produtos.assinatura),
                  ativo: p.assinante,
                  aoAssinar: pode ? () => compras.comprar(Produtos.assinatura) : null,
                ),
                const SizedBox(height: 12),
                _Item(
                  icone: const Icon(Icons.block_rounded, color: Cores.destaque, size: 32),
                  titulo: t('Sem anúncios'),
                  descricao: t('Para sempre, entre partidas.'),
                  botao: p.semAnuncios ? t('Ativo') : preco(Produtos.semAnuncios),
                  aoTocar: pode && !p.semAnuncios ? () => compras.comprar(Produtos.semAnuncios) : null,
                ),
                // Oferta por tempo limitado: só aparece durante um evento (Festival, Natal, Carnaval...).
                if (eventoAtivo(servicos.hoje()) case final evento?) ...[
                  const SizedBox(height: 12),
                  _Item(
                    icone: const IconeGema(tamanho: 32),
                    titulo: t('{0} gemas', [Produtos.qtdGemasEvento]),
                    descricao: t('Oferta: {0} · acaba em {1}', [
                      t(evento.nome),
                      tempoRestante(servicos.hoje(), evento.fim),
                    ]),
                    botao: preco(Produtos.gemasEvento),
                    aoTocar: pode ? () => compras.comprar(Produtos.gemasEvento) : null,
                  ),
                ],
                const SizedBox(height: 20),
                Text(t('Gemas'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                Text(t('Use em Desfazer, Trocar e Continuar.'), style: TextStyle(color: Cores.textoFraco)),
                const SizedBox(height: 8),
                _Item(
                  icone: const Icon(Icons.smart_display_rounded, color: Cores.gema, size: 32),
                  titulo: t('+{0} gemas grátis', [gemasPorAnuncio]),
                  descricao: t('Anúncio curto · {0} de {1} hoje', [p.premiadosNoDia(_dia), premiadosPorDia]),
                  botao: t('Assistir'),
                  aoTocar: p.premiadosNoDia(_dia) < premiadosPorDia ? () => _gemasComAnuncio(context) : null,
                ),
                for (final MapEntry(key: id, value: qtd) in Produtos.gemas.entries) ...[
                  const SizedBox(height: 8),
                  _Item(
                    icone: const IconeGema(tamanho: 32),
                    titulo: t('{0} gemas', [qtd]),
                    descricao: qtd >= 1000 ? t('Melhor valor') : (qtd >= 300 ? t('Mais popular') : t('Para começar')),
                    botao: preco(id),
                    aoTocar: pode ? () => compras.comprar(id) : null,
                  ),
                ],
                const SizedBox(height: 20),
                Text(t('Temas'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                Text(t('Mude as cores das peças.'), style: TextStyle(color: Cores.textoFraco)),
                if (descontoDosTemas(servicos.hoje()) > 0)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Cores.ouro.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Cores.ouro.withValues(alpha: 0.7)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_offer_rounded, color: Cores.ouro),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            t('Promoção de fim de ano: temas com {0}% de desconto!', [
                              descontoDosTemas(servicos.hoje()),
                            ]),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                for (final t in TemaDeBlocos.todos) ...[
                  const SizedBox(height: 8),
                  _ItemTema(
                    tema: t,
                    temTema: p.temTema(t, eventoAtivo: eventoAtivo(servicos.hoje())?.id),
                    emUso: p.temaAtivo.id == t.id,
                    desconto: descontoDosTemas(servicos.hoje()),
                    aoTocar: () => _escolherTema(context, t),
                  ),
                ],
                const SizedBox(height: 16),
                TextButton(onPressed: pode ? compras.restaurar : null, child: Text(t('Restaurar compras'))),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => ProgressoTela(servicos: servicos))),
                  child: Text(t('Salvar ou recuperar progresso')),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CartaoAssinatura extends StatelessWidget {
  const _CartaoAssinatura({required this.preco, required this.ativo, this.aoAssinar});

  final String preco;
  final bool ativo;
  final VoidCallback? aoAssinar;

  static List<String> get _beneficios => [
    t('Sem anúncios entre partidas'),
    t('Continuar grátis em toda partida'),
    t('+10 gemas todo dia'),
  ];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Cores.blocos[5], Cores.destaque],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.workspace_premium_rounded, color: Cores.ouro, size: 30),
            SizedBox(width: 8),
            Text('Encaixa+', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 8),
        for (final b in _beneficios)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(b, style: const TextStyle(fontSize: 16))),
              ],
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Cores.fundoTopo),
            onPressed: ativo ? null : aoAssinar,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(ativo ? t('Assinatura ativa') : t('Assinar por {0}/mês', [preco])),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          t('Renova todo mês. Cancele quando quiser no Google Play.'),
          style: TextStyle(fontSize: 12, color: Color(0xDDFFFFFF)),
        ),
      ],
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item({required this.icone, required this.titulo, required this.descricao, required this.botao, this.aoTocar});

  final Widget icone;
  final String titulo, descricao, botao;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    decoration: BoxDecoration(color: Cores.painel.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(18)),
    // Texto em cima (usa a largura toda, sem espremer) e o botão embaixo: não quebra palavras em celular estreito
    // nem com fonte grande.
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            icone,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text(descricao, style: const TextStyle(color: Cores.textoFraco)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: aoTocar,
          child: Text(botao),
        ),
      ],
    ),
  );
}

class _Aviso extends StatelessWidget {
  const _Aviso(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(texto, style: const TextStyle(color: Cores.ouro)),
  );
}

class _ItemTema extends StatelessWidget {
  const _ItemTema({
    required this.tema,
    required this.temTema,
    required this.emUso,
    required this.aoTocar,
    this.desconto = 0,
  });

  final TemaDeBlocos tema;
  final bool temTema, emUso;

  /// Desconto (%) da promoção em andamento; 0 se não há.
  final int desconto;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final bloqueado =
        !temTema && (tema.assinante || tema.evento != null || tema.marcoDias != null || tema.passe || tema.bau);
    final amostra = SizedBox(width: 72, height: 26, child: CustomPaint(painter: _Amostra(tema)));
    final textos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t(tema.nome), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        if (tema.assinante || tema.evento != null || tema.marcoDias != null || tema.passe || (tema.bau && !temTema))
          Text(
            tema.bau
                ? t('Só nos baús')
                : tema.assinante
                ? t('Exclusivo Encaixa+')
                : (tema.marcoDias != null
                      ? t('{0} dias seguidos no Desafio', [tema.marcoDias])
                      : (tema.passe ? t('Nível 20 do Passe de temporada') : t('Grátis no evento'))),
            style: const TextStyle(color: Cores.textoFraco, fontSize: 13),
          ),
      ],
    );
    final botao = FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size(80, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      onPressed: emUso || bloqueado ? null : aoTocar,
      child: emUso
          ? Text(t('Em uso'))
          : temTema
          ? Text(t('Usar'))
          : bloqueado
          ? const Icon(Icons.lock_rounded, size: 20)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const IconeGema(tamanho: 16),
                if (desconto > 0) ...[
                  Text(
                    ' ${tema.preco}',
                    style: const TextStyle(
                      fontSize: 12,
                      decoration: TextDecoration.lineThrough,
                      color: Color(0x99000000),
                    ),
                  ),
                  Text(' ${precoComDesconto(tema.preco, desconto)}'),
                ] else
                  Text(' ${tema.preco}'),
              ],
            ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
      decoration: BoxDecoration(color: Cores.painel.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(18)),
      child: LayoutBuilder(
        builder: (context, caixa) {
          // Sobra pouco para o nome (tela ampliada, fonte grande ou celular estreito)? Botão vai para baixo, em vez
          // de espremer o nome até quebrar no meio da palavra.
          final escala = MediaQuery.textScalerOf(context).scale(18) / 18;
          final sobra = caixa.maxWidth - 72 - 10 - 80 - 8;
          if (sobra >= 130 * escala) {
            return Row(
              children: [
                amostra,
                const SizedBox(width: 10),
                Expanded(child: textos),
                const SizedBox(width: 8),
                botao,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  amostra,
                  const SizedBox(width: 10),
                  Expanded(child: textos),
                ],
              ),
              const SizedBox(height: 8),
              botao,
            ],
          );
        },
      ),
    );
  }
}

/// Seis blocos pequenos com as cores do tema.
class _Amostra extends CustomPainter {
  const _Amostra(this.tema);

  final TemaDeBlocos tema;

  @override
  void paint(Canvas canvas, Size s) {
    final lado = s.width / 6;
    for (var i = 0; i < 6; i++) {
      final r = Rect.fromLTWH(i * lado + 1, (s.height - lado) / 2, lado - 2, lado - 2);
      pintarBloco(canvas, r, tema.cores[i]);
    }
  }

  @override
  bool shouldRepaint(_Amostra antigo) => antigo.tema != tema;
}
