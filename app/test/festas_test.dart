import 'package:encaixa/jogo/eventos.dart';
import 'package:encaixa/jogo/festas.dart';
import 'package:encaixa/jogo/temas.dart';
import 'package:encaixa/telas/festas_tela.dart';
import 'package:encaixa/telas/inicio_tela.dart';
import 'package:encaixa/telas/loja_tela.dart';
import 'package:encaixa/widgets/festa_animada.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'suporte/capturas.dart';

void main() {
  setUpAll(carregarFontes);

  group('calendário de presentes', () {
    test('21 dias, de 14/12/2026 a 3/1/2027, e o que já abriu em cada data', () {
      expect(Festas.dias, 21);
      expect(Festas.data(0), DateTime(2026, 12, 14));
      expect(Festas.data(20), DateTime(2027, 1, 3));
      expect(Festas.chave(11), 20261225);
      expect(Festas.abertos(DateTime(2026, 12, 13, 23, 59)), 0);
      expect(Festas.abertos(DateTime(2026, 12, 14)), 1);
      expect(Festas.abertos(DateTime(2026, 12, 25, 20)), 12);
      expect(Festas.abertos(DateTime(2027, 1, 3, 23)), 21);
      expect(Festas.abertos(DateTime(2027, 2, 1)), 21);
      expect(Festas.ativa(DateTime(2027, 1, 3, 23, 59)), isTrue);
      expect(Festas.ativa(DateTime(2027, 1, 4)), isFalse);
    });

    test('prêmios: comuns 5 gemas, 10 a cada 7º dia e grandes no Natal, véspera, Réveillon e Ano Novo', () {
      expect(Festas.presente(0).gemas, 5);
      expect(Festas.presente(6).gemas, 10);
      expect(Festas.presente(10).nome, 'Véspera de Natal');
      expect(Festas.presente(11).gemas, 50);
      expect(Festas.presente(11).baus, 1);
      expect(Festas.presente(17).nome, 'Réveillon');
      expect(Festas.presente(18).gemas, 100);
      final baus = [for (var i = 0; i < Festas.dias; i++) Festas.presente(i).baus].fold(0, (a, b) => a + b);
      expect(baus, 4);
    });

    test('pegar: só dia aberto, uma vez, dá para pegar atrasado e Encaixa+ recebe em dobro', () async {
      final s = await servicosDeTeste(valores: {'gemas': 0});
      final p = s.progresso;
      final dia14 = DateTime(2026, 12, 14, 10);
      expect(p.festasProntas(dia14), 1);
      expect(await p.pegarPresenteDeFesta(1, dia14), isNull, reason: 'dia 15 ainda não abriu');
      expect((await p.pegarPresenteDeFesta(0, dia14))!.gemas, 5);
      expect(await p.pegarPresenteDeFesta(0, dia14), isNull, reason: 'só uma vez');
      expect(p.festasProntas(dia14), 0);
      // dia 25: pega o do Natal e ainda os que tinham ficado para trás
      final natal = DateTime(2026, 12, 25, 9);
      expect(p.festasProntas(natal), 11);
      final presente = (await p.pegarPresenteDeFesta(11, natal))!;
      expect((presente.gemas, presente.baus, presente.nome), (50, 1, 'Natal'));
      expect(p.gemas, 55);
      expect(p.baus, 1);
      final a = await servicosDeTeste(valores: {'gemas': 0, 'assinante': true});
      if (a.progresso.assinante) {
        expect((await a.progresso.pegarPresenteDeFesta(0, dia14))!.gemas, 10, reason: 'Encaixa+ em dobro');
      }
    });
  });

  group('eventos e promoção de temas', () {
    test('Natal e Ano Novo seguem um ao outro, sem sobrepor, cada um com o seu tema grátis e 30% nos temas', () {
      expect(eventoAtivo(DateTime(2026, 12, 13, 23))?.id, isNot('natal-2026'));
      expect(eventoAtivo(DateTime(2026, 12, 14))?.id, 'natal-2026');
      expect(eventoAtivo(DateTime(2026, 12, 26, 23, 59))?.id, 'natal-2026');
      expect(eventoAtivo(DateTime(2026, 12, 27))?.id, 'ano-novo-2027');
      expect(eventoAtivo(DateTime(2027, 1, 3, 23))?.id, 'ano-novo-2027');
      expect(eventoAtivo(DateTime(2027, 1, 4)), isNull);
      expect(TemaDeBlocos.porId('ano-novo').evento, 'ano-novo-2027');
      expect(TemaDeBlocos.porId('natal').evento, 'natal-2026');
      expect(descontoDosTemas(DateTime(2026, 12, 20)), 30);
      expect(descontoDosTemas(DateTime(2027, 1, 1)), 30);
      expect(descontoDosTemas(DateTime(2026, 11, 12)), 0);
      expect(multiplicadorDeGemas(DateTime(2026, 12, 22, 10)), 2);
    });

    test('preço com desconto e compra de tema pelo preço da promoção', () async {
      expect(precoComDesconto(150, 30), 105);
      expect(precoComDesconto(200, 30), 140);
      expect(precoComDesconto(300, 30), 210);
      expect(precoComDesconto(150, 0), 150);
      final s = await servicosDeTeste(valores: {'gemas': 120});
      final doce = TemaDeBlocos.porId('doce');
      expect(await s.progresso.comprarTema(doce), isFalse, reason: 'preço cheio (150) não cabe');
      expect(await s.progresso.comprarTema(doce, preco: precoComDesconto(doce.preco, 30)), isTrue);
      expect(s.progresso.gemas, 120 - 105);
    });
  });

  group('telas', () {
    testWidgets('calendário: dias abertos, pegos e trancados; tocar pega o presente', (tester) async {
      telaDeCelular(tester, tamanho: const Size(360, 1000));
      final s = await servicosDeTeste(
        valores: {
          'gemas': 20,
          'festasPegas': ['20261214', '20261215'],
        },
        hoje: DateTime(2026, 12, 25, 10),
      );
      await tester.pumpWidget(appDeTeste(s, tela: FestasTela(servicos: s)));
      await tester.pump();
      expect(find.text('Festas de fim de ano'), findsWidgets);
      expect(find.textContaining('presentes para pegar'), findsWidgets);
      await capturar(tester, '73-festas-calendario');
      await tester.tap(find.textContaining('25/12'));
      await tester.pump();
      expect(s.progresso.festasPegas, contains(20261225));
      expect(s.progresso.gemas, 70);
      expect(s.progresso.baus, 1);
      expect(find.textContaining('🎁'), findsOneWidget, reason: 'aviso do presente');
      expect(tester.takeException(), isNull);
    });

    testWidgets('calendário em tela ampliada (280x600, fonte 1,3x) não estoura', (tester) async {
      telaDeCelular(tester, tamanho: const Size(280, 600), fonte: 1.3);
      final s = await servicosDeTeste(valores: {'gemas': 20}, hoje: DateTime(2026, 12, 31, 22));
      await tester.pumpWidget(appDeTeste(s, tela: FestasTela(servicos: s)));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await capturar(tester, '77-festas-tela-ampliada');
    });

    testWidgets('tela inicial no Natal e no Ano Novo: tile das festas, banner com desconto e efeito de fundo', (
      tester,
    ) async {
      telaDeCelular(tester, tamanho: const Size(360, 800));
      for (final (nome, data, tipo) in [
        ('74-inicio-natal', DateTime(2026, 12, 20, 10), TipoDeFesta.natal),
        ('75-inicio-ano-novo', DateTime(2026, 12, 31, 22), TipoDeFesta.anoNovo),
      ]) {
        final s = await servicosDeTeste(valores: {'gemas': 80}, hoje: data);
        await tester.pumpWidget(appDeTeste(s, tela: InicioTela(servicos: s)));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('Festas de fim de ano'), findsWidgets);
        final festa = tester.widget<FestaAnimada>(find.byType(FestaAnimada));
        expect(festa.tipo, tipo);
        expect(find.textContaining('-30%'), findsOneWidget);
        await capturar(tester, nome);
        await tester.pumpWidget(const SizedBox());
      }
      // fora das festas: nada disso aparece
      final s = await servicosDeTeste(hoje: DateTime(2026, 11, 12, 9));
      await tester.pumpWidget(appDeTeste(s, tela: InicioTela(servicos: s)));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(FestaAnimada), findsNothing);
      expect(find.text('Festas de fim de ano'), findsNothing);
    });

    testWidgets('com "reduzir animações" ligado o efeito de fundo some', (tester) async {
      telaDeCelular(tester, tamanho: const Size(360, 800));
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final s = await servicosDeTeste(hoje: DateTime(2026, 12, 20, 10));
      await tester.pumpWidget(appDeTeste(s, tela: InicioTela(servicos: s)));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CustomPaint), findsWidgets);
      expect(find.byType(FestaAnimada), findsOneWidget);
      expect(find.descendant(of: find.byType(FestaAnimada), matching: find.byType(CustomPaint)), findsNothing);
    });

    testWidgets('Loja na promoção: preço riscado e compra pelo preço com desconto', (tester) async {
      telaDeCelular(tester, tamanho: const Size(360, 2600));
      final s = await servicosDeTeste(valores: {'gemas': 120}, hoje: DateTime(2026, 12, 20, 10));
      await tester.pumpWidget(appDeTeste(s, tela: LojaTela(servicos: s)));
      await tester.pumpAndSettle();
      expect(find.textContaining('Promoção de fim de ano'), findsOneWidget);
      expect(find.text(' 105'), findsOneWidget);
      await capturar(tester, '76-loja-promocao');
      await tester.tap(find.text(' 105'));
      await tester.pumpAndSettle();
      expect(s.progresso.gemas, 15);
      expect(s.progresso.temTema(TemaDeBlocos.porId('doce')), isTrue);
    });
  });
}
