import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class ExpandableText extends StatefulWidget {
  final String text;
  final String userName;
  final int maxLines;
  final TextStyle? style;
  final TextStyle? userNameStyle;

  const ExpandableText({
    super.key,
    required this.text,
    required this.userName,
    this.maxLines = 4,
    this.style,
    this.userNameStyle,
  });

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final textStyle =
        widget.style ?? const TextStyle(color: Colors.white, fontSize: 14);
    final userStyle =
        widget.userNameStyle ?? textStyle.copyWith(fontWeight: FontWeight.bold);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final span = TextSpan(
              text: widget.text,
              style: textStyle,
            );

            final tp = TextPainter(
              text: span,
              maxLines: widget.maxLines,
              textDirection: TextDirection.ltr,
            );

            tp.layout(maxWidth: constraints.maxWidth);

            if (tp.didExceedMaxLines) {
              return RichText(
                maxLines: _isExpanded ? null : widget.maxLines,
                overflow:
                    _isExpanded ? TextOverflow.clip : TextOverflow.ellipsis,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "${widget.userName} ",
                      style: userStyle,
                    ),
                    TextSpan(
                      text: widget.text,
                      style: textStyle,
                    ),
                    if (!_isExpanded)
                      TextSpan(
                        text: '... more',
                        style: textStyle.copyWith(
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.bold,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            setState(() {
                              _isExpanded = true;
                            });
                          },
                      ),
                  ],
                ),
              );
            } else {
              return RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "${widget.userName} ",
                      style: userStyle,
                    ),
                    TextSpan(
                      text: widget.text,
                      style: textStyle,
                    ),
                  ],
                ),
              );
            }
          },
        ),
        if (_isExpanded)
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = false;
              });
            },
            child: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                'less',
                style: textStyle.copyWith(
                  color: Colors.white.withOpacity(0.5),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
