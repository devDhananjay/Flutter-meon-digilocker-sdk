import 'package:flutter/material.dart';
import '../models/models.dart';

/// Searchable dropdown widget for selecting documents
/// Note: This is a simplified version. For more advanced search functionality,
/// consider using a package like flutter_typeahead or searchable_dropdown
class DocumentDropdown extends StatefulWidget {
  /// List of documents to display
  final List<DocumentInfo> documents;

  /// Callback when a document is selected
  final void Function(DocumentInfo)? onSelect;

  /// Placeholder text for the search field
  final String placeholder;

  /// Whether the dropdown is disabled
  final bool disabled;

  /// Primary color for styling
  final Color? primaryColor;

  /// Background color
  final Color? backgroundColor;

  const DocumentDropdown({
    super.key,
    required this.documents,
    this.onSelect,
    this.placeholder = 'Search and select a document...',
    this.disabled = false,
    this.primaryColor = Colors.blue,
    this.backgroundColor = Colors.white,
  });

  @override
  State<DocumentDropdown> createState() => _DocumentDropdownState();
}

class _DocumentDropdownState extends State<DocumentDropdown> {
  DocumentInfo? _selectedDocument;
  final TextEditingController _searchController = TextEditingController();
  List<DocumentInfo> _filteredDocuments = [];
  bool _isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    _filteredDocuments = widget.documents;
  }

  @override
  void didUpdateWidget(DocumentDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.documents != widget.documents) {
      _filteredDocuments = widget.documents;
      _selectedDocument = null;
      _searchController.clear();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterDocuments(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredDocuments = widget.documents;
      } else {
        _filteredDocuments = widget.documents.where((doc) {
          return doc.description.toLowerCase().contains(query.toLowerCase()) ||
                 doc.doctype.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  void _selectDocument(DocumentInfo document) {
    setState(() {
      _selectedDocument = document;
      _searchController.text = document.description;
      _isDropdownOpen = false;
    });
    widget.onSelect?.call(document);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search field
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: widget.placeholder,
            hintStyle: TextStyle(color: Colors.grey.shade500),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            filled: true,
            fillColor: widget.disabled ? Colors.grey.shade100 : widget.backgroundColor,
            suffixIcon: IconButton(
              icon: Icon(
                _isDropdownOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                color: widget.primaryColor,
              ),
              onPressed: widget.disabled ? null : () {
                setState(() {
                  _isDropdownOpen = !_isDropdownOpen;
                });
              },
            ),
          ),
          enabled: !widget.disabled,
          onChanged: _filterDocuments,
          onTap: widget.disabled ? null : () {
            setState(() {
              _isDropdownOpen = true;
            });
          },
        ),

        // Dropdown list
        if (_isDropdownOpen && _filteredDocuments.isNotEmpty) ...[
          const SizedBox(height: 4),
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: widget.backgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.1 * 255).round()),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _filteredDocuments.length,
              itemBuilder: (context, index) {
                final document = _filteredDocuments[index];
                final isSelected = _selectedDocument == document;

                return InkWell(
                  onTap: () => _selectDocument(document),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? widget.primaryColor?.withAlpha((0.1 * 255).round()) : null,
                      border: index < _filteredDocuments.length - 1
                          ? Border(bottom: BorderSide(color: Colors.grey.shade200))
                          : null,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                document.description,
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                                  color: isSelected ? widget.primaryColor : Colors.black87,
                                ),
                              ),
                              if (document.requiredParameters.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  '${document.requiredParameters.length} field${document.requiredParameters.length == 1 ? '' : 's'} required',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (isSelected) ...[
                          Icon(
                            Icons.check,
                            color: widget.primaryColor,
                            size: 20,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],

        // No results message
        if (_isDropdownOpen && _filteredDocuments.isEmpty && widget.documents.isNotEmpty) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: widget.backgroundColor,
            ),
            child: Text(
              'No documents found',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
