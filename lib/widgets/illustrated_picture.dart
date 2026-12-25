import 'dart:math' as math;

import 'package:flutter/material.dart';

class IllustratedPicture extends StatelessWidget {
  final String emoji;
  final int? clockHour;
  final int? clockMinute;
  final double size;
  final int colorIndex;

  const IllustratedPicture({
    super.key,
    required this.emoji,
    this.clockHour,
    this.clockMinute,
    this.size = 68,
    this.colorIndex = 0,
  });

  static const _backgrounds = [
    Color(0xFFE5F3FF),
    Color(0xFFFFE9DF),
    Color(0xFFE7F7E9),
    Color(0xFFFFF3D6),
    Color(0xFFF0E8FF),
  ];

  static const _accents = [
    Color(0xFF2D7CC0),
    Color(0xFFEB7552),
    Color(0xFF419A5A),
    Color(0xFFCA8B1C),
    Color(0xFF7852C8),
  ];

  IconData get _icon {
    switch (emoji) {
      case '📖':
      case '📚':
      case '📕':
        return Icons.menu_book_rounded;
      case '✏️':
      case '✏':
      case '🖊️':
      case '🖊':
      case '🖋️':
        return Icons.edit_rounded;
      case '🚪':
        return Icons.door_front_door_rounded;
      case '🐶':
      case '🐱':
      case '🐕':
      case '🐈':
      case '🐰':
      case '🐇':
      case '🦊':
      case '🦁':
      case '🐻':
      case '🐼':
      case '🐸':
      case '🦎':
      case '🦉':
      case '🐪':
        return Icons.pets_rounded;
      case '🐦':
      case '🦋':
        return Icons.flutter_dash;
      case '🐟':
      case '🐠':
      case '🐡':
        return Icons.set_meal_rounded;
      case '☀️':
      case '🌞':
        return Icons.wb_sunny_rounded;
      case '🌙':
        return Icons.nightlight_round;
      case '🌳':
      case '🌿':
      case '🍃':
        return Icons.park_rounded;
      case '🌸':
      case '🌼':
      case '🌺':
        return Icons.local_florist_rounded;
      case '🍎':
      case '🍏':
      case '🍌':
      case '🍊':
      case '🍇':
      case '🍉':
      case '🍓':
        return Icons.local_grocery_store_rounded;
      case '🥗':
        return Icons.restaurant_rounded;
      case '🌾':
        return Icons.grass_rounded;
      case '🏜️':
        return Icons.landscape_rounded;
      case '🌹':
        return Icons.local_florist_rounded;
      case '🎨':
        return Icons.palette_rounded;
      case '🧳':
        return Icons.work_rounded;
      case '🎒':
        return Icons.school_rounded;
      case '🤝':
        return Icons.handshake_rounded;
      case '🇪🇬':
        return Icons.flag_rounded;
      case '🫁':
        return Icons.health_and_safety_rounded;
      case '🧠':
        return Icons.psychology_rounded;
      case '🏺':
        return Icons.account_balance_rounded;
      case '🛑':
        return Icons.stop_circle_rounded;
      case '⚡':
        return Icons.bolt_rounded;
      case '💡':
        return Icons.lightbulb_rounded;
      case '🔟':
      case '🔢':
        return Icons.numbers_rounded;
      case '👨':
      case '👩':
      case '👧':
      case '👋':
        return Icons.person_rounded;
      case '🟢':
      case '🔵':
      case '🟡':
        return Icons.circle_rounded;
      case '🏠':
      case '🏡':
        return Icons.home_rounded;
      case '🚗':
        return Icons.directions_car_rounded;
      case '🚌':
        return Icons.directions_bus_rounded;
      case '🧮':
      case '➕':
      case '➖':
      case '✖️':
      case '➗':
        return Icons.calculate_rounded;
      case '🔬':
      case '🧪':
        return Icons.science_rounded;
      case '💧':
      case '🌊':
        return Icons.water_drop_rounded;
      case '🌍':
        return Icons.public_rounded;
      case '⭐':
        return Icons.star_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paletteIndex = colorIndex % _backgrounds.length;
    final isClock = clockHour != null && clockMinute != null;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_backgrounds[paletteIndex], Colors.white],
        ),
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(
          color: _accents[paletteIndex].withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: _accents[paletteIndex].withValues(alpha: 0.12),
            blurRadius: 9,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: isClock
          ? IllustratedClockFace(
              hour: clockHour!,
              minute: clockMinute!,
            )
          : Icon(
              _icon,
              size: size * 0.58,
              color: _accents[paletteIndex],
            ),
    );
  }
}

