import 'package:flutter/material.dart';

/// A condensed scoreboard face: the text fills the available width, then is
/// stretched vertically to use the height, up to [maxStretch]× its natural
/// proportions.
class BigClock extends StatelessWidget {
  const BigClock(this.text, {super.key, required this.color});

  final String text;
  final Color color;

  static const maxStretch = 1.4;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: color,
      fontSize: 100,
      fontWeight: FontWeight.w900,
      height: 1,
      letterSpacing: -2,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
        )..layout();
        final natural = painter.size;
        painter.dispose();
        final scaleX = box.maxWidth / natural.width;
        final scaleY = (box.maxHeight / natural.height).clamp(
          0.0,
          scaleX * maxStretch,
        );
        return Center(
          child: SizedBox(
            width: natural.width * scaleX,
            height: natural.height * scaleY,
            child: FittedBox(
              fit: BoxFit.fill,
              child: Text(text, style: style, textScaler: TextScaler.noScaling),
            ),
          ),
        );
      },
    );
  }
}
