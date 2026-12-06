import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/invite_code.dart';
import 'code_boxes.dart';

// THE SIX CODE BOXES THAT YOU CAN TYPE INTO
// AN INVISIBLE TEXT FIELD SITS ON TOP AND CATCHES THE TYPING
class InviteCodeInput extends StatefulWidget {
  const InviteCodeInput({
    super.key,
    required this.controller,
    required this.look,
    required this.onChanged,
  });

  final TextEditingController controller;
  final CodeBoxesLook look;
  final ValueChanged<String> onChanged;

  @override
  State<InviteCodeInput> createState() => _InviteCodeInputState();
}

class _InviteCodeInputState extends State<InviteCodeInput> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // REDRAW WHEN THE BOXES GAIN OR LOSE FOCUS, OR THE TEXT CHANGES
    _focusNode.addListener(_redraw);
    widget.controller.addListener(_redraw);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_redraw);
    _focusNode.dispose();
    super.dispose();
  }

  void _redraw() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // 1 - THE NEXT EMPTY BOX GETS A BLUE OUTLINE WHILE TYPING
    final code = widget.controller.text;
    int? activeBox;
    if (_focusNode.hasFocus && code.length < InviteCode.length) {
      activeBox = code.length;
    }

    // 2 - BOXES UNDERNEATH, INVISIBLE TEXT FIELD ON TOP
    return Stack(
      children: [
        CodeBoxes(code: code, look: widget.look, activeBox: activeBox),
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              autofocus: true,
              showCursor: false,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.visiblePassword,
              textCapitalization: TextCapitalization.characters,
              // KEEP ROOM UNDER THE BOXES IN VIEW ABOVE THE KEYBOARD,
              // SO "Found it" / "We couldn't find" AND PASTE STAY VISIBLE
              scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              inputFormatters: [
                TextInputFormatter.withFunction((oldValue, newValue) {
                  final cleanCode = InviteCode.clean(newValue.text);
                  return TextEditingValue(
                    text: cleanCode,
                    selection: TextSelection.collapsed(
                      offset: cleanCode.length,
                    ),
                  );
                }),
              ],
              onChanged: widget.onChanged,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
        ),
      ],
    );
  }
}
