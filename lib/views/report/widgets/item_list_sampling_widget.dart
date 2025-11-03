import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/app_extensions.dart';

import '../../../entities/arguments/title_message_argument.dart';
import '../../../entities/sampling_item_entity.dart';
import '../../../utils/app_enums.dart';

class ItemListSamplingWidget extends StatefulWidget {
  const ItemListSamplingWidget({
    super.key,
    required this.samplingItems,
    this.onDeleteSamplingItem,
    this.onDeleteSamplingItems,
  });
  final ValueNotifier<List<SamplingItemEntity>> samplingItems;
  final Function(SamplingItemEntity)? onDeleteSamplingItem;
  final Function(List<SamplingItemEntity>)? onDeleteSamplingItems;

  @override
  State<ItemListSamplingWidget> createState() => _ItemListSamplingWidgetState();
}

class _ItemListSamplingWidgetState extends State<ItemListSamplingWidget> {
  final List<Map<String, String>> headers = const [
    {'key': 'id', 'label': 'ID', 'flex': '2'},
    {'key': 'barcode', 'label': 'Barcode', 'flex': '3'},
    {'key': 'region', 'label': 'Khu vực', 'flex': '3'},
    {'key': 'shelf', 'label': 'Quầy', 'flex': '2'},
    {'key': 'rack', 'label': 'Kệ', 'flex': '2'},
    {'key': 'name', 'label': 'Tên', 'flex': '8'},
    {'key': 'price', 'label': 'Giá', 'flex': '2'},
    {'key': 'quantity', 'label': 'Slg', 'flex': '2'},
    {'key': 'sampling_quantity', 'label': 'Slg Samp.', 'flex': '2'},
    {'key': 'difference', 'label': 'Diff', 'flex': '2'},
  ];
  ValueNotifier<Map<String, (bool?, String)>> states = ValueNotifier({});
  final ValueNotifier<List<SamplingItemEntity>> filteredItems = ValueNotifier(
    [],
  );

