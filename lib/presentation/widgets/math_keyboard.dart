import 'package:flutter/material.dart';

class MathKeyboard extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const MathKeyboard({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  void _insertText(String text) {
    final currentText = controller.text;
    final selection = controller.selection;
    final start = selection.start >= 0 ? selection.start : currentText.length;
    final end = selection.end >= 0 ? selection.end : currentText.length;

    final newText = currentText.replaceRange(start, end, text);
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + text.length),
    );
    onChanged(newText);
  }

  void _backspace() {
    final currentText = controller.text;
    if (currentText.isEmpty) return;

    final selection = controller.selection;
    final start = selection.start >= 0 ? selection.start : currentText.length;
    final end = selection.end >= 0 ? selection.end : currentText.length;

    if (start != end) {
      final newText = currentText.replaceRange(start, end, '');
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: start),
      );
      onChanged(newText);
    } else if (start > 0) {
      final newText = currentText.replaceRange(start - 1, start, '');
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: start - 1),
      );
      onChanged(newText);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = [
      ['7', '8', '9', '/'],
      ['4', '5', '6', ','],
      ['1', '2', '3', ' '],
      ['0', '⌫', 'Xóa hết'],
    ];

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.keyboard_alt_outlined, size: 16, color: Colors.grey.shade700),
              const SizedBox(width: 6),
              Text(
                'Bàn phím Toán học ("/" phân số, "," số thập phân)',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...rows.map((row) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: row.map((keyLabel) {
                  final isAction = keyLabel == '⌫' || keyLabel == 'Xóa hết';
                  final isSpecialMath = keyLabel == '/' || keyLabel == ',';
                  return Expanded(
                    flex: keyLabel == 'Xóa hết' ? 2 : 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Material(
                        color: isAction
                            ? Colors.red.shade50
                            : (isSpecialMath ? Colors.blue.shade50 : Colors.white),
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            if (keyLabel == '⌫') {
                              _backspace();
                            } else if (keyLabel == 'Xóa hết') {
                              controller.clear();
                              onChanged('');
                            } else {
                              _insertText(keyLabel);
                            }
                          },
                          child: Container(
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Text(
                              keyLabel == ' ' ? 'Dấu cách' : keyLabel,
                              style: TextStyle(
                                fontSize: keyLabel == ' ' || keyLabel == 'Xóa hết' ? 14 : 18,
                                fontWeight: FontWeight.bold,
                                color: isAction
                                    ? Colors.red.shade700
                                    : (isSpecialMath ? Colors.blue.shade800 : Colors.black87),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }
}
