import 'package:apidash_design_system/apidash_design_system.dart';
import 'package:flutter/material.dart';

class ReadOnlyTextField extends StatefulWidget {
  const ReadOnlyTextField({
    super.key,
    this.initialValue,
    this.style,
    this.decoration,
  });

  final String? initialValue;
  final TextStyle? style;
  final InputDecoration? decoration;

  @override
  State<ReadOnlyTextField> createState() => _ReadOnlyTextFieldState();
}

class _ReadOnlyTextFieldState extends State<ReadOnlyTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant ReadOnlyTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      _controller.value = TextEditingValue(
        text: widget.initialValue ?? '',
        selection: TextSelection.collapsed(
          offset: (widget.initialValue ?? '').length,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      readOnly: true,
      controller: _controller,
      style: widget.style,
      decoration:
          widget.decoration ??
          const InputDecoration(
            isDense: true,
            border: InputBorder.none,
            contentPadding: kPv8,
          ),
    );
  }
}
