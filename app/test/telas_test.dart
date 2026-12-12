import 'package:encaixa/jogo/tabuleiro.dart';
import 'package:encaixa/jogo/partida.dart';
import 'package:encaixa/jogo/peca.dart';
import 'package:encaixa/jogo/temas.dart';
import 'package:encaixa/telas/arena_tela.dart';
import 'package:encaixa/telas/inicio_tela.dart';
import 'package:encaixa/telas/jogo_tela.dart';
import 'package:encaixa/servicos/compras.dart';
import 'package:encaixa/telas/loja_tela.dart';
import 'package:encaixa/telas/roda_tela.dart';
import 'package:encaixa/widgets/tabuleiro_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'suporte/capturas.dart';

/// Partida no meio: tabuleiro com blocos e a linha 6 quase completa.
Partida partidaDeExemplo() {
  final p = Partida(semente: 2026);
  const desenho = ['........', '......44', '3.....45', '33...055', '311..000', '2222.500', '55555...', '1144.223'];
  for (var l = 0; l < 8; l++) {
    for (var k = 0; k < 8; k++) {
      final ch = desenho[l][k];
      if (ch != '.') p.tabuleiro.definir(l, k, int.parse(ch));
    }
  }
  p
    ..mao = [
      Peca(Formato.desenho(['###']), 5),
      Peca(Formato.desenho(['##', '##']), 2),
      Peca(Formato.desenho(['#.', '#.', '##']), 0),
    ]
    ..pontos = 1240
    ..combo = 2;
  return p;
}

/// Tabuleiro sem lugar para a peça da mão.
Partida partidaSemEspaco() {
  final p = Partida(semente: 1);
  for (var l = 0; l < 8; l++) {
    for (var k = 0; k < 8; k++) {
      if ((l + k).isOdd || l == 0) p.tabuleiro.definir(l, k, (l * 3 + k) % 6);
    }
  }
  p
    ..mao = [
      Peca(Formato.desenho(['##', '##']), 4),
      null,
      null,
    ]
    ..pontos = 2380;
  return p;
}

/// Ponto onde o dedo precisa estar para a peça [i] cair em (linha, coluna).
Offset dedoPara(WidgetTester tester, Peca peca, int linha, int coluna) {
  final caixa = tester.renderObject<RenderBox>(find.byType(TabuleiroWidget));
  final casa = caixa.size.width / 8;
  final canto = caixa.localToGlobal(Offset(coluna * casa, linha * casa));
  return canto + Offset(peca.formato.colunas * casa / 2, peca.formato.linhas * casa + casa * 1.2);
}

