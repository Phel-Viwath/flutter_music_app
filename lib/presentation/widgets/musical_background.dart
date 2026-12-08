import 'package:material_ui/material_ui.dart';

/// Paints the app's decorative music-note background.
class MusicalBackground extends StatelessWidget {
  const MusicalBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1A0B3D),
      child: const Stack(
        fit: StackFit.expand,
        children: [
          _Note(symbol: '♪', left: 0.08, top: 0.12, size: 92),
          _Note(symbol: '♫', right: 0.08, top: 0.09, size: 72),
          _Note(symbol: '♬', left: 0.05, top: 0.32, size: 62),
          _Note(symbol: '♭', right: 0.12, top: 0.30, size: 88),
          _Note(symbol: '♯', right: 0.04, top: 0.58, size: 58),
          _Note(symbol: '♩', left: 0.25, top: 0.64, size: 78),
          _Note(symbol: '𝄞', left: 0.02, bottom: 0.12, size: 64),
          _Note(symbol: '♮', right: 0.32, bottom: 0.14, size: 96),
          _Note(symbol: '♫', right: 0.02, bottom: 0.03, size: 52),
        ],
      ),
    );
  }
}

/// Places a single translucent music symbol at a relative screen position.
class _Note extends StatelessWidget {
  const _Note({
    required this.symbol,
    this.left,
    this.right,
    this.top,
    this.bottom,
    required this.size,
  });

  final String symbol;
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;
  final double size;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    return Positioned(
      left: left == null ? null : width * left!,
      right: right == null ? null : width * right!,
      top: top == null ? null : height * top!,
      bottom: bottom == null ? null : height * bottom!,
      child: Transform.rotate(
        angle: size / 500,
        child: Text(
          symbol,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.055),
            fontSize: size,
          ),
        ),
      ),
    );
  }
}
