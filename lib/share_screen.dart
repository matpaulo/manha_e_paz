import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'period.dart';
import 'theme.dart';
import 'verse.dart';

const watermark = 'Manhã e Paz';

/// Prévia do card; a imagem enviada tem 1080 × 1350 pixels.
class ShareScreen extends StatefulWidget {
  const ShareScreen({
    super.key,
    required this.verse,
    required this.period,
    required this.showWatermark,
  });

  final Verse verse;
  final Period period;
  final bool showWatermark;

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  final _cardKey = GlobalKey();
  bool _busy = false;

  Future<void> _share(BuildContext buttonContext) async {
    // O iPad precisa saber de onde abrir o menu de compartilhamento.
    final box = buttonContext.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final boundary = _cardKey.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await SharePlus.instance.share(ShareParams(
        files: [
          XFile.fromData(data!.buffer.asUint8List(), mimeType: 'image/png'),
        ],
        fileNameOverrides: ['${widget.verse.id}.png'],
        sharePositionOrigin: origin,
      ));
    } catch (error, stack) {
      debugPrint('Falha ao compartilhar: $error\n$stack');
      messenger.showSnackBar(
        const SnackBar(content: Text('Não foi possível compartilhar.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Compartilhar')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: FittedBox(
                      child: RepaintBoundary(
                        key: _cardKey,
                        child: _Card(
                          verse: widget.verse,
                          period: widget.period,
                          showWatermark: widget.showWatermark,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Builder(
                  builder: (buttonContext) => FilledButton.icon(
                    onPressed: _busy ? null : () => _share(buttonContext),
                    icon: const Icon(Icons.share),
                    label: const Text('Compartilhar imagem'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.verse,
    required this.period,
    required this.showWatermark,
  });

  final Verse verse;
  final Period period;
  final bool showWatermark;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final color = textColorFor(brightness);

    // Tamanho fixo e sem ampliação de fonte: a imagem sai igual em todo aparelho.
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: 360,
        height: 450,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradientFor(period, brightness),
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Center(
                // Versículos longos são reduzidos para caber.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 304,
                    child: Text(
                      verse.text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: color,
                        fontSize: 26,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // O crédito BLIVRE aparece sempre, inclusive no premium.
            Text(
              '${verse.reference} · BLIVRE',
              style: TextStyle(color: color, fontSize: 15),
            ),
            if (showWatermark) ...[
              const SizedBox(height: 20),
              Text(
                watermark,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