void main() {
  setUpAll(carregarFontes);

  testWidgets('tela inicial', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(
      valores: {
        'recorde': 3120,
        'gemas': 42,
        'sequencia': 5,
        'desafioFeito': 20261111,
        'missoesDia': 20261112,
        'missao_linhas': 9,
        'missao_umaCor': 2,
        'missao_combo': 4,
        'missao_pontos': 900,
        'missao_partidas': 1,
        'missao_limpo': 1,
      },
    );
    await tester.pumpWidget(appDeTeste(s));
    await tester.pumpAndSettle();
    expect(find.text('JOGAR'), findsWidgets);
    expect(find.text('Fase 1'), findsOneWidget);
    expect(find.text('Desafio #12'), findsWidgets);
    expect(find.text('Relâmpago'), findsWidgets);
    expect(find.text('Puzzle do dia'), findsWidgets);
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pump();
    expect(find.text('Passe'), findsWidgets);
    expect(find.text('Missões de hoje'), findsWidgets);
    await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
    await tester.pump();
    await capturar(tester, '1-inicio');
  });

  testWidgets('arrastar a peça mostra a prévia e completar a linha pontua', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(valores: {'recorde': 3120, 'gemas': 42});
    final partida = partidaDeExemplo();
    await tester.pumpWidget(
      appDeTeste(
        s,
        tela: JogoTela(servicos: s, partida: partida),
      ),
    );
    await tester.pump();

    final peca = partida.mao[0]!;
    final gesto = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('mao-0'))));
    await gesto.moveTo(dedoPara(tester, peca, 6, 5));
    await tester.pump();
    await capturar(tester, '2-jogo-arrastando');

    await gesto.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    expect(partida.pontos, greaterThan(1240));
    expect(partida.tabuleiro.cor(6, 0), isNull, reason: 'a linha 6 sumiu');
    await capturar(tester, '3-jogo-combo');
    await tester.pumpAndSettle();
  });

  testWidgets('Martelo: escolher, tocar num bloco tira o bloco e gasta gemas; pedra não sai', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(valores: {'gemas': 42});
    final partida = partidaDeExemplo();
    await tester.pumpWidget(
      appDeTeste(
        s,
        tela: JogoTela(servicos: s, partida: partida),
      ),
    );
    await tester.pump();
    final caixa = tester.renderObject<RenderBox>(find.byType(TabuleiroWidget));
    final casa = caixa.size.width / Tabuleiro.tamanho;
    Offset centro(int l, int c) => caixa.localToGlobal(Offset((c + 0.5) * casa, (l + 0.5) * casa));
    ({int l, int c}) umBloco() {
      for (var l = 0; l < 8; l++) {
        for (var c = 0; c < 8; c++) {
          if (partida.podeMartelar(l, c)) return (l: l, c: c);
        }
      }
      throw StateError('sem bloco');
    }

    final alvo = umBloco();
    await tester.tap(find.byTooltip('Martelo'));
    await tester.pump();
    expect(find.text('Toque no bloco que quer tirar'), findsOneWidget);
    await capturar(tester, '9-martelo');
    await tester.tapAt(centro(alvo.l, alvo.c));
    await tester.pump(const Duration(milliseconds: 400));
    expect(partida.tabuleiro.cor(alvo.l, alvo.c), isNull);
    expect(s.progresso.gemas, 42 - 4);
    expect(find.text('Toque no bloco que quer tirar'), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('sem espaço oferece segunda chance e depois o resultado', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(valores: {'recorde': 1500, 'gemas': 12});
    await tester.pumpWidget(
      appDeTeste(
        s,
        tela: JogoTela(servicos: s, partida: partidaSemEspaco()),
      ),
    );
    await tester.pump();
    expect(find.text('Sem espaço!'), findsOneWidget);
    await capturar(tester, '4-segunda-chance');

    await tester.tap(find.text('Não, obrigado'));
    await tester.pumpAndSettle();
    expect(find.text('Novo recorde!'), findsOneWidget);
    expect(s.progresso.recorde, 2380);
    await capturar(tester, '5-novo-recorde');
  });

  testWidgets('segunda chance com gemas continua a partida', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(valores: {'gemas': 12});
    await tester.pumpWidget(
      appDeTeste(
        s,
        tela: JogoTela(servicos: s, partida: partidaSemEspaco()),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Usar 10 gemas'));
    await tester.pump();
    expect(find.text('Sem espaço!'), findsNothing);
    expect(s.progresso.gemas, 2);
  });

  testWidgets('loja: comprar "sem anúncios" libera na hora', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(valores: {'gemas': 42});
    await tester.pumpWidget(appDeTeste(s, tela: LojaTela(servicos: s)));
    await tester.pump();
    await capturar(tester, '6-loja');
    await tester.tap(find.text(r'R$ 14,90'));
    await tester.pump();
    expect(s.progresso.semAnuncios, isTrue);
    expect(find.text('Ativo'), findsOneWidget);
  });

  testWidgets('partida salva continua de onde parou', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste();
    await s.progresso.salvarPartida('classico', partidaDeExemplo().paraJson());
    await tester.pumpWidget(appDeTeste(s));
    await tester.pumpAndSettle();
    expect(find.text('Continuar partida'), findsOneWidget);
    await tester.tap(find.text('Infinito').first);
    await tester.pumpAndSettle();
    expect(find.text('1240'), findsWidgets);
  });

  testWidgets('loja: gemas por anúncio param depois de 5 no dia', (tester) async {
    telaDeCelular(
      tester,
      tamanho: const Size(360, 1400),
    ); // os produtos agora têm o botão embaixo: tela alta para ver tudo
    final s = await servicosDeTeste(valores: {'gemas': 0, 'premiadosDia': 20261112, 'premiadosQtd': 4});
    await tester.pumpWidget(appDeTeste(s, tela: LojaTela(servicos: s)));
    await tester.pump();
    expect(find.textContaining('4 de 5 hoje'), findsOneWidget);
    await tester.tap(find.text('Assistir'));
    await tester.pump();
    expect(s.progresso.gemas, 5);
    expect(find.textContaining('5 de 5 hoje'), findsOneWidget);
    await tester.tap(find.text('Assistir'));
    await tester.pump();
    expect(s.progresso.gemas, 5, reason: 'botão desativado');
    expect(s.progresso.premiadosNoDia(20261113), 0, reason: 'zera no dia seguinte');
  });

  testWidgets('evento de Natal: banner e tema grátis', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(valores: {'gemas': 42}, hoje: DateTime(2026, 12, 22, 20));
    addTearDown(() => s.progresso.usarTema(TemaDeBlocos.classico));
    await tester.pumpWidget(appDeTeste(s));
    // A neve do Natal anima sem parar: com pumpAndSettle o teste nunca assentaria.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Natal'), findsWidgets);
    await tester.tap(find.text('Tema\ngrátis'));
    await tester.pump(const Duration(seconds: 1));
    expect(s.progresso.temaAtivo.id, 'natal');
    await capturar(tester, '13-evento-natal');
    await tester.pumpWidget(appDeTeste(s, tela: LojaTela(servicos: s)));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Galáxia'), 200);
    await capturar(tester, '14-loja-temas');
  });

  testWidgets('presente do dia e recuperar sequência', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(
      valores: {'gemas': 20, 'desafioFeito': 20261110, 'sequencia': 6, 'presenteDia': 20261111, 'presenteSeq': 2},
    );
    await tester.pumpWidget(appDeTeste(s));
    await tester.pumpAndSettle();
    expect(find.text('Sua sequência de 6 dias acabou!'), findsOneWidget);
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    expect(s.progresso.sequencia(20261112), 6);
    expect(s.progresso.gemas, 5);
    await tester.tap(find.byTooltip('Presente do dia'));
    await tester.pumpAndSettle();
    await capturar(tester, '15-presente');
    await tester.tap(find.text('Pegar +10'));
    await tester.pumpAndSettle();
    expect(s.progresso.gemas, 15);
    expect(find.text('Volte amanhã!'), findsOneWidget);
  });

  testWidgets('Arena: troféus e prêmio', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(
      valores: {
        'gemas': 42,
        'arenaSemana': 20261109,
        'arenaMelhor': 1720,
        'arenaPremios': <String>['Bronze'],
      },
    );
    await tester.pumpWidget(appDeTeste(s, tela: ArenaTela(servicos: s)));
    await tester.pump();
    expect(find.text('Prata'), findsWidgets);
    await capturar(tester, '19-arena');
    await tester.tap(find.text('+25'));
    await tester.pump();
    expect(s.progresso.gemas, 67);
  });

  testWidgets('Roda da sorte: giro grátis dá gemas e depois pede anúncio', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(valores: {'gemas': 10});
    await tester.pumpWidget(appDeTeste(s, tela: RodaTela(servicos: s)));
    await tester.pump();
    await capturar(tester, '22-roda');
    await tester.tap(find.text('GIRAR GRÁTIS').first);
    await tester.pumpAndSettle();
    expect(s.progresso.gemas, greaterThan(10));
    expect(find.textContaining('gemas!'), findsWidgets);
    expect(find.text('GIRAR DE NOVO'), findsWidgets);
    await capturar(tester, '23-roda-premio');
  });

  testWidgets('início com a fonte grande do sistema (Samsung 1,5x): banners sem texto cortado', (tester) async {
    telaDeCelular(tester, tamanho: const Size(360, 800), fonte: 1.5);
    final s = await servicosDeTeste(valores: {'faseLiberada': 53});
    await tester.pumpWidget(appDeTeste(s));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    await capturar(tester, '20-inicio-fonte-grande');
  });

  for (final (fonte, nome, tamanho) in [
    (1.0, '21-presente-do-dia', const Size(360, 800)),
    (1.5, '22-presente-do-dia-fonte-grande', const Size(360, 800)),
    (1.5, '23-presente-do-dia-tela-pequena', const Size(320, 600)),
  ]) {
    testWidgets('presente do dia ao entrar ($nome)', (tester) async {
      telaDeCelular(tester, tamanho: tamanho, fonte: fonte);
      final s = await servicosDeTeste(presente: true);
      await tester.pumpWidget(appDeTeste(s));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Presente do dia'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capturar(tester, nome);
    });
  }

  testWidgets('tela pequena com fonte grande não estoura', (tester) async {
    telaDeCelular(tester, tamanho: const Size(320, 600), fonte: 1.3);
    final s = await servicosDeTeste();
    await tester.pumpWidget(appDeTeste(s));
    await tester.pumpAndSettle();
    await capturar(tester, '7-pequena-inicio');
    await tester.pumpWidget(
      appDeTeste(
        s,
        tela: JogoTela(servicos: s, partida: partidaDeExemplo()),
      ),
    );
    await tester.pump();
    await capturar(tester, '8-pequena-jogo');
    await tester.pumpWidget(appDeTeste(s, tela: LojaTela(servicos: s)));
    await tester.pump();
  });

  testWidgets('quem já tem progresso vê uma vez o aviso de onde salvar', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(valores: {'faseLiberada': 6}, dicas: true);
    await tester.pumpWidget(appDeTeste(s));
    await tester.pumpAndSettle();
    expect(find.text('Salvar o progresso'), findsWidgets);
    expect(find.textContaining('(na Loja)'), findsOneWidget);
    await capturar(tester, '29-aviso-salvar');
    await tester.tap(find.text('ENTENDI').first);
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      appDeTeste(
        s,
        tela: InicioTela(key: UniqueKey(), servicos: s),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Salvar o progresso'), findsNothing, reason: 'só aparece uma vez');
  });

  testWidgets('quem está começando não é incomodado com o aviso', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(valores: {'faseLiberada': 2}, dicas: true);
    await tester.pumpWidget(appDeTeste(s));
    await tester.pumpAndSettle();
    expect(find.text('Salvar o progresso'), findsNothing);
  });

  testWidgets('loja: oferta de gemas do evento aparece durante o evento e credita na compra', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(valores: {'gemas': 10}, hoje: DateTime(2026, 11, 12, 9)); // Festival de Lançamento
    await tester.pumpWidget(appDeTeste(s, tela: LojaTela(servicos: s)));
    await tester.pump();
    expect(find.text('${Produtos.qtdGemasEvento} gemas'), findsOneWidget);
    expect(find.textContaining('Oferta: Festival de Lançamento'), findsOneWidget);
    await tester.tap(find.text(r'R$ 9,90').last);
    await tester.pump();
    expect(s.progresso.gemas, 10 + Produtos.qtdGemasEvento);
  });

  testWidgets('loja: sem evento ativo, não mostra a oferta de gemas', (tester) async {
    telaDeCelular(tester);
    final s = await servicosDeTeste(hoje: DateTime(2026, 12, 5, 9)); // entre o Festival e o Natal
    await tester.pumpWidget(appDeTeste(s, tela: LojaTela(servicos: s)));
    await tester.pump();
    expect(find.text('${Produtos.qtdGemasEvento} gemas'), findsNothing);
    expect(find.textContaining('Oferta:'), findsNothing);
  });
}
