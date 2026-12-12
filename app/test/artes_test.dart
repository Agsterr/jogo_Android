import 'package:encaixa/tema.dart';
import 'package:encaixa/telas/inicio_tela.dart';
import 'package:encaixa/widgets/mascote.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'suporte/capturas.dart';

/// Ícone e imagem de destaque da Play Store, com o mesmo desenho do jogo.
/// Gere com: flutter test test/artes_test.dart --dart-define=CAPTURAS=true (salva em docs/artes)
void main() {
  setUpAll(carregarFontes);

  Future<void> desenhar(
    WidgetTester tester,
    Size tamanho,
    Widget arte,
    String nome, {
    String pasta = '../docs/artes',
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = tamanho;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      appDeTeste(
        await servicosDeTeste(),
        tela: Material(type: MaterialType.transparency, child: arte),
      ),
    );
    await tester.pump();
    await capturar(tester, nome, pasta: pasta);
  }

  // Arte do mascote Quadrinho, desenhada em código: uma folha com todos os humores e um PNG de cada.
  testWidgets('mascote Quadrinho: folha e um PNG por humor', (tester) async {
    await desenhar(
      tester,
      const Size(1024, 300),
      DecoratedBox(
        decoration: const BoxDecoration(gradient: Cores.fundo),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final (humor, nome) in [
              (Humor.feliz, 'Feliz'),
              (Humor.festa, 'Festa'),
              (Humor.uau, 'Uau'),
              (Humor.triste, 'Triste'),
            ])
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Mascote(humor: humor, tamanho: 180),
                  Text(nome, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                ],
              ),
          ],
        ),
      ),
      'mascote-folha',
    );
    for (final (humor, nome) in [
      (Humor.feliz, 'feliz'),
      (Humor.festa, 'festa'),
      (Humor.uau, 'uau'),
      (Humor.triste, 'triste'),
    ]) {
      await desenhar(tester, const Size(512, 512), Mascote(humor: humor, tamanho: 512), 'mascote-$nome');
    }
  });

  testWidgets('ícone 512', (tester) async {
    await desenhar(
      tester,
      const Size(512, 512),
      const DecoratedBox(
        decoration: BoxDecoration(gradient: Cores.fundo),
        child: CustomPaint(painter: _Icone(), size: Size.infinite),
      ),
      'icone-512',
    );
  });

  // Ícone de Natal (temporada): o mesmo "T" de blocos com gorro de Papai Noel, em tons de Natal. O ícone padrão
  // continua em docs/artes; as duas versões ficam guardadas em android/icones (padrao e natal).
  testWidgets('ícone de Natal 512', (tester) async {
    await desenhar(
      tester,
      const Size(512, 512),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B5E3A), Color(0xFF0B2A1E)],
          ),
        ),
        child: CustomPaint(painter: _IconeNatal(neve: true), size: Size.infinite),
      ),
      'icone-natal-512',
      pasta: '../docs/artes/natal',
    );
  });

  testWidgets('ícone de Natal adaptativo (frente) 432', (tester) async {
    await desenhar(
      tester,
      const Size(432, 432),
      const Padding(
        padding: EdgeInsets.all(56),
        child: CustomPaint(painter: _IconeNatal(), size: Size.infinite),
      ),
      'icone-natal-adaptativo-frente',
      pasta: '../docs/artes/natal',
    );
  });

  // Frente do ícone adaptativo (fundo transparente; a área segura é o círculo de 66% do centro).
  testWidgets('ícone adaptativo (frente) 432', (tester) async {
    await desenhar(
      tester,
      const Size(432, 432),
      const Padding(
        padding: EdgeInsets.all(56),
        child: CustomPaint(painter: _Icone(), size: Size.infinite),
      ),
      'icone-adaptativo-frente',
    );
  });

  // Imagem de destaque da loja, uma por idioma (o texto é o único que muda).
  for (final (slogan, nome, pasta) in [
    ('Encaixe. Limpe. Combine as cores.', 'destaque-1024x500', '../docs/artes'),
    ('Fit. Clear. Match the colors.', 'destaque-en-1024x500', '../docs/play-store/en'),
    ('Encaja. Limpia. Combina los colores.', 'destaque-es-1024x500', '../docs/play-store/es'),
  ]) {
    testWidgets('imagem de destaque 1024x500 ($nome)', (tester) async {
      await desenhar(
        tester,
        const Size(1024, 500),
        DecoratedBox(
          decoration: const BoxDecoration(gradient: Cores.fundo),
          child: Stack(
            children: [
              const Positioned.fill(child: CustomPaint(painter: _Pilha())),
              Align(
                alignment: const Alignment(-0.75, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Logo(tamanho: 96),
                    const SizedBox(height: 12),
                    Text(
                      slogan,
                      style: const TextStyle(fontSize: 30, color: Cores.texto, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        nome,
        pasta: pasta,
      );
    });
  }
}

/// Peça em "T" centralizada, com margem para o recorte redondo do Android.
class _Icone extends CustomPainter {
  const _Icone();

  @override
  void paint(Canvas canvas, Size s) {
    final c = s.width * 0.22;
    final x = (s.width - 3 * c) / 2, y = (s.height - 2 * c) / 2;
    pintarBloco(canvas, Rect.fromLTWH(x, y, c, c), Cores.blocos[0]);
    pintarBloco(canvas, Rect.fromLTWH(x + c, y, c, c), Cores.blocos[2]);
    pintarBloco(canvas, Rect.fromLTWH(x + 2 * c, y, c, c), Cores.blocos[4]);
    pintarBloco(canvas, Rect.fromLTWH(x + c, y + c, c, c), Cores.blocos[5]);
  }

  @override
  bool shouldRepaint(_Icone antigo) => false;
}

/// Blocos empilhados no lado direito da imagem de destaque.
class _Pilha extends CustomPainter {
  const _Pilha();

  @override
  void paint(Canvas canvas, Size s) {
    const desenho = ['....3', '...33', '.2224', '11.44', '15554'];
    final c = s.height / 6.5;
    final x0 = s.width - c * 5.6, y0 = s.height - c * 5.3;
    for (var l = 0; l < desenho.length; l++) {
      for (var k = 0; k < 5; k++) {
        final ch = desenho[l][k];
        if (ch == '.') continue;
        pintarBloco(canvas, Rect.fromLTWH(x0 + k * c, y0 + l * c, c * 0.94, c * 0.94), Cores.blocos[int.parse(ch)]);
      }
    }
  }

  @override
  bool shouldRepaint(_Pilha antigo) => false;
}

/// O "T" de blocos do ícone, em cores de Natal, com gorro de Papai Noel no bloco do meio de cima.
class _IconeNatal extends CustomPainter {
  const _IconeNatal({this.neve = false});

  /// Pontinhos de neve no fundo (só no ícone quadrado; no adaptativo o fundo é do sistema).
  final bool neve;

  @override
  void paint(Canvas canvas, Size s) {
    if (neve) {
      for (final (fx, fy, fr) in const [
        (0.12, 0.14, 4.0),
        (0.30, 0.07, 3.0),
        (0.52, 0.10, 2.5),
        (0.76, 0.08, 4.0),
        (0.90, 0.20, 3.0),
        (0.08, 0.40, 3.0),
        (0.93, 0.46, 3.5),
        (0.15, 0.72, 4.0),
        (0.86, 0.74, 3.0),
        (0.30, 0.90, 3.0),
        (0.64, 0.92, 4.0),
        (0.50, 0.83, 2.5),
      ]) {
        canvas.drawCircle(Offset(fx * s.width, fy * s.height), fr, Paint()..color = const Color(0xB3FFFFFF));
      }
    }
    final c = s.width * 0.22;
    final x = (s.width - 3 * c) / 2, y = (s.height - 2 * c) / 2 + c * 0.1;
    const cores = [Color(0xFFE53935), Color(0xFFFFD54F), Color(0xFF43A047), Color(0xFFF5F5F5)];
    pintarBloco(canvas, Rect.fromLTWH(x, y, c, c), cores[0]);
    pintarBloco(canvas, Rect.fromLTWH(x + c, y, c, c), cores[1]);
    pintarBloco(canvas, Rect.fromLTWH(x + 2 * c, y, c, c), cores[2]);
    pintarBloco(canvas, Rect.fromLTWH(x + c, y + c, c, c), cores[3]);

    // Gorro de Papai Noel sobre o bloco dourado do meio.
    final topo = y + c * 0.04;
    final gorro = Path()
      ..moveTo(x + c * 1.02, topo)
      ..quadraticBezierTo(x + c * 1.15, topo - c * 0.85, x + c * 1.95, topo - c * 0.62)
      ..quadraticBezierTo(x + c * 2.0, topo - c * 0.2, x + c * 1.98, topo)
      ..close();
    canvas.drawPath(gorro, Paint()..color = const Color(0xFFD32F2F));
    canvas.drawPath(
      gorro,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = c * 0.04
        ..color = const Color(0xFF8E1B1B),
    );
    final aba = RRect.fromRectAndRadius(
      Rect.fromLTWH(x + c * 0.92, topo - c * 0.16, c * 1.16, c * 0.28),
      Radius.circular(c * 0.14),
    );
    canvas.drawRRect(aba, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(x + c * 1.95, topo - c * 0.64), c * 0.17, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_IconeNatal antigo) => false;
}
