import 'package:flutter/material.dart';
import '../models/models.dart';

/// Widget for rendering dynamic form fields based on document selection
class DynamicFormFields extends StatefulWidget {
  /// List of document fields to render
  final List<DocumentField> fields;

  /// Current field values
  final Map<String, String> values;

  /// Callback when field values change
  final void Function(Map<String, String>) onChanged;

  /// Whether to show field labels
  final bool showLabels;

  /// Primary color for styling
  final Color? primaryColor;

  /// Background color
  final Color? backgroundColor;

  const DynamicFormFields({
    super.key,
    required this.fields,
    required this.values,
    required this.onChanged,
    this.showLabels = true,
    this.primaryColor = Colors.blue,
    this.backgroundColor = Colors.white,
  });

  @override
  State<DynamicFormFields> createState() => _DynamicFormFieldsState();
}

class _DynamicFormFieldsState extends State<DynamicFormFields> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  @override
  void didUpdateWidget(DynamicFormFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update controllers when values change externally
    for (final field in widget.fields) {
      final controller = _controllers[field.paramname];
      final currentValue = widget.values[field.paramname] ?? '';
      if (controller != null && controller.text != currentValue) {
        controller.text = currentValue;
      }
    }
  }

  @override
  void dispose() {
    // Dispose all controllers
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _initializeControllers() {
    for (final field in widget.fields) {
      final fieldValue = widget.values[field.paramname] ?? '';
      _controllers[field.paramname] = TextEditingController(text: fieldValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: widget.fields.map((field) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildField(field),
        );
      }).toList(),
    );
  }

  Widget _buildField(DocumentField field) {
    // Get or create controller for this field
    final controller = _controllers[field.paramname] ??= TextEditingController();

    // Handle different field types based on valuelist
    if (field.valuelist != null) {
      // If valuelist is a List, create a dropdown
      if (field.valuelist is List) {
        final options = (field.valuelist as List).map((e) => e.toString()).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showLabels && field.label.isNotEmpty) ...[
              Text(
                field.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
            ],
            DropdownButtonFormField<String>(
              value: controller.text.isNotEmpty ? controller.text : null,
              decoration: InputDecoration(
                hintText: field.example ?? 'Select ${field.label}',
                hintStyle: TextStyle(color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                filled: true,
                fillColor: widget.backgroundColor,
              ),
              items: options.map((option) {
                return DropdownMenuItem(
                  value: option,
                  child: Text(option),
                );
              }).toList(),
              onChanged: (value) {
                controller.text = value ?? '';
                final newValues = Map<String, String>.from(widget.values);
                newValues[field.paramname] = value ?? '';
                widget.onChanged(newValues);
              },
            ),
          ],
        );
      }
      // If valuelist is a String, treat it as a hint/example
      else if (field.valuelist is String) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showLabels && field.label.isNotEmpty) ...[
              Text(
                field.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: field.example ?? field.valuelist.toString(),
                hintStyle: TextStyle(color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                filled: true,
                fillColor: widget.backgroundColor,
              ),
              onChanged: (value) {
                final newValues = Map<String, String>.from(widget.values);
                newValues[field.paramname] = value;
                widget.onChanged(newValues);
              },
            ),
          ],
        );
      }
    }

    // Default to TextField for other cases
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showLabels && field.label.isNotEmpty) ...[
          Text(
            field.label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: field.example ?? 'Enter ${field.label}',
            hintStyle: TextStyle(color: Colors.grey.shade500),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            filled: true,
            fillColor: widget.backgroundColor,
          ),
          onChanged: (value) {
            final newValues = Map<String, String>.from(widget.values);
            newValues[field.paramname] = value;
            widget.onChanged(newValues);
          },
        ),
      ],
    );
  }
}
