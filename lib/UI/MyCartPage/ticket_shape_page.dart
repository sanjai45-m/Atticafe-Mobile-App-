import '../../app_imports.dart';

class TicketShape extends ShapeBorder {
  final double cornerRadius;

  TicketShape({this.cornerRadius = 16}); // <--- Add corner radius

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final path = Path();
    const cutoutRadius = 14.0; // Circle cutout radius

    path.moveTo(rect.left + cornerRadius, rect.top);

    path.lineTo(rect.right - cornerRadius, rect.top);
    path.quadraticBezierTo(rect.right, rect.top, rect.right, rect.top + cornerRadius);

    path.lineTo(rect.right, rect.center.dy - cutoutRadius);
    path.arcToPoint(
      Offset(rect.right, rect.center.dy + cutoutRadius),
      radius: Radius.circular(cutoutRadius),
      clockwise: false,
    );

    path.lineTo(rect.right, rect.bottom - cornerRadius);
    path.quadraticBezierTo(rect.right, rect.bottom, rect.right - cornerRadius, rect.bottom);

    path.lineTo(rect.left + cornerRadius, rect.bottom);
    path.quadraticBezierTo(rect.left, rect.bottom, rect.left, rect.bottom - cornerRadius);

    path.lineTo(rect.left, rect.center.dy + cutoutRadius);
    path.arcToPoint(
      Offset(rect.left, rect.center.dy - cutoutRadius),
      radius: Radius.circular(cutoutRadius),
      clockwise: false,
    );

    path.lineTo(rect.left, rect.top + cornerRadius);
    path.quadraticBezierTo(rect.left, rect.top, rect.left + cornerRadius, rect.top);

    path.close();
    return path;
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return getOuterPath(rect, textDirection: textDirection);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}