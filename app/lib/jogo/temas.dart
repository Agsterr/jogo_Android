import 'dart:ui' show Color;

import 'bau.dart';

/// Visual das peças (6 cores). Itens cosméticos: gemas, assinatura ou evento.
class TemaDeBlocos {
  const TemaDeBlocos(
    this.id,
    this.nome,
    this.cores, {
    this.preco = 0,
    this.assinante = false,
    this.evento,
    this.marcoDias,
    this.passe = false,
    this.bau = false,
  });

  final String id;
  final String nome;
  final List<Color> cores;

  /// Preço em gemas (0 = grátis ou não se compra com gemas).
  final int preco;

  /// Só para assinantes Encaixa+.
  final bool assinante;

  /// Id do evento que libera o tema de graça enquanto durar.
  final String? evento;

  /// Prêmio de sequência: libera depois de tantos dias seguidos no Desafio do dia (fica para sempre).
  final int? marcoDias;

  /// Prêmio do nível 20 do Passe de temporada (fica para sempre).
  final bool passe;

  /// Sai nos baús de itens (ficam para sempre depois de abertos).
  final bool bau;

  static const classico = TemaDeBlocos('classico', 'Clássico', [
    Color(0xFFFF3D6E),
    Color(0xFFFF8A00),
    Color(0xFFFFD000),
    Color(0xFF00E08A),
    Color(0xFF00B4FF),
    Color(0xFFA64DFF),
  ]);

  static final todos = [
    classico,
    TemaDeBlocos('doce', 'Doce', [
      Color(0xFFFF8FB1),
      Color(0xFFFFB37A),
      Color(0xFFFFE38A),
      Color(0xFF9BE8B4),
      Color(0xFF8FD3FF),
      Color(0xFFC9A7FF),
    ], preco: 150),
    TemaDeBlocos('oceano', 'Oceano', [
      Color(0xFF0FB5AE),
      Color(0xFF2E86DE),
      Color(0xFF48DBFB),
      Color(0xFF1DD1A1),
      Color(0xFF5F27CD),
      Color(0xFFC8D6E5),
    ], preco: 200),
    TemaDeBlocos('neon', 'Neon', [
      Color(0xFFFF2E88),
      Color(0xFFFF6B00),
      Color(0xFFE5FF00),
      Color(0xFF00FF9C),
      Color(0xFF00E5FF),
      Color(0xFFB026FF),
    ], preco: 300),
    TemaDeBlocos('galaxia', 'Galáxia', [
      Color(0xFFE056FD),
      Color(0xFF686DE0),
      Color(0xFFF9CA24),
      Color(0xFF7ED6DF),
      Color(0xFF4834D4),
      Color(0xFFFFFFFF),
    ], assinante: true),
    TemaDeBlocos('festival', 'Festival', [
      Color(0xFFFF1F8F),
      Color(0xFFFF6A00),
      Color(0xFFFFEA00),
      Color(0xFF39FF14),
      Color(0xFF00F0FF),
      Color(0xFF8B5CFF),
    ], evento: 'festival-2026'),
    TemaDeBlocos('natal', 'Natal', [
      Color(0xFFE53935),
      Color(0xFF2E7D32),
      Color(0xFFFFD54F),
      Color(0xFFFFFFFF),
      Color(0xFF66BB6A),
      Color(0xFFC62828),
    ], evento: 'natal-2026'),
    TemaDeBlocos('ano-novo', 'Ano Novo', [
      Color(0xFFFFD54F),
      Color(0xFFE0E0E0),
      Color(0xFFFFE9A8),
      Color(0xFF5C6BC0),
      Color(0xFFF8BBD0),
      Color(0xFF283593),
    ], evento: 'ano-novo-2027'),
    TemaDeBlocos('chama', 'Chama', [
      Color(0xFFFF2D2D),
      Color(0xFFFF6A00),
      Color(0xFFFFB800),
      Color(0xFFFFE066),
      Color(0xFFFF4D8D),
      Color(0xFFC81D6B),
    ], marcoDias: 30),
    TemaDeBlocos('aurora', 'Aurora', [
      Color(0xFF00F5A0),
      Color(0xFF00D9F5),
      Color(0xFF7B61FF),
      Color(0xFFFF61D8),
      Color(0xFFFFE259),
      Color(0xFF5EFCE8),
    ], passe: true),
    // Temas que saem nos baús: o id é o do item (`tema-menta`...).
    for (final i in ItensDeBau.todos)
      if (i.categoria == Categoria.tema) TemaDeBlocos(i.id, i.nome, [for (final c in i.cores) Color(c)], bau: true),
  ];

  static TemaDeBlocos porId(String? id) => todos.firstWhere((t) => t.id == id, orElse: () => classico);
}
