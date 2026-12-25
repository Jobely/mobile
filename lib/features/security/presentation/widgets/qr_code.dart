import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

/// QR code dessiné sur l'appareil : son contenu ne part nulle part. Toujours noir
/// sur blanc, même en thème sombre, pour rester lisible par un appareil photo.
class QrCodeView extends StatefulWidget {
  const QrCodeView({required this.data, required this.label, super.key});

  final String data;
  final String label;

  @override
  State<QrCodeView> createState() => _QrCodeViewState();
}

class _QrCodeViewState extends State<QrCodeView> {
  late QrImage _image = _build();

  QrImage _build() =>
      QrImage(QrCode(payload: QrPayload.fromString(widget.data)));

  @override
  void didUpdateWidget(QrCodeView old) {
    super.didUpdateWidget(old);
    if (old.data != widget.data) _image = _build();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: widget.label,
    child: Container(
      width: 220,
      height: 220,
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: CustomPaint(painter: _QrPainter(_image)),
    ),
  );
}

class _QrPainter extends CustomPainter {
  const _QrPainter(this.image);

  final QrImage image;

  @override
  void paint(Canvas canvas, Size size) {
    final double cell = size.width / image.moduleCount;
    // Sans lissage : aucun filet clair entre deux cases voisines.
    final Paint black = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (int r = 0; r < image.moduleCount; r++) {
      for (int c = 0; c < image.moduleCount; c++) {
        if (image.isDark(r, c)) {
          canvas.drawRect(
            Rect.fromLTRB(c * cell, r * cell, (c + 1) * cell, (r + 1) * cell),
            black,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.image != image;
}
