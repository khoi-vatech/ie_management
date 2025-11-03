import 'package:flutter/material.dart';
import '../utils/app_extensions.dart';
import '../entities/inventory_entity.dart';
import '../entities/item_inventory_entity.dart';
import '../utils/app_enums.dart';

class OptimizedInventoryTile extends StatefulWidget {
  final InventoryEntity inventory;
  final Function(InventoryEntity) exportPdf;
  final Function(InventoryEntity, {bool report, bool inList}) exportReport;
  final Function(InventoryEntity) showDrawer;

  const OptimizedInventoryTile({
    super.key,
    required this.inventory,
    required this.exportPdf,
    required this.exportReport,
    required this.showDrawer,
  });

  @override
  State<OptimizedInventoryTile> createState() => _OptimizedInventoryTileState();
}

class _OptimizedInventoryTileState extends State<OptimizedInventoryTile>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  ValueNotifier<bool> expanded = ValueNotifier(false);
  ValueNotifier<List<ItemInventoryEntity>> filteredItems = ValueNotifier([]);
  ValueNotifier<List<ItemInventoryEntity>> displayedItems = ValueNotifier([]);
  ValueNotifier<Map<String, (bool?, String)>> states = ValueNotifier({});
  final int pageSize = 20;
  final ValueNotifier<int> currentPage = ValueNotifier(1);

  final List<Map<String, String>> headers = [
    {'label': 'Mã SP', 'key': 'itemId', 'flex': '4'},
    {'label': 'Mã CH', 'key': 'storeId', 'flex': '4'},
    {'label': 'Barcode', 'key': 'barcode', 'flex': '6'},
    {'label': 'Khu vực', 'key': 'regionId', 'flex': '4'},
    {'label': 'Quầy', 'key': 'shelf', 'flex': '3'},
    {'label': 'Kệ', 'key': 'rack', 'flex': '3'},
    {'label': 'Tên SP', 'key': 'itemName', 'flex': '16'},
    {'label': 'Slg', 'key': 'quantity', 'flex': '4'},
    {'label': 'Tên NV', 'key': 'staffName', 'flex': '4'},
    {'label': 'Thời gian kiểm', 'key': 'checkTime', 'flex': '8'},
    {'label': 'InList', 'key': 'inList', 'flex': '4'},
  ];

  @override
  void initState() {
    super.initState();
    filteredItems.value = (widget.inventory.items ?? []);
    displayedItems.value = filteredItems.value.take(pageSize).toList();
    states.value = Map.fromEntries(
      headers.map(
        (h) => MapEntry<String, (bool?, String)>(h['key']!, (null, '')),
      ),
    );

    currentPage.addListener(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (filteredItems.value.isEmpty) {
          displayedItems.value = [];
          return;
        }
        displayedItems.value = filteredItems.value
            .skip((currentPage.value - 1) * pageSize)
            .take(pageSize)
            .toList();
      });
    });
  }

  @override
  void dispose() {
    expanded.dispose();
    displayedItems.dispose();
    filteredItems.dispose();
    currentPage.dispose();
    states.dispose();
    super.dispose();
  }

  // @override
  // void didUpdateWidget(covariant OptimizedInventoryTile oldWidget) {
  //   super.didUpdateWidget(oldWidget);
  //   if (oldWidget.inventory.id != widget.inventory.id) {
  //     WidgetsBinding.instance.addPostFrameCallback((_) {
  //       displayedItems.value = widget.inventory.items ?? [];
  //       states.value = Map.fromEntries(
  //         headers.map(
  //           (h) => MapEntry<String, (bool?, String)>(h['key']!, (null, '')),
  //         ),
  //       );
  //       expanded.value = false;
  //     });
  //   }
  // }

  void onSortChanged(
    Map<String, String> header,
    String sortKey,
    bool? ascending,
    Map<String, (bool?, String)> value,
  ) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (header['key'] != 'storeId') {
        states.value = {
          for (final h in headers)
            h['key']!: (
              h['key'] == sortKey
                  ? (value[sortKey] == null
                        ? true
                        : !(value[sortKey]!.$1 ?? false))
                  : null,
              value[h['key']!]!.$2,
            ),
        };
        final sorted = sortedItems(
          filteredItems.value.toList(),
          sortKey,
          value[sortKey]!.$1 ?? false,
        );
        filteredItems.value = sorted;
        if (currentPage.value == 1) {
          displayedItems.value = filteredItems.value.take(pageSize).toList();
          return;
        }
        currentPage.value = 1;
      }
    });
  }

  List<ItemInventoryEntity> sortedItems(
    List<ItemInventoryEntity> items,
    String sortKey,
    bool ascending,
  ) {
    items.sort((a, b) {
      final aValue = a.toJson()[sortKey];
      final bValue = b.toJson()[sortKey];
      if (aValue is Comparable && bValue is Comparable) {
        return ascending ? aValue.compareTo(bValue) : bValue.compareTo(aValue);
      }
      return 0;
    });
    return items;
  }

  void showPopupMenu(BuildContext context, InventoryEntity inventory) {
    final RenderBox button = context.findRenderObject()! as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );
    showMenu(
      context: context,
      position: position,
      items: PopupMenuOption.values.map((option) {
        return PopupMenuItem(value: option, child: Text(option.name));
      }).toList(),
    ).then((value) async {
      if (value == null) return;
      switch (value) {
        case PopupMenuOption.exportCsv:
          await widget.exportReport(inventory);
          break;
        case PopupMenuOption.exportReport:
          await widget.exportReport(inventory, report: true, inList: true);
          await widget.exportReport(inventory, report: true, inList: false);
          break;
        case PopupMenuOption.exportPdf:
          await widget.exportPdf(inventory);
          break;
      }
    });
  }

  Future<void> showInputFilterPopup(
    BuildContext context,
    String keyHeader,
  ) async {
    if (keyHeader == 'storeId') {
      // Không hiển thị popup cho cột storeId
      return;
    }
    final RenderBox button = context.findRenderObject()! as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );
    final currentStates = Map<String, (bool?, String)>.from(states.value);
    String currentValue = currentStates[keyHeader]?.$2 ?? '';

    await showMenu(
      context: context,
      position: position,
      constraints: const BoxConstraints(maxWidth: 300),
      items: [
        if (keyHeader == 'inList')
          PopupMenuItem(
            enabled: false,
            padding: EdgeInsets.zero,
            child: StatefulBuilder(
              builder: (context, setState) {
                bool yesChecked = currentValue.contains('Yes');
                bool noChecked = currentValue.contains('No');

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: yesChecked,
                              onChanged: (v) {
                                setState(() {
                                  yesChecked = v ?? false;
                                  currentValue = yesChecked
                                      ? '${currentValue.replaceAll('Yes', '')}Yes'
                                      : currentValue.replaceAll('Yes', '');
                                });
                                // cập nhật toàn cục
                                final s = states.value;
                                s[keyHeader] = (s[keyHeader]?.$1, currentValue);
                                states.value = s;
                                applyFilters();
                              },
                            ),
                          ),
                          const Text(
                            'Yes',
                            style: TextStyle(color: Colors.black),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: noChecked,
                              onChanged: (v) {
                                setState(() {
                                  noChecked = v ?? false;
                                  currentValue = noChecked
                                      ? '${currentValue.replaceAll('No', '')}No'
                                      : currentValue.replaceAll('No', '');
                                });
                                final s = states.value;
                                s[keyHeader] = (s[keyHeader]?.$1, currentValue);
                                states.value = s;
                                applyFilters();
                              },
                            ),
                          ),
                          const Text(
                            'No',
                            style: TextStyle(color: Colors.black),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          )
        else
          PopupMenuItem(
            enabled: false,
            padding: EdgeInsets.zero,
            child: TextField(
              autofocus: true,
              controller: TextEditingController(text: currentValue),
              decoration: const InputDecoration(
                hintText: 'Nhập từ khóa lọc',
                border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                contentPadding: EdgeInsets.all(8),
              ),
              onSubmitted: (value) {
                Navigator.pop(context);
                final s = states.value;
                s[keyHeader] = (s[keyHeader]?.$1, value);
                states.value = s;
                applyFilters();
              },
            ),
          ),
      ],
    );
  }

  void applyFilters() {
    final filters = states.value;
    final allItems = widget.inventory.items ?? [];

    // Giữ lại item nào thỏa tất cả filter
    final filtered = allItems.where((item) {
      final data = item.toJson();
      for (final entry in filters.entries) {
        final key = entry.key;
        if (key == 'inList') {
          final filterText = entry.value.$2;
          if (filterText.isEmpty) continue; // không lọc cột này
          final value = (data[key] ?? '').toString().toLatin?.toLowerCase();
          if (value?.isEmpty ?? true) continue;
          final filterOptions = filterText.splitMapJoin(
            RegExp(r'Yes|No'),
            onMatch: (m) => m.group(0)!,
            onNonMatch: (n) => '',
          );
          if (!filterOptions.contains(item.inList == 'Y' ? 'Yes' : 'No')) {
            return false;
          }
          continue;
        }
        final filterText = entry.value.$2.toLatin?.trim().toLowerCase();
        if (filterText?.isEmpty ?? true) continue; // không lọc cột này
        final value = (data[key] ?? '').toString().toLatin?.toLowerCase();
        if (value?.isEmpty ?? true) continue;
        if (!value!.contains(filterText!)) return false;
      }
      return true;
    }).toList();

    filteredItems.value = filtered;
    if (currentPage.value == 1) {
      displayedItems.value = filteredItems.value.take(pageSize).toList();
      return;
    }
    currentPage.value = 1;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final inventory = widget.inventory;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ExpansionTile(
        key: PageStorageKey(widget.inventory.id),
        maintainState: true,
        initiallyExpanded: expanded.value,
        onExpansionChanged: (val) => expanded.value = val,
        leading: Builder(
          builder: (context) {
            return IconButton(
              onPressed: () => showPopupMenu(context, widget.inventory),
              icon: Icon(
                Icons.download_rounded,
                color: Theme.of(
                  context,
                ).buttonTheme.colorScheme!.onPrimaryContainer,
              ),
            );
          },
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => widget.showDrawer(widget.inventory),
              icon: Icon(
                Icons.compare_arrows_rounded,
                color: Theme.of(
                  context,
                ).buttonTheme.colorScheme!.onPrimaryContainer,
              ),
            ),
            // 🔻 Mũi tên có xoay
            ValueListenableBuilder<bool>(
              valueListenable: expanded,
              builder: (context, isExpanded, _) {
                return AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOutCubic,
                  child: Icon(
                    Icons.expand_more_rounded,
                    color: Theme.of(
                      context,
                    ).buttonTheme.colorScheme!.onPrimaryContainer,
                  ),
                );
              },
            ),
          ],
        ),
        title: Text(
          'Id: ${inventory.id} ${(inventory.items?.isNotEmpty ?? false) ? '(${inventory.items?.length} items)' : ''}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Store: ${inventory.storeName} (${inventory.storeId}) - Date: ${inventory.date}',
        ),

        children: [
          ClipRect(
            child: ValueListenableBuilder(
              valueListenable: expanded,
              builder: (context, value, child) {
                return TweenAnimationBuilder(
                  tween: Tween<double>(
                    begin: value ? 0.0 : 1.0,
                    end: value ? 1.0 : 0.0,
                  ),
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOutCubic,
                  builder: (context, value, child) {
                    return Align(
                      alignment: Alignment.topCenter,
                      heightFactor: value,
                      child: RepaintBoundary(
                        child: _buildExpandedTable(
                          context,
                          inventory,
                          key: PageStorageKey('list_${inventory.id}'),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedTable(
    BuildContext context,
    InventoryEntity inventory, {
    Key? key,
  }) {
    return ValueListenableBuilder<List<ItemInventoryEntity>>(
      valueListenable: displayedItems,
      builder: (context, items, _) {
        final totalPages = (filteredItems.value.length / pageSize).ceil().clamp(
          1,
          9999,
        );
        return AnimatedContainer(
          key: key,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTableHeader(context, inventory),
              const Divider(height: 1),

              // ✅ Render đúng 20 items, không scroll
              Column(
                children: items
                    .expand<Widget>(
                      (item) => [
                        _TableRowWidget(
                          item: item,
                          storeId: inventory.storeId ?? '',
                        ),
                      ],
                    )
                    .toList(),
              ),

              // ✅ Pagination control
              if (filteredItems.value.length > pageSize)
                Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                    border: Border(
                      top: BorderSide(
                        color: Theme.of(context).dividerColor,
                        width: 1,
                      ),
                    ),
                    color: Theme.of(context).cardColor,
                  ),
                  padding: const EdgeInsets.all(8.0),
                  child: ValueListenableBuilder<int>(
                    valueListenable: currentPage,
                    builder: (context, page, _) {
                      return Row(
                        spacing: 4,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: page > 1
                                ? () => currentPage.value--
                                : null,
                            child: const Text(
                              "← Trước",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                height: 1,
                              ),
                            ),
                          ),
                          Text(
                            "Trang $page / $totalPages",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: page < totalPages
                                ? () => currentPage.value++
                                : null,
                            child: const Text(
                              "Sau →",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                height: 1,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTableHeader(BuildContext context, InventoryEntity inventory) {
    return Container(
      color: Theme.of(context).highlightColor,
      child: ValueListenableBuilder(
        valueListenable: states,
        builder: (context, value, child) {
          return Row(
            children: headers.map((header) {
              final sortKey = header['key']!;
              final ascending = value[sortKey]?.$1;
              final isFiltering = (value[sortKey]?.$2.isNotEmpty ?? false);
              return Builder(
                builder: (context) {
                  return Expanded(
                    flex: int.parse(header['flex']!),
                    child: InkWell(
                      onTap: header['key'] != 'storeId'
                          ? () {
                              showInputFilterPopup(context, header['key']!);
                            }
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          spacing: 4,
                          children: [
                            Expanded(
                              child: Text(
                                header['label']!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (isFiltering)
                              Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: Icon(
                                  Icons.filter_list_rounded,
                                  size: 16,
                                  color: Theme.of(context).iconTheme.color,
                                ),
                              ),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: BoxConstraints.tightFor(
                                width: 24,
                                height: 24,
                              ),
                              iconSize: 16,
                              icon: Icon(
                                ascending == null
                                    ? Icons.unfold_more
                                    : ascending
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: ascending == null
                                    ? Theme.of(context).disabledColor
                                    : Theme.of(context).iconTheme.color,
                                weight: 2,
                              ),
                              onPressed: header['key'] != 'storeId'
                                  ? () => onSortChanged(
                                      header,
                                      sortKey,
                                      ascending,
                                      value,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _TableRowWidget extends StatelessWidget {
  final ItemInventoryEntity item;
  final String storeId;

  const _TableRowWidget({required this.item, required this.storeId});

  @override
  Widget build(BuildContext context) {
    final hover = Theme.of(context).splashColor.withValues(alpha: 0.2);

    return Ink(
      color: Theme.of(context).cardColor,
      child: InkWell(
        overlayColor: WidgetStatePropertyAll(hover),
        onTap: () {},
        mouseCursor: SystemMouseCursors.basic,
        splashFactory: NoSplash.splashFactory,
        child: Row(
          children: [
            _cell(item.itemId.toString(), 4, bold: true),
            _cell(storeId, 4),
            _cell(item.barcode ?? '', 6),
            _cell(item.regionName ?? '', 4),
            _cell(item.shelf ?? '', 3),
            _cell(item.rack ?? '', 3),
            _cell(item.itemName ?? '', 16),
            _cell(item.quantity.toString(), 4),
            _cell(item.staffName ?? '', 4),
            _cell(item.checkTime?.tohhmmssddMMyyyy ?? '', 8),
            _cell(item.inList == 'Y' ? 'Yes' : 'No', 4),
          ],
        ),
      ),
    );
  }

  Widget _cell(String text, int flex, {bool bold = false}) => Expanded(
    flex: flex,
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        overflow: TextOverflow.ellipsis,
        maxLines: 2,
        style: TextStyle(
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    ),
  );
}
