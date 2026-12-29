import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../core/theme.dart';

/// Intrinsic-safe QR code widget using [QrPainter] directly so it always renders
/// cleanly inside Dialogs, AlertDialogs, BottomSheets, and Flutter Web without
/// triggering `LayoutBuilder` intrinsic dimension errors.
class PachQrCode extends StatelessWidget {
  final String data;
  final double size;

  const PachQrCode({
    super.key,
    required this.data,
    this.size = 190,
  });

  @override
  Widget build(BuildContext context) {
    if (data.trim().isEmpty) {
      return SizedBox(
        width: size,
        height: size,
        child: const Center(
          child: Text(
            'QR code unavailable',
            textAlign: TextAlign.center,
            style: TextStyle(color: PachColors.textMuted, fontSize: 13),
          ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: ColoredBox(
        color: Colors.white,
        child: CustomPaint(
          size: Size.square(size),
          painter: QrPainter(
            data: data,
            version: QrVersions.auto,
            errorCorrectionLevel: QrErrorCorrectLevel.M,
            gapless: true,
            eyeStyle: const QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: Color(0xFF000000),
            ),
            dataModuleStyle: const QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: Color(0xFF000000),
            ),
          ),
        ),
      ),
    );
  }
}
