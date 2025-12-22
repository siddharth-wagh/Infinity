import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Government-style Signature Pad Widget
class SignaturePadWidget extends StatefulWidget {
  final Color strokeColor;
  final double strokeWidth;
  final Color backgroundColor;
  final Function(Uint8List?) onSignatureCaptured;

  const SignaturePadWidget({
    super.key,
    this.strokeColor = const Color(0xFF1A237E),
    this.strokeWidth = 3.0,
    this.backgroundColor = Colors.white,
    required this.onSignatureCaptured,
  });

  @override
  State<SignaturePadWidget> createState() => _SignaturePadWidgetState();
}

class _SignaturePadWidgetState extends State<SignaturePadWidget> {
  static const Color primaryNavy = Color(0xFF1A237E);
  static const Color accentGreen = Color(0xFF138808);
  static const Color warningRed = Color(0xFFD32F2F);
  static const Color borderGray = Color(0xFFE0E0E0);

  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];
  bool _hasSignature = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: primaryNavy.withOpacity(0.05),
              border: Border(bottom: BorderSide(color: borderGray)),
            ),
            child: Row(
              children: [
                const Icon(Icons.draw, size: 16, color: primaryNavy),
                const SizedBox(width: 8),
                const Text(
                  'SIGNATURE PAD',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    color: primaryNavy,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                if (_hasSignature)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: accentGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, size: 10, color: accentGreen),
                        SizedBox(width: 2),
                        Text(
                          'SIGNED',
                          style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: accentGreen),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          
          // Drawing area
          Container(
            height: 120,
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.backgroundColor,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: primaryNavy.withOpacity(0.3), style: BorderStyle.solid),
            ),
            child: Stack(
              children: [
                // Guide lines
                Positioned.fill(
                  child: CustomPaint(
                    painter: _GuideLinesPainter(),
                  ),
                ),
                // Signature
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: GestureDetector(
                    onPanStart: (details) {
                      setState(() {
                        _currentStroke = [details.localPosition];
                        _hasSignature = true;
                      });
                    },
                    onPanUpdate: (details) {
                      setState(() {
                        _currentStroke.add(details.localPosition);
                      });
                    },
                    onPanEnd: (details) {
                      setState(() {
                        _strokes.add(List.from(_currentStroke));
                        _currentStroke = [];
                      });
                    },
                    child: CustomPaint(
                      painter: _SignaturePainter(
                        strokes: _strokes,
                        currentStroke: _currentStroke,
                        strokeColor: widget.strokeColor,
                        strokeWidth: widget.strokeWidth,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),
                // Placeholder text
                if (!_hasSignature)
                  const Positioned.fill(
                    child: Center(
                      child: Text(
                        'Sign here',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _clear,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: warningRed,
                      side: const BorderSide(color: warningRed),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                    icon: const Icon(Icons.clear, size: 16),
                    label: const Text('CLEAR', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _hasSignature ? _saveSignature : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentGreen,
                      disabledBackgroundColor: Colors.grey.shade300,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                    icon: const Icon(Icons.check, size: 16, color: Colors.white),
                    label: const Text(
                      'USE SIGNATURE',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _clear() {
    setState(() {
      _strokes.clear();
      _currentStroke.clear();
      _hasSignature = false;
    });
    widget.onSignatureCaptured(null);
  }

  Future<void> _saveSignature() async {
    if (_strokes.isEmpty) return;

    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 400, 100));
      
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 400, 100),
        Paint()..color = widget.backgroundColor,
      );

      final paint = Paint()
        ..color = widget.strokeColor
        ..strokeWidth = widget.strokeWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      for (final stroke in _strokes) {
        if (stroke.length < 2) continue;
        final path = Path();
        path.moveTo(stroke.first.dx * 2, stroke.first.dy * 0.83);
        for (var i = 1; i < stroke.length; i++) {
          path.lineTo(stroke[i].dx * 2, stroke[i].dy * 0.83);
        }
        canvas.drawPath(path, paint);
      }

      final picture = recorder.endRecording();
      final image = await picture.toImage(400, 100);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      
      if (byteData != null) {
        widget.onSignatureCaptured(byteData.buffer.asUint8List());
      }
    } catch (e) {
      debugPrint('Error saving signature: $e');
    }
  }
}

class _GuideLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.2)
      ..strokeWidth = 1;
    
    // Bottom line for signature baseline
    canvas.drawLine(
      Offset(20, size.height * 0.75),
      Offset(size.width - 20, size.height * 0.75),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SignaturePainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;
  final Color strokeColor;
  final double strokeWidth;

  _SignaturePainter({
    required this.strokes,
    required this.currentStroke,
    required this.strokeColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path();
      path.moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    if (currentStroke.length >= 2) {
      final path = Path();
      path.moveTo(currentStroke.first.dx, currentStroke.first.dy);
      for (var i = 1; i < currentStroke.length; i++) {
        path.lineTo(currentStroke[i].dx, currentStroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}









