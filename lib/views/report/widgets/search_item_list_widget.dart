import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:go_router/go_router.dart';

import '../../../entities/item_inventory_entity.dart';
import '../../../entities/sampling_item_entity.dart';
import '../../../utils/app_extensions.dart';
import '../../../entities/arguments/title_message_argument.dart';
import '../../../utils/app_enums.dart';

class SearchItemListWidget extends StatefulWidget {
  const SearchItemListWidget({
    super.key,
    required this.allItems,
    required this.samplingItems,
    this.onDeleteSamplingItem,
  });
  final List<ItemInventoryEntity> allItems;
  final ValueNotifier<List<SamplingItemEntity>> samplingItems;
  final Function(BuildContext, SamplingItemEntity)? onDeleteSamplingItem;
  @override
  State<SearchItemListWidget> createState() => _SearchItemListWidgetState();
}

class _SearchItemListWidgetState extends State<SearchItemListWidget> {
  ValueNotifier<List<ItemInventoryEntity>> filteredItems = ValueNotifier([]);
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    filteredItems.value = widget.allItems;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (context, value, child) {
              return TextField(
                controller: _controller,
                decoration: InputDecoration(
                  labelText: 'Search',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  suffixIcon: value.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear),
                          onPressed: () {
                            _controller.clear();
                            filteredItems.value = widget.allItems;
                          },
                        )
                      : null,
                ),
                onChanged: (value) {
                  _debounce?.cancel();
                  _debounce = Timer(const Duration(milliseconds: 400), () {
                    filteredItems.value = widget.allItems.where((item) {
                      final searchLower = (value.toLatin ?? '').toLowerCase();
                      return (item.itemName?.toLatin ?? '')
                              .toLowerCase()
                              .contains(searchLower) ||
                          (item.barcode ?? '').toLowerCase().contains(
                            searchLower,
                          ) ||
                          (item.regionName?.toLatin ?? '')
                              .toLowerCase()
                              .contains(searchLower) ||
                          (item.shelf ?? '').toLowerCase().contains(
                            searchLower,
                          ) ||
                          (item.rack ?? '').toLowerCase().contains(
                            searchLower,
                          ) ||
                          (item.itemId ?? '').toLowerCase().contains(
                            searchLower,
                          );
                    }).toList();
                  });
                },
              );
            },
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: widget.samplingItems,
              builder: (context, samplingItems, child) {
                return ValueListenableBuilder(
                  valueListenable: filteredItems,
                  builder: (context, filteredItems, child) {
                    if (filteredItems.isEmpty) {
                      return Center(child: Text('No items found'));
                    }
                    return ListView.builder(
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 10,
                          ),
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          elevation: 4,
                          shadowColor: Colors.grey.shade200,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(4),
                            mouseCursor: SystemMouseCursors.click,
                            onTap: () {
                              final isSelected = samplingItems.any((
                                samplingItem,
                              ) {
                                return samplingItem.id == item.itemId &&
                                    samplingItem.barcode == item.barcode &&
                                    samplingItem.region == item.regionName &&
                                    samplingItem.shelf == item.shelf &&
                                    samplingItem.rack == item.rack;
                              });
                              if (isSelected) {
                                widget.samplingItems.value = widget
                                    .samplingItems
                                    .value
                                    .where((samplingItem) {
                                      return samplingItem.id != item.itemId ||
                                          samplingItem.barcode !=
                                              item.barcode ||
                                          samplingItem.region !=
                                              item.regionName ||
                                          samplingItem.shelf != item.shelf ||
                                          samplingItem.rack != item.rack;
                                    })
                                    .toList();
                              } else {
                                widget.samplingItems.value = [
                                  ...widget.samplingItems.value,
                                  SamplingItemEntity(
                                    id: item.itemId,
                                    name: item.itemName,
                                    barcode: item.barcode,
                                    region: item.regionName,
                                    shelf: item.shelf,
                                    rack: item.rack,
                                    price: item.price,
                                    quantity: item.quantity,
                                    samplingQuantity: item.quantity,
                                  ),
                                ];
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                spacing: 4,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Checkbox(
                                    value: samplingItems.any((samplingItem) {
                                      return samplingItem.id == item.itemId &&
                                          samplingItem.barcode ==
                                              item.barcode &&
                                          samplingItem.region ==
                                              item.regionName &&
                                          samplingItem.shelf == item.shelf &&
                                          samplingItem.rack == item.rack;
                                    }),
                                    onChanged: (checked) async {
                                      if (checked == true) {
                                        widget.samplingItems.value = [
                                          ...widget.samplingItems.value,
                                          SamplingItemEntity(
                                            id: item.itemId,
                                            name: item.itemName,
                                            barcode: item.barcode,
                                            region: item.regionName,
                                            shelf: item.shelf,
                                            rack: item.rack,
                                            price: item.price,
                                            quantity: item.quantity,
                                            samplingQuantity: item.quantity,
                                          ),
                                        ];
                                      } else {
                                        final deletedItem = widget
                                            .samplingItems
                                            .value
                                            .firstWhereOrNull((samplingItem) {
                                              return samplingItem.id ==
                                                      item.itemId &&
                                                  samplingItem.barcode ==
                                                      item.barcode &&
                                                  samplingItem.region ==
                                                      item.regionName &&
                                                  samplingItem.shelf ==
                                                      item.shelf &&
                                                  samplingItem.rack ==
                                                      item.rack;
                                            });
                                        if (deletedItem != null &&
                                            deletedItem.isLocallyAdded ==
                                                false) {
                                          await context.push(
                                            DialogNav.confirm.path,
                                            extra: TitleMessageArgument(
                                              onAction: () {
                                                widget
                                                    .samplingItems
                                                    .value = widget
                                                    .samplingItems
                                                    .value
                                                    .where((samplingItem) {
                                                      return samplingItem.id !=
                                                              item.itemId ||
                                                          samplingItem
                                                                  .barcode !=
                                                              item.barcode ||
                                                          samplingItem.region !=
                                                              item.regionName ||
                                                          samplingItem.shelf !=
                                                              item.shelf ||
                                                          samplingItem.rack !=
                                                              item.rack;
                                                    })
                                                    .toList();
                                                widget.onDeleteSamplingItem
                                                    ?.call(
                                                      context,
                                                      deletedItem,
                                                    );
                                              },
                                              title: 'Confirm Remove',
                                              message:
                                                  'Do you want to unselect this item?',
                                            ),
                                          );
                                          return;
                                        }
                                        widget.samplingItems.value = widget
                                            .samplingItems
                                            .value
                                            .where((samplingItem) {
                                              return samplingItem.id !=
                                                      item.itemId ||
                                                  samplingItem.barcode !=
                                                      item.barcode ||
                                                  samplingItem.region !=
                                                      item.regionName ||
                                                  samplingItem.shelf !=
                                                      item.shelf ||
                                                  samplingItem.rack !=
                                                      item.rack;
                                            })
                                            .toList();
                                      }
                                    },
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 4,
                                      children: [
                                        Text(
                                          '${item.itemId ?? ''} - ${item.barcode ?? ''}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(item.itemName ?? ''),
                                        Text(
                                          '${item.regionName} | ${item.shelf} | ${item.rack}',
                                        ),
                                      ],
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