  final Map<String, TextEditingController> _controllers = {};
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    widget.samplingItems.addListener(reFilterWhenUpdateWholeList);
    states.value = {for (final h in headers) h['key']!: (null, '')};
    filteredItems.addListener(() {
      _controllers.removeWhere((key, value) {
        return !filteredItems.value.any(
          (item) =>
              '${item.id}@${item.barcode}@${item.region}@${item.shelf}@${item.rack}' ==
              key,
        );
      });
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _debounce?.cancel();
    super.dispose();
  }

  void reFilterWhenUpdateWholeList() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sorted = sortedItems(
        widget.samplingItems.value.toList(),
        states.value.entries
            .firstWhere(
              (entry) => entry.value.$1 != null,
              orElse: () => MapEntry('', (null, '')),
            )
            .key,
        states.value.entries
                .firstWhere(
                  (entry) => entry.value.$1 != null,
                  orElse: () => MapEntry('', (null, '')),
                )
                .value
                .$1 ??
            false,
      );
      filteredItems.value = sorted;
      applyFilters();
    });
  }

  Future<void> showInputFilterPopup(
    BuildContext context,
    String keyHeader,
  ) async {
    if (keyHeader == 'sampling_quantity') {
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
              final s = Map<String, (bool?, String)>.from(states.value);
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
    final allItems = widget.samplingItems.value;

    // Giữ lại item nào thỏa tất cả filter
    final filtered = allItems.where((item) {
      final data = item.toJson();
      for (final entry in filters.entries) {
        final key = entry.key;
        final filterText = entry.value.$2.toLatin?.trim().toLowerCase();
        if (filterText?.isEmpty ?? true) continue; // không lọc cột này
        final value = (data[key] ?? '').toString().toLatin?.toLowerCase();
        if (value?.isEmpty ?? true) continue;
        if (!value!.contains(filterText!)) return false;
      }
      return true;
    }).toList();

    filteredItems.value = filtered;
  }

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
      }
    });
  }

  List<SamplingItemEntity> sortedItems(
    List<SamplingItemEntity> items,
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0).copyWith(top: 14),
      child: Column(
        children: [
          // Table header
          Container(
            color: Theme.of(context).highlightColor,
            child: ValueListenableBuilder(
              valueListenable: states,
              builder: (context, value, child) {
                return Row(
                  children:
                      headers.map<Widget>((header) {
                        final sortKey = header['key']!;
                        final ascending = value[sortKey]?.$1;
                        final isFiltering =
                            (value[sortKey]?.$2.isNotEmpty ?? false);
                        return Builder(
                          builder: (context) {
                            return Expanded(
                              flex: int.tryParse(header['flex'] ?? '1') ?? 1,
                              child: InkWell(
                                onTap: header['key'] != 'sampling_quantity'
                                    ? () {
                                        showInputFilterPopup(
                                          context,
                                          header['key']!,
                                        );
                                      }
                                    : null,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    spacing: 2,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          header['label'] ?? '',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      if (isFiltering)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            right: 4,
                                          ),
                                          child: Icon(
                                            Icons.filter_list_rounded,
                                            size: 16,
                                            color: Theme.of(
                                              context,
                                            ).iconTheme.color,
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
                                              : Icons
                                                    .keyboard_arrow_down_rounded,
                                          color: ascending == null
                                              ? Theme.of(context).disabledColor
                                              : Theme.of(
                                                  context,
                                                ).iconTheme.color,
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
                      }).toList()..insert(
                        0,
                        SizedBox(
                          width: 40,
                          child: IconButton(
                            onPressed: () async {
                              if (widget.samplingItems.value.isEmpty) {
                                return;
                              }
                              await context.push(
                                DialogNav.confirm.path,
                                extra: TitleMessageArgument(
                                  onAction: () {
                                    final deletedSamplingItems =
                                        widget.samplingItems.value;
                                    if (deletedSamplingItems.isNotEmpty) {
                                      widget.samplingItems.value = [];
                                      _controllers.clear();
                                      widget.onDeleteSamplingItems?.call(
                                        deletedSamplingItems,
                                      );
                                    }
                                  },
                                  message:
                                      'Do you want to clear all sampling items?',
                                  title: 'Confirm Clear',
                                ),
                              );
                            },
                            icon: Icon(
                              Icons.delete_rounded,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                );
              },
            ),
          ),
          const Divider(height: 1, thickness: 1),

          // Body (ListView.builder)
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: filteredItems,
              builder: (context, items, _) {
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];

                    // Lấy hoặc tạo controller cho dòng này
                    _controllers.putIfAbsent(
                      '${item.id}@${item.barcode}@${item.region}@${item.shelf}@${item.rack}',
                      () => TextEditingController(
                        text: item.samplingQuantity?.toString() ?? '0',
                      ),
                    );

                    final controller =
                        _controllers['${item.id}@${item.barcode}@${item.region}@${item.shelf}@${item.rack}']!;
                    final hover = Theme.of(
                      context,
                    ).splashColor.withValues(alpha: 0.2);

                    return Ink(
                      child: InkWell(
                        overlayColor: WidgetStatePropertyAll(hover),
                        onTap: () {},
                        mouseCursor: SystemMouseCursors.basic,
                        splashFactory: NoSplash.splashFactory,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 40,
                                child: IconButton(
                                  onPressed: () async {
                                    if (item.isLocallyAdded == false) {
                                      await context.push(
                                        DialogNav.confirm.path,
                                        extra: TitleMessageArgument(
                                          onAction: () {
                                            widget.samplingItems.value =
                                                List<SamplingItemEntity>.from(
                                                  items,
                                                  growable: true,
                                                )..removeAt(index);
                                            _controllers.remove(
                                              '${item.id}@${item.barcode}@${item.region}@${item.shelf}@${item.rack}',
                                            );
                                            widget.onDeleteSamplingItem?.call(
                                              item,
                                            );
                                          },
                                          message:
                                              'Do you want to remove this sampling item?',
                                          title: 'Confirm Remove',
                                        ),
                                      );
                                      return;
                                    }
                                    widget.samplingItems.value =
                                        List<SamplingItemEntity>.from(
                                          items,
                                          growable: true,
                                        )..removeAt(index);
                                    _controllers.remove(
                                      '${item.id}@${item.barcode}@${item.region}@${item.shelf}@${item.rack}',
                                    );
                                  },
                                  icon: const Icon(Icons.delete_rounded),
                                ),
                              ),
                              _cell('${item.id}', 2, bold: true),
                              _cell(item.barcode, 3),
                              _cell(item.region, 3),
                              _cell(item.shelf, 2),
                              _cell(item.rack, 2),
                              _cell(item.name, 8),
                              _cell(item.price?.toString() ?? '', 2),
                              _cell(item.quantity.toString(), 2),
                              // TextField nhập
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: Theme(
                                    data: Theme.of(context).copyWith(
                                      inputDecorationTheme:
                                          InputDecorationTheme(
                                            hoverColor: Colors.transparent,
                                            border: OutlineInputBorder(
                                              borderSide: BorderSide.none,
                                              borderRadius: BorderRadius.zero,
                                            ),
                                            fillColor: Colors.transparent,
                                            filled: true,
                                            isDense: true,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  vertical: 8,
                                                  horizontal: 8,
                                                ),
                                          ),
                                    ),
                                    child: TextField(
                                      controller: controller,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      onChanged: (v) {
                                        // Debounce logic
                                        if (_debounce?.isActive ?? false) {
                                          _debounce!.cancel();
                                        }
                                        _debounce = Timer(
                                          const Duration(milliseconds: 400),
                                          () {
                                            final newQuantity =
                                                int.tryParse(v) ?? 0;
                                            final updatedItem = item.copyWith(
                                              samplingQuantity: newQuantity,
                                            );
                                            final newList =
                                                List<SamplingItemEntity>.from(
                                                  widget.samplingItems.value,
                                                  growable: true,
                                                );
                                            final parentIndex = newList
                                                .indexWhere(
                                                  (element) =>
                                                      element.id == item.id &&
                                                      element.barcode ==
                                                          item.barcode &&
                                                      element.region ==
                                                          item.region &&
                                                      element.shelf ==
                                                          item.shelf &&
                                                      element.rack == item.rack,
                                                );
                                            newList[parentIndex] = updatedItem;
                                            widget.samplingItems.value =
                                                newList;
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: ValueListenableBuilder(
                                    valueListenable: controller,
                                    builder: (context, value, child) {
                                      return Text(
                                        value.text.isEmpty
                                            ? item.quantity.toString()
                                            : ((item.quantity ?? 0) -
                                                      (int.tryParse(
                                                            value.text,
                                                          ) ??
                                                          0))
                                                  .toString(),
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color:
                                              item.quantity != null &&
                                                  item.quantity! !=
                                                      (int.tryParse(
                                                            value.text,
                                                          ) ??
                                                          0)
                                              ? Colors.red
                                              : Theme.of(
                                                  context,
                                                ).textTheme.bodyLarge!.color,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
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

  // Cell helper
  Widget _cell(String? text, int flex, {bool bold = false}) => Expanded(
    flex: flex,
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text ?? '',
        style: TextStyle(
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    ),
  );
}
