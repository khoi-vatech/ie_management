import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/material.dart';
import '../../../utils/app_extensions.dart';

import '../../../entities/dto/store_entity.dart';

class SafeStoresMultiDropdownWidget extends StatefulWidget {
  const SafeStoresMultiDropdownWidget({
    super.key,
    required this.size,
    required this.stores,
    required this.selectedStores,
    required this.onChanged,
  });

  final Size size;
  final List<StoreEntity> stores;
  final List<StoreEntity> selectedStores;
  final ValueChanged<List<StoreEntity>> onChanged;

  @override
  State<SafeStoresMultiDropdownWidget> createState() =>
      _SafeStoresMultiDropdownWidgetState();
}

class _SafeStoresMultiDropdownWidgetState
    extends State<SafeStoresMultiDropdownWidget> {
  // Controller của lib (đa số bản mới dùng MultiSelectController)
  late final MultiSelectController<StoreEntity> _controller;

  bool _alive = true;

  @override
  void initState() {
    super.initState();
    _controller = MultiSelectController<StoreEntity>([]);
    // đồng bộ selected ban đầu nếu cần
    if (widget.selectedStores.isNotEmpty) {
      _controller.value = widget.selectedStores;
    }
  }

  @override
  void dispose() {
    _alive = false;
    // đóng overlay nếu đang mở, rồi dispose controller
    _controller.dispose();
    super.dispose();
  }

  Future<List<StoreEntity>> _futureRequest(String value) async {
    // Nếu widget đã dispose, trả về rỗng
    if (!_alive || !mounted) return const [];

    final latin = (value.toLatin ?? '').toLowerCase().trim();
    if (latin.isEmpty) {
      return List<StoreEntity>.from(widget.stores);
    }
    final filtered = widget.stores.where((store) {
      final name = (store.name?.toLatin ?? '').toLowerCase();
      final id = (store.id.toLatin ?? '').toLowerCase();
      return name.contains(latin) || id.contains(latin);
    }).toList();

    // Trước khi trả kết quả, kiểm tra lại alive/mounted
    if (!_alive || !mounted) return const [];
    return filtered;
  }

  void _safeOnListChanged(List<StoreEntity> values) {
    if (!_alive || !mounted) return;
    widget.onChanged(values);
  }

  void _removeOne(StoreEntity store) {
    if (!_alive || !mounted) return;
    _controller.remove(store);
    final newList = widget.selectedStores
        .where((s) => s.id != store.id)
        .toList();
    widget.onChanged(newList);
    setState(() {}); // cập nhật header chips
  }

  void _clearAll() {
    if (!_alive || !mounted) return;
    _controller.clear();
    widget.onChanged(const []);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;

    return CustomDropdown<StoreEntity>.multiSelectSearchRequest(
      // ✅ Dùng controller bên trong widget để chủ động dispose
      multiSelectController: _controller,

      items: widget.stores, // list gốc (có thể rỗng)
      futureRequest: _futureRequest,

      onListChanged: _safeOnListChanged,

      decoration: CustomDropdownDecoration(
        searchFieldDecoration: SearchFieldDecoration(
          fillColor: Theme.of(context).cardColor,
        ),
        closedFillColor: Theme.of(context).cardColor,
        expandedFillColor: Theme.of(context).cardColor,
        listItemDecoration: ListItemDecoration(
          selectedColor: Colors.green.withValues(alpha: 0.2),
          highlightColor: Colors.green.withValues(alpha: 0.1),
        ),
      ),

      noResultFoundBuilder: (context, text) => const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('No stores found'),
      ),

      closedHeaderPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      hideSelectedFieldWhenExpanded: true,

      headerListBuilder: (context, selectedItems, enabled) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: size.height * 0.2),
            child: selectedItems.isNotEmpty
                ? Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: selectedItems.map((store) {
                            return Chip(
                              label: Text('${store.id}: ${store.name}'),
                              onDeleted: enabled
                                  ? () => _removeOne(store)
                                  : null,
                            );
                          }).toList(),
                        ),
                      ),
                      IconButton(
                        onPressed: _clearAll,
                        icon: const Icon(Icons.clear),
                      ),
                    ],
                  )
                : const Chip(label: Text('*')),
          ),
        );
      },

      listItemBuilder: (context, item, isSelected, onItemSelect) {
        return ListTile(
          title: Text(item.name ?? ''),
          subtitle: Text('ID: ${item.id}'),
          trailing: isSelected
              ? const Icon(Icons.check_box_rounded, color: Colors.green)
              : const Icon(
                  Icons.check_box_outline_blank_rounded,
                  color: Colors.green,
                ),
          onTap: () {
            if (!_alive || !mounted) return;
            onItemSelect();
          },
        );
      },

      listItemPadding: EdgeInsets.zero,
      itemsListPadding: EdgeInsets.zero,

      hintBuilder: (context, hint, enabled) => const Padding(
        padding: EdgeInsets.all(8.0),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Chip(label: Text('*')),
        ),
      ),

      expandedHeaderPadding: EdgeInsets.zero,
      overlayHeight: size.height * 0.5,
    );
  }
}
