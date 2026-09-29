import 'package:flutter/material.dart';

/// The Fermachi mark: six rounded plots stepping down like a field, on a
/// 48-unit grid (brand/logo-mark.svg). [reversed] draws all-cream tiles for
/// dark surfaces; [chip] puts a rounded plate behind the colour mark.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 40, this.reversed = false, this.chip});
  final double size;
  final bool reversed;
  final Color? chip;

  static const _pos = [(5.5, 5.5), (18.5, 5.5), (31.5, 5.5), (5.5, 18.5), (18.5, 18.5), (5.5, 31.5)];
  static const _colors = [
    Color(0xFF1F5D3B), Color(0xFF3E8F63), Color(0xFFF0C552), Color(0xFF143A25), Color(0xFF1F5D3B), Color(0xFF3E8F63), //
  ];

  @override
  Widget build(BuildContext context) {
    final k = size / 48;
    final inner = SizedBox(
      width: size,
      height: size,
      child: Stack(children: [
        for (var i = 0; i < _pos.length; i++)
          Positioned(
            left: _pos[i].$1 * k,
            top: _pos[i].$2 * k,
            child: Container(
              width: 11 * k,
              height: 11 * k,
              decoration: BoxDecoration(
                color: reversed ? const Color(0xFFF6F1E4) : _colors[i],
                borderRadius: BorderRadius.circular(3 * k),
              ),
            ),
          ),
      ]),
    );
    if (chip == null) return inner;
    final pad = size * 0.16;
    final plate = size + pad * 2;
    return Container(
      width: plate,
      height: plate,
      decoration: BoxDecoration(color: chip, borderRadius: BorderRadius.circular(plate * 0.26)),
      alignment: Alignment.center,
      child: inner,
    );
  }
}
