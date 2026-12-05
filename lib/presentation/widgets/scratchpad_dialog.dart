import 'package:flutter/material.dart';

class ScratchpadDialog extends StatefulWidget {
  const ScratchpadDialog({super.key});

  @override
  State<ScratchpadDialog> createState() => _ScratchpadDialogState();
}

class _ScratchpadDialogState extends State<ScratchpadDialog> {
  final List<List<Offset?>> _strokes = [];
  Color _strokeColor = const Color(0xFF1B4F9C);
  double _strokeWidth = 3.0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: size.width > 800 ? 750 : size.width * 0.95,
        height: size.height * 0.78,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.draw, color: Colors.white),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Bảng Nháp Điện Tử (Đặt tính & Tính nháp)',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.undo, color: Colors.white),
                    onPressed: _strokes.isEmpty
                        ? null
                        : () => setState(() => _strokes.removeLast()),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_sweep, color: Colors.white),
                    onPressed: () => setState(() => _strokes.clear()),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text('Màu bút: ', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  ...[
                    const Color(0xFF1B4F9C),
                    Colors.black87,
                    Colors.red.shade700,
                    Colors.green.shade700,
                  ].map((color) {
                    final selected = _strokeColor == color;
                    return GestureDetector(
                      onTap: () => setState(() => _strokeColor = color),
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? Colors.amber : Colors.grey.shade300,
                            width: selected ? 3 : 1,
                          ),
                        ),
                      ),
                    );
                  }),
                  const Spacer(),
                  SegmentedButton<double>(
                    segments: const [
                      ButtonSegment(value: 2.5, label: Text('Mảnh')),
                      ButtonSegment(value: 5.0, label: Text('Đậm')),
                    ],
                    selected: {_strokeWidth},
                    onSelectionChanged: (s) => setState(() => _strokeWidth = s.first),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                child: GestureDetector(
                  onPanStart: (details) => setState(() => _strokes.add([details.localPosition])),
                  onPanUpdate: (details) => setState(() => _strokes.last.add(details.localPosition)),
                  onPanEnd: (_) => setState(() => _strokes.last.add(null)),
                  child: CustomPaint(
                    painter: _ScratchpadPainter(
                      strokes: _strokes,
                      color: _strokeColor,
                      strokeWidth: _strokeWidth,
                    ),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScratchpadPainter extends CustomPainter {
  final List<List<Offset?>> strokes;
  final Color color;
  final double strokeWidth;

  _ScratchpadPainter({
    required this.strokes,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFFDF7));

    final gridPaint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;

    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    for (final stroke in strokes) {
      for (int i = 0; i < stroke.length - 1; i++) {
        final p1 = stroke[i];
        final p2 = stroke[i + 1];
        if (p1 != null && p2 != null) {
          canvas.drawLine(p1, p2, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScratchpadPainter oldDelegate) => true;
}