class IllustratedClockFace extends StatelessWidget {
  final int hour;
  final int minute;
  final double size;

  const IllustratedClockFace({
    super.key,
    required this.hour,
    required this.minute,
    this.size = 130,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ClockPainter(hour: hour, minute: minute),
      ),
    );
  }
}

class _ClockPainter extends CustomPainter {
  final int hour;
  final int minute;

  const _ClockPainter({required this.hour, required this.minute});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    canvas.drawCircle(
      center,
      radius * 0.96,
      Paint()..color = const Color(0xFF354D70),
    );
    canvas.drawCircle(
      center,
      radius * 0.88,
      Paint()..color = const Color(0xFFFFFEF8),
    );

    final tickPaint = Paint()
      ..color = const Color(0xFF75859B)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.0, radius * 0.025);
    for (var tick = 0; tick < 60; tick++) {
      final angle = tick * math.pi / 30 - math.pi / 2;
      final major = tick % 5 == 0;
      final outer = radius * 0.8;
      final inner = radius * (major ? 0.68 : 0.75);
      canvas.drawLine(
        Offset(
          center.dx + math.cos(angle) * inner,
          center.dy + math.sin(angle) * inner,
        ),
        Offset(
          center.dx + math.cos(angle) * outer,
          center.dy + math.sin(angle) * outer,
        ),
        tickPaint
          ..strokeWidth = math.max(1.0, radius * (major ? 0.035 : 0.018)),
      );
    }

    final numberStyle = TextStyle(
      color: const Color(0xFF354D70),
      fontSize: math.max(7, radius * 0.14),
      fontWeight: FontWeight.w700,
    );
    for (var number = 1; number <= 12; number++) {
      final angle = number * math.pi / 6 - math.pi / 2;
      final text = TextPainter(
        text: TextSpan(text: '$number', style: numberStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final position = Offset(
        center.dx + math.cos(angle) * radius * 0.55 - text.width / 2,
        center.dy + math.sin(angle) * radius * 0.55 - text.height / 2,
      );
      text.paint(canvas, position);
    }

    final hourAngle = ((hour % 12) + minute / 60) * math.pi / 6 - math.pi / 2;
    final minuteAngle = minute * math.pi / 30 - math.pi / 2;
    canvas.drawLine(
      center,
      Offset(
        center.dx + math.cos(hourAngle) * radius * 0.43,
        center.dy + math.sin(hourAngle) * radius * 0.43,
      ),
      Paint()
        ..color = const Color(0xFF253C59)
        ..strokeWidth = math.max(2, radius * 0.09)
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      center,
      Offset(
        center.dx + math.cos(minuteAngle) * radius * 0.68,
        center.dy + math.sin(minuteAngle) * radius * 0.68,
      ),
      Paint()
        ..color = const Color(0xFFEF7657)
        ..strokeWidth = math.max(1.5, radius * 0.055)
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, radius * 0.075, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      radius * 0.045,
      Paint()..color = const Color(0xFFEF7657),
    );
  }

  @override
  bool shouldRepaint(covariant _ClockPainter oldDelegate) {
    return oldDelegate.hour != hour || oldDelegate.minute != minute;
  }
}
