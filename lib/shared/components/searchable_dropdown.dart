import 'package:flutter/material.dart';

/// A searchable dropdown widget that allows users to search through a list of items
/// while also showing a dropdown of all available options.
///
/// This implementation uses [OverlayEntry] so options are rendered above surrounding
/// widgets, making taps/select interactions reliable inside scroll views and complex
/// layouts.
class SearchableDropdown<T> extends StatefulWidget {
  final List<T> items;
  final T? selectedItem;
  final String hintText;
  final String Function(T) itemLabel;
  final void Function(T?) onChanged;
  final String Function(T) searchLabel;
  final bool isLoading;

  const SearchableDropdown({
    super.key,
    required this.items,
    this.selectedItem,
    required this.hintText,
    required this.itemLabel,
    required this.onChanged,
    required this.searchLabel,
    this.isLoading = false,
  });

  @override
  State<SearchableDropdown<T>> createState() => _SearchableDropdownState<T>();
}

class _SearchableDropdownState<T> extends State<SearchableDropdown<T>> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();

  final GlobalKey _fieldKey = GlobalKey();

  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  @override
  void dispose() {
    _removeOverlay();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SearchableDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    // If list/loading state changed while open, refresh overlay so UI stays in sync.
    if (_isOpen &&
        (oldWidget.items != widget.items ||
            oldWidget.isLoading != widget.isLoading ||
            oldWidget.selectedItem != widget.selectedItem)) {
      _overlayEntry?.markNeedsBuild();
    }

    // Safety: close dropdown while loading to avoid selecting stale data.
    if (widget.isLoading && _isOpen) {
      _closeDropdown();
    }
  }

  void _toggleDropdown() {
    if (widget.isLoading) return;
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    if (_isOpen) return;

    _searchController.clear();
    _overlayEntry = _createOverlayEntry();
    final overlay = Overlay.of(context);
    overlay.insert(_overlayEntry!);

    setState(() {
      _isOpen = true;
    });

    // Delay focus request until overlay is inserted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isOpen) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  void _closeDropdown() {
    if (!_isOpen) return;
    _removeOverlay();
    _searchController.clear();
    _searchFocusNode.unfocus();

    if (mounted) {
      setState(() {
        _isOpen = false;
      });
    }
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  List<T> _getFilteredItems() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return widget.items;

    return widget.items.where((item) {
      return widget.searchLabel(item).toLowerCase().contains(query) ||
          widget.itemLabel(item).toLowerCase().contains(query);
    }).toList();
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? const Size(200, 48);

    return OverlayEntry(
      builder: (context) {
        final filteredItems = _getFilteredItems();

        return Stack(
          children: [
            // Outside tap dismiss barrier.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _closeDropdown,
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 4),
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: size.width,
                    maxWidth: size.width,
                    maxHeight: 280,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          decoration: InputDecoration(
                            hintText: 'Search...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onChanged: (_) {
                            _overlayEntry?.markNeedsBuild();
                          },
                        ),
                      ),
                      if (widget.isLoading)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (filteredItems.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('No items found'),
                        )
                      else
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            itemCount: filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              final isSelected = widget.selectedItem != null &&
                                  item == widget.selectedItem;

                              return ListTile(
                                dense: true,
                                selected: isSelected,
                                selectedTileColor: Colors.blue.shade50,
                                title: Text(
                                  widget.itemLabel(item),
                                  style: TextStyle(
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                subtitle: Text(
                                  widget.searchLabel(item),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                onTap: () {
                                  widget.onChanged(item);
                                  _closeDropdown();
                                },
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: InkWell(
        key: _fieldKey,
        onTap: _toggleDropdown,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.selectedItem != null
                      ? widget.itemLabel(widget.selectedItem as T)
                      : widget.hintText,
                  style: TextStyle(
                    color: widget.selectedItem != null
                        ? Colors.black87
                        : Colors.grey.shade600,
                    fontSize: 16,
                  ),
                ),
              ),
              if (widget.isLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  _isOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                  color: Colors.grey.shade600,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
