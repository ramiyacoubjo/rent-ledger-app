import 'package:flutter/material.dart';

import '../core/theme.dart';

class ScoopNavBar extends StatelessWidget {
  const ScoopNavBar({
    super.key,
    required this.index,
    required this.onChanged,
  });

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = [
    (Icons.home_outlined, 'الرئيسية'),
    (Icons.apartment_outlined, 'الوحدات'),
    (Icons.receipt_long_outlined, 'المصاريف'),
    (Icons.picture_as_pdf_outlined, 'تصدير'),
    (Icons.person_outline, 'الحساب'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomPaint(
              painter: _ScoopPainter(activeIndex: index, count: _items.length),
              child: const SizedBox(height: 68, width: double.infinity),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Row(
              children: List.generate(_items.length, (i) {
                final selected = i == index;
                final item = _items[i];
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      transform: Matrix4.translationValues(0, selected ? -22 : 0, 0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: selected ? 46 : 36,
                            height: selected ? 46 : 36,
                            decoration: BoxDecoration(
                              color: selected ? Colors.white : Colors.transparent,
                              shape: BoxShape.circle,
                              boxShadow: selected
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.25),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Icon(
                              item.$1,
                              size: selected ? 22 : 20,
                              color: selected ? AppColors.navText : AppColors.navText.withValues(alpha: 0.75),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: selected ? AppColors.navText : AppColors.navText.withValues(alpha: 0.7),
                              fontSize: 10,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoopPainter extends CustomPainter {
  _ScoopPainter({required this.activeIndex, required this.count});

  final int activeIndex;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.nav;
    final path = Path();
    final slot = size.width / count;
    final cx = slot * activeIndex + slot / 2;
    const radius = 28.0;
    const depth = 24.0;

    path.moveTo(0, 16);
    path.lineTo(cx - radius - 16, 16);
    path.cubicTo(cx - radius, 16, cx - radius, 16 + depth, cx, 16 + depth);
    path.cubicTo(cx + radius, 16 + depth, cx + radius, 16, cx + radius + 16, 16);
    path.lineTo(size.width, 16);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);

    final edge = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(path, edge);
  }

  @override
  bool shouldRepaint(covariant _ScoopPainter oldDelegate) =>
      oldDelegate.activeIndex != activeIndex || oldDelegate.count != count;
}
