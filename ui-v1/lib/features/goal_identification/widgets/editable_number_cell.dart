import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../shared/indian_currency_formatter.dart';

/// Notion-style inline editable number cell
/// - Single tap to edit (no icon)
/// - Hover effect for discoverability
/// - Auto-format numbers (Indian format for currency)
class EditableNumberCell extends StatefulWidget {
  final double value;
  final String hint;
  final Function(double) onChanged;
  final double? min;
  final double? max;
  final String? suffix;

  const EditableNumberCell({
    super.key,
    required this.value,
    required this.hint,
    required this.onChanged,
    this.min,
    this.max,
    this.suffix,
  });

  @override
  State<EditableNumberCell> createState() => _EditableNumberCellState();
}

class _EditableNumberCellState extends State<EditableNumberCell> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _isEditing = false;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatValue(widget.value));
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus && _isEditing) {
      _onEditingComplete();
    }
  }

  void _onEditingComplete() {
    // Extract value properly handling Indian comma formatting
    final value = widget.suffix == '₹' 
        ? IndianCurrencyFormatter.extractValue(_controller.text)
        : double.tryParse(_controller.text.replaceAll(',', '')) ?? 0.0;
    
    if (widget.min != null && value < widget.min!) {
      _controller.text = _formatValue(widget.min!);
      return;
    }
    
    if (widget.max != null && value > widget.max!) {
      _controller.text = _formatValue(widget.max!);
      return;
    }
    
    widget.onChanged(value);
    setState(() {
      _isEditing = false;
    });
  }

  String _formatValue(double value) {
    if (widget.suffix == '₹') {
      return NumberFormat('#,##,##0', 'en_IN').format(value);
    }
    return value.toStringAsFixed(0);
  }

  void _onTap() {
    setState(() {
      _isEditing = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isEditing) {
      // Edit mode
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFF3AA6FF),
            width: 2,
          ),
          color: const Color(0xFF3AA6FF).withOpacity(0.08),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: widget.suffix == '₹' 
                    ? [IndianCurrencyFormatter()]
                    : [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        TextInputFormatter.withFunction((oldValue, newValue) {
                          // Prevent multiple decimal points
                          if (newValue.text.split('.').length > 2) {
                            return oldValue;
                          }
                          return newValue;
                        }),
                      ],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE6F0FF),
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
                textAlign: widget.suffix == 'yrs' ? TextAlign.center : TextAlign.right,
                onSubmitted: (_) => _onEditingComplete(),
              ),
            ),
            if (widget.suffix != null) ...[
              const SizedBox(width: 4),
              Text(
                widget.suffix!,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.64),
                ),
              ),
            ],
          ],
        ),
      );
    }

    // View mode - Notion style with hover
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: _onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: _isHovering
                ? const Color(0xFF3AA6FF).withOpacity(0.12)
                : Colors.transparent,
            border: Border.all(
              color: _isHovering
                  ? const Color(0xFF3AA6FF).withOpacity(0.3)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Text(
                  _formatValue(widget.value),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE6F0FF),
                  ),
                  textAlign: widget.suffix == 'yrs' ? TextAlign.center : TextAlign.right,
                ),
              ),
              if (widget.suffix != null) ...[
                const SizedBox(width: 4),
                Text(
                  widget.suffix!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.64),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
