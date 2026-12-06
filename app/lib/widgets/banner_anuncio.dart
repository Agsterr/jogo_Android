import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../servicos/anuncios.dart';
import '../servicos/progresso.dart';

/// Banner adaptativo no rodapé dos MENUS (nunca durante a partida). Some sozinho para quem
/// comprou "sem anúncios" (ou assina), fora do Android ou se o anúncio não carregar.
class BannerAnuncio extends StatefulWidget {
  const BannerAnuncio({super.key, required this.progresso});

  final Progresso progresso;

  /// ID do bloco de banner. Sem `--dart-define=ADMOB_BANNER`, usa o ID de teste do Google.
  static const _id = String.fromEnvironment('ADMOB_BANNER', defaultValue: 'ca-app-pub-3940256099942544/6300978111');

  @override
  State<BannerAnuncio> createState() => _BannerAnuncioState();
}

class _BannerAnuncioState extends State<BannerAnuncio> {
  BannerAd? _ad;
  bool _carregado = false;
  bool _pedido = false;

  static bool get _suportado => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    anunciosProntos.addListener(_carregar);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _carregar();
  }

  Future<void> _carregar() async {
    if (_pedido || !_suportado || !anunciosProntos.value || widget.progresso.livreDeAnuncios || !mounted) return;
    _pedido = true;
    final tamanho = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(MediaQuery.of(context).size.width.truncate());
    if (!mounted || tamanho == null) return;
    final ad = BannerAd(
      adUnitId: BannerAnuncio._id,
      size: tamanho,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _carregado = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    );
    setState(() => _ad = ad);
    await ad.load();
  }

  @override
  void dispose() {
    anunciosProntos.removeListener(_carregar);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.progresso,
      builder: (context, _) {
        final ad = _ad;
        if (widget.progresso.livreDeAnuncios || ad == null || !_carregado) return const SizedBox.shrink();
        return SafeArea(
          top: false,
          child: SizedBox(
            width: ad.size.width.toDouble(),
            height: ad.size.height.toDouble(),
            child: AdWidget(ad: ad),
          ),
        );
      },
    );
  }
}
