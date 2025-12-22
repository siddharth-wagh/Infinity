import 'package:flutter/material.dart';

/// A Notion-style inline editable widget for DataTable cells
/// - Single tap to edit (no pen icon needed)
/// - Clean, minimal UI
/// - Hover effect for discoverability
class EditableDataCell extends StatefulWidget {
  final String initialValue;
  final Function(String newValue) onSave;
  final bool isBold;
  final TextInputType? keyboardType;
  final String? hintText;
  final int? maxLines;
  final EdgeInsets? padding;
  final TextAlign? textAlign;
  final Color? textColor;
  final double? fontSize;

  const EditableDataCell({
    Key? key,
    required this.initialValue,
    required this.onSave,
    this.isBold = false,
    this.keyboardType,
    this.hintText,
    this.maxLines = 1,
    this.padding,
    this.textAlign,
    this.textColor,
    this.fontSize,
  }) : super(key: key);

  @override
  State<EditableDataCell> createState() => _EditableDataCellState();
}

class _EditableDataCellState extends State<EditableDataCell> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _isEditing = false;
  bool _isHovering = false;
  late String _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.initialValue;
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode = FocusNode();
    
    // Auto-save when focus is lost
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && _isEditing) {
        _saveChanges();
      }
    });
  }

  @override
  void didUpdateWidget(EditableDataCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue && !_isEditing) {
      _currentValue = widget.initialValue;
      _controller.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _startEditing() {
    if (!_isEditing) {
      setState(() {
        _isEditing = true;
      });
      // Focus and select all text for easy editing
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusNode.requestFocus();
        _controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _controller.text.length,
        );
      });
    }
  }

  void _saveChanges() {
    final newValue = _controller.text.trim();
    if (newValue != _currentValue) {
      setState(() {
        _currentValue = newValue;
      });
      widget.onSave(newValue);
    }
    setState(() {
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final padding = widget.padding ?? 
        const EdgeInsets.symmetric(vertical: 10, horizontal: 8);
    final fontSize = widget.fontSize ?? 13;
    final textAlign = widget.textAlign ?? TextAlign.left;

    if (_isEditing) {
      return Padding(
        padding: padding,
        child: TextField(
          controller: _controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          maxLines: widget.maxLines,
          textAlign: textAlign,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: widget.isBold ? FontWeight.w600 : FontWeight.w400,
            color: widget.textColor,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            filled: true,
            fillColor: Colors.blue.shade50.withOpacity(0.5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: Colors.blue.shade300, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: Colors.blue.shade200, width: 1),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            isDense: true,
          ),
          onSubmitted: (_) => _saveChanges(),
        ),
      );
    }

    // View mode - Notion style with hover effect
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: _startEditing,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: _isHovering 
                ? Colors.grey.shade100.withOpacity(0.8)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Align(
            alignment: textAlign == TextAlign.center 
                ? Alignment.center
                : textAlign == TextAlign.right
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
            child: Text(
              _currentValue.isEmpty ? (widget.hintText ?? 'Tap to edit') : _currentValue,
              textAlign: textAlign,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: widget.isBold ? FontWeight.w600 : FontWeight.w400,
                color: _currentValue.isEmpty 
                    ? Colors.grey.shade400 
                    : (widget.textColor ?? Colors.black87),
              ),
              overflow: widget.maxLines == 1 
                  ? TextOverflow.ellipsis 
                  : TextOverflow.visible,
              maxLines: widget.maxLines,
            ),
          ),
        ),
      ),
    );
  }
}
