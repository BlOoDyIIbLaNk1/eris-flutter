import 'package:flutter/material.dart';

const erisLime = Color(0xFFD5FF3F);
const erisPanel = Color(0xFF151519);

class ErisBackground extends StatelessWidget {
  final Widget child;
  final int variant;
  const ErisBackground({super.key, required this.child, this.variant = 0});
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
    const ColoredBox(color: Color(0xFF09090B)),
    IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _ErisLines(variant)))),
    child,
  ]);
}

class _ErisLines extends CustomPainter {
  final int variant;
  const _ErisLines(this.variant);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final lime = Paint()
      ..color = erisLime.withValues(alpha: .66)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.bevel
      ..style = PaintingStyle.stroke;
    final soft = Paint()
      ..color = erisLime.withValues(alpha: .42)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.bevel
      ..style = PaintingStyle.stroke;
    void trace(Paint paint, List<Offset> points) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) { path.lineTo(point.dx, point.dy); }
      canvas.drawPath(path, paint);
    }
    switch (variant % 6) {
      case 0:
        trace(lime, [Offset(-15, h * .24), Offset(w * .13, h * .10), Offset(w * .34, h * .10)]);
        trace(soft, [Offset(w * .80, 0), Offset(w * .66, h * .15)]);
        trace(lime, [Offset(-10, h * .76), Offset(w * .15, h * .59)]);
        trace(soft, [Offset(w * .68, h * .88), Offset(w * .87, h * .88), Offset(w + 15, h * .72)]);
      case 1:
        trace(lime, [Offset(-20, h * .34), Offset(w * .16, h * .08)]);
        trace(soft, [Offset(w * .36, -10), Offset(w * .24, h * .17)]);
        trace(lime, [Offset(w * .83, h * .89), Offset(w + 20, h * .62)]);
        trace(soft, [Offset(w * .57, h + 10), Offset(w * .71, h * .81)]);
      case 2:
        trace(lime, [Offset(-10, h * .20), Offset(w * .12, h * .20), Offset(w * .21, h * .07)]);
        trace(soft, [Offset(w * .48, -10), Offset(w * .39, h * .13), Offset(w * .30, h * .13)]);
        trace(lime, [Offset(w + 10, h * .68), Offset(w * .87, h * .68), Offset(w * .76, h * .85)]);
        trace(soft, [Offset(-10, h * .80), Offset(w * .10, h * .80), Offset(w * .18, h * .69)]);
      case 3:
        trace(lime, [Offset(w * .06, h * .09), Offset(w * .06, h * .51), Offset(w * .17, h * .65)]);
        trace(soft, [Offset(w * .23, -10), Offset(w * .23, h * .14)]);
        trace(lime, [Offset(w * .94, h * .30), Offset(w * .94, h * .75), Offset(w * .82, h * .89)]);
        trace(soft, [Offset(w * .73, h + 10), Offset(w * .73, h * .86)]);
      case 4:
        trace(lime, [Offset(w * .04, h * .35), Offset(w * .04, h * .10), Offset(w * .25, h * .10)]);
        trace(soft, [Offset(w * .40, 0), Offset(w * .29, h * .15)]);
        trace(lime, [Offset(w * .96, h * .62), Offset(w * .96, h * .88), Offset(w * .76, h * .88)]);
        trace(soft, [Offset(w * .58, h + 10), Offset(w * .69, h * .84)]);
      case 5:
        trace(lime, [Offset(-10, h * .15), Offset(w * .16, h * .32), Offset(-10, h * .48)]);
        trace(soft, [Offset(w * .27, -10), Offset(w * .19, h * .10)]);
        trace(lime, [Offset(w + 10, h * .51), Offset(w * .84, h * .68), Offset(w + 10, h * .85)]);
        trace(soft, [Offset(w * .67, h + 10), Offset(w * .76, h * .87)]);
    }
  }

  @override
  bool shouldRepaint(covariant _ErisLines oldDelegate) => oldDelegate.variant != variant;
}

const erisGallery = <String>[
  'assets/gta/launch-24.jpg',
  'assets/gta/launch-15.jpg',
  'assets/gta/launch-22.jpg',
  'assets/gta/launch-27.jpg',
  'assets/gta/launch-17.jpg',
  'assets/gta/launch-13.jpg',
];

class ErisGalleryBanner extends StatelessWidget {
  final int initialImage;
  final double height;
  final Widget overlay;
  const ErisGalleryBanner({super.key, this.initialImage = 0, required this.height, required this.overlay});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Stack(fit: StackFit.expand, children: [
      Image.asset(erisGallery[initialImage % erisGallery.length], fit: BoxFit.cover, alignment: Alignment.center),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Color(0xE609090B), Color(0x7709090B), Color(0x4409090B)]))),
      overlay,
    ])),
  );
}

class ErisCollectionHero extends StatelessWidget {
  const ErisCollectionHero({super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final small = constraints.maxWidth < 640;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: erisLime.withValues(alpha: .6)), borderRadius: BorderRadius.circular(11)),
        child: ErisGalleryBanner(height: small ? 310 : 400, overlay: Padding(
          padding: EdgeInsets.all(small ? 22 : 42),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            FittedBox(fit: BoxFit.scaleDown, child: Text('THE SLOW\nDIE FAST.', style: TextStyle(color: Colors.white, fontSize: small ? 44 : 72, height: .9, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, letterSpacing: -2))),
            const SizedBox(height: 18),
            const Text('LA COLLECTION ERIS', style: TextStyle(color: erisLime, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const SizedBox(height: 10),
            Container(width: 60, height: 4, color: erisLime),
          ]),
        )),
      ),
    );
  });
}

class ErisPageBanner extends StatelessWidget {
  final int initialImage;
  final String label;
  const ErisPageBanner({super.key, this.initialImage = 0, required this.label});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final small = constraints.maxWidth < 640;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(border: Border.all(color: erisLime.withValues(alpha: .6)), borderRadius: BorderRadius.circular(11)),
      child: ErisGalleryBanner(initialImage: initialImage, height: small ? 170 : 230, overlay: Padding(
        padding: EdgeInsets.all(small ? 22 : 34),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), color: erisLime, child: const Text('ERIS  /  VICE CITY', style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5))),
          const SizedBox(height: 12),
          Text(label, style: TextStyle(color: Colors.white, fontSize: small ? 24 : 36, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, letterSpacing: -.4)),
          const SizedBox(height: 10),
          Container(width: 60, height: 4, color: erisLime),
        ]),
      )),
    );
  });
}

class ErisHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  const ErisHeading({super.key, required this.eyebrow, required this.title, this.subtitle});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(eyebrow, style: const TextStyle(color: erisLime, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2)),
    const SizedBox(height: 10),
    Text(title, style: const TextStyle(color: Colors.white, fontSize: 30, height: 1.05, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, letterSpacing: -.5)),
    if (subtitle != null) ...[const SizedBox(height: 9), Text(subtitle!, style: const TextStyle(color: Color(0xFFADABB0), fontSize: 13))],
  ]);
}
