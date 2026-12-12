import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Efeito de fundo das festas: neve no Natal, brilhos dourados no Ano Novo.
enum TipoDeFesta { natal, anoNovo }

/// Partículas leves atrás do conteúdo (não pegam toque). Somem para quem pediu "reduzir animações" no Android.
class FestaAnimada extends StatefulWidget {
  const FestaAnimada({super.key, required this.tipo});

  final TipoDeFesta tipo;

  @override
  State<FestaAnimada> createState() => _FestaAnimadaState();
}

class _FestaAnimadaState extends State<FestaAnimada> with SingleTickerProviderStateMixin {
  late final _relogio = AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat();
  late final List<_Particula> _particulas = _criar(widget.tipo);

  static List<_Particula> _criar(TipoDeFesta tipo) {
    final r = math.Random(tipo == TipoDeFesta.natal ? 7 : 11);
    const brilhos = [Color(0xFFFFD54F), Color(0xFFFFFFFF), Color(0xFFFF8FD0), Color(0xFF7BE0FF), Color(0xFFFFE9A8)];
    return List.generate(
      tipo == TipoDeFesta.natal ? 44 : 36,
      (i) => _Particula(
        x: r.nextDouble(),
        y: r.nextDouble(),
        raio: tipo == TipoDeFesta.natal ? 1.5 + r.nextDouble() * 3 : 1.2 + r.nextDouble() * 2.4,
        voltas: 1 + r.nextInt(3),
        fase: r.nextDouble() * math.pi * 2,
        cor: tipo == TipoDeFesta.natal ? const Color(0xFFFFFFFF) : brilhos[r.nextInt(brilhos.length)],
      ),
    );
  }

  @override
  void dispose() {
    _relogio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _relogio,
        builder: (context, _) => CustomPaint(painter: _Pintor(widget.tipo, _particulas, _relogio.value)),
      ),
    );
  }
}

class _Particula {
  const _Particula({
    required this.x,
    required this.y,
    required this.raio,
    required this.voltas,
    required this.fase,
    required this.cor,
  });

  final double x, y, raio, fase;
  final int voltas;
  final Color cor;
}

class _Pintor extends CustomPainter {
  _Pintor(this.tipo, this.particulas, this.t);

  final TipoDeFesta tipo;
  final List<_Particula> particulas;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particulas) {
      final volta = (t * p.voltas + p.fase) * 2 * math.pi;
      if (tipo == TipoDeFesta.natal) {
        // Neve: desce devagar, balançando de leve.
        final y = (p.y + t * p.voltas) % 1.0;
        final x = p.x + math.sin(volta) * 0.015;
        canvas.drawCircle(
          Offset(x * size.width, y * size.height),
          p.raio,
          Paint()..color = p.cor.withValues(alpha: 0.7),
        );
      } else {
        // Brilhos: sobem e piscam.
        final y = 1 - ((p.y + t * p.voltas) % 1.0);
        final x = p.x + math.sin(volta) * 0.01;
        final alpha = 0.25 + 0.65 * (math.sin(volta * 3).abs());
        final c = Offset(x * size.width, y * size.height);
        final paint = Paint()..color = p.cor.withValues(alpha: alpha);
        canvas.drawCircle(c, p.raio, paint);
        canvas.drawLine(c.translate(-p.raio * 2.2, 0), c.translate(p.raio * 2.2, 0), paint..strokeWidth = 0.8);
        canvas.drawLine(c.translate(0, -p.raio * 2.2), c.translate(0, p.raio * 2.2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Pintor antigo) => antigo.t != t;
}
