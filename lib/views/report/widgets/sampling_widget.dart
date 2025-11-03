import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../common_widgets/sliding_pill_nav.dart';
import '../../../entities/arguments/title_message_argument.dart';
import '../../../entities/sampling_item_entity.dart';
import '../../../utils/app_enums.dart';
import '../../../utils/app_extensions.dart';
import 'item_list_sampling_widget.dart';
import 'region_selection_list.dart';
import 'search_item_list_widget.dart';
import '../../../entities/inventory_entity.dart';
import '../../../entities/item_inventory_entity.dart';
import '../../../entities/location_entity.dart';

class SamplingWidget extends StatefulWidget {
  const SamplingWidget({
    super.key,
    required this.inventory,
    this.onExportPdf,
    this.onUploadSampling,
    required this.isLoading,
    this.onGetSamplingItems,
    this.onDeleteSamplingItem,
    this.onDeleteSamplingItems,
    required this.hasSamplingItems,
  });

  final InventoryEntity inventory;
  final Function(InventoryEntity, List<SamplingItemEntity>)? onExportPdf;
  final Future<void> Function(
    BuildContext,
    InventoryEntity,
    List<SamplingItemEntity>,
  )?
  onUploadSampling;
  final Future<List<SamplingItemEntity>?> Function(
    BuildContext,
    InventoryEntity,
  )?
  onGetSamplingItems;
  final Function(BuildContext, InventoryEntity, SamplingItemEntity)?
  onDeleteSamplingItem;
  final Function(BuildContext, InventoryEntity, List<SamplingItemEntity>)?
  onDeleteSamplingItems;
  final ValueNotifier<bool> isLoading;
  final Function(bool) hasSamplingItems;

  @override
  State<SamplingWidget> createState() => _SamplingWidgetState();
}

class _SamplingWidgetState extends State<SamplingWidget> {
  ValueNotifier<List<LocationEntity>> locations = ValueNotifier([]);
  ValueNotifier<List<bool>> isSelected = ValueNotifier([]);
  ValueNotifier<List<SamplingItemEntity>> samplingItems = ValueNotifier([]);
  ValueNotifier<SamplingMode> samplingMode = ValueNotifier<SamplingMode>(
    SamplingMode.byRegion,
  );
  ValueNotifier<List<ItemInventoryEntity>> filteredItems =
      ValueNotifier<List<ItemInventoryEntity>>([]);

  @override
  void initState() {
    super.initState();
    getUniqueLocationsOfInventory();
    samplingItems.addListener(
      () => widget.hasSamplingItems(samplingItems.value.isNotEmpty),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => getSamplingItems());
  }

  Future<void> getSamplingItems() async {
    if (widget.onGetSamplingItems != null &&
        widget.inventory.samplingRegion == true) {
      final items = await widget.onGetSamplingItems?.call(
        context,
        widget.inventory,
      );
      if (items != null) {
        samplingItems.value = items;
      }
    }
  }

  void getUniqueLocationsOfInventory() {
    for (var item in widget.inventory.items ?? <ItemInventoryEntity>[]) {
      if (item.regionName?.isNotEmpty == true) {
        if (!locations.value.any(
          (location) =>
              location.regionName == item.regionName &&
              location.shelf == item.shelf &&
              location.rack == item.rack,
        )) {
          locations.value.add(
            LocationEntity(
              regionName: item.regionName!,
              shelf: item.shelf,
              rack: item.rack,
            ),
          );
        }
      }
    }
    locations.value.sort((a, b) {
      final regionCompare = (a.regionName ?? '').compareTo(b.regionName ?? '');
      if (regionCompare != 0) return regionCompare;
      final shelfCompare = (a.shelf ?? '').compareTo(b.shelf ?? '');
      if (shelfCompare != 0) return shelfCompare;
      return (a.rack ?? '').compareTo(b.rack ?? '');
    });
    isSelected = ValueNotifier(
      List.filled(locations.value.length, false, growable: true),
    );
  }

  Future<void> getItemsByLocations(BuildContext context) async {
    final selectedLocations = <LocationEntity>[];
    isSelected.value.asMap().forEach((index, selected) {
      if (selected) {
        selectedLocations.add(locations.value[index]);
      }
    });
    if (selectedLocations.isEmpty) {
      return;
    }
    if (samplingItems.value.isEmpty) {
      onGetItemsByLocations(selectedLocations);
      return;
    }
    await context.push(
      DialogNav.confirm.path,
      extra: TitleMessageArgument(
        message:
            'This will replace current and saved sampling items. Do you want to continue?',
        title: 'Confirm Get Items by Locations',
        onAction: () {
          onGetItemsByLocations(selectedLocations);
        },
      ),
    );
  }

  void onGetItemsByLocations(List<LocationEntity> selectedLocations) {
    List<SamplingItemEntity> newSamplingItems = [];
    for (var item in widget.inventory.items ?? <ItemInventoryEntity>[]) {
      if (selectedLocations.any(
        (location) =>
            location.regionName == item.regionName &&
            location.shelf == item.shelf &&
            location.rack == item.rack,
      )) {
        final indexOfExistingItem = newSamplingItems.indexWhere(
          (e) =>
              e.barcode == item.barcode &&
              e.region == item.regionName &&
              e.shelf == item.shelf &&
              e.rack == item.rack,
        );
        if (indexOfExistingItem != -1) {
          newSamplingItems[indexOfExistingItem] =
              newSamplingItems[indexOfExistingItem].copyWith(
                quantity:
                    (newSamplingItems[indexOfExistingItem].quantity ?? 0) +
                    (item.quantity ?? 0),
                samplingQuantity:
                    (newSamplingItems[indexOfExistingItem].quantity ?? 0) +
                    (item.quantity ?? 0),
              );
        } else {
          newSamplingItems.add(
            SamplingItemEntity(
              barcode: item.barcode,
              quantity: item.quantity ?? 0,
              samplingQuantity: item.quantity ?? 0,
              price: item.price ?? 0,
              id: item.itemId,
              name: item.itemName,
              region: item.regionName,
              shelf: item.shelf,
              rack: item.rack,
            ),
          );
        }
      }
    }
    samplingItems.value = newSamplingItems;
  }

  Future<bool> onSelectSamplingMode(
    SamplingMode mode,
    BuildContext context,
  ) async {
    if (mode == samplingMode.value) return false;
    if (samplingItems.value.isNotEmpty) {
      final completer = Completer<bool>();

      await context.push(
        DialogNav.confirm.path,
        extra: TitleMessageArgument(
          onAction: () {
            if (!completer.isCompleted) completer.complete(true);
          },
          message:
              'Changing will clear current sampling items. Do you want to continue?',
          title: 'Confirm Change Sampling Mode',
        ),
      );
      // nếu user bấm Cancel/đóng dialog -> completer chưa complete → false
      final confirmed = completer.isCompleted ? await completer.future : false;

      if (!confirmed) return false;

      // user đã đồng ý → dọn rác trước khi đổi
      samplingItems.value = [];
    }

    return true; // cho phép đổi
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 10, spreadRadius: 5),
        ],
        borderRadius: BorderRadius.horizontal(left: Radius.circular(10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              spacing: 3,
              children: [
                SlidingPillNav(
                  contentInset: const EdgeInsets.all(3),
                  labels: SamplingMode.values.map((e) => e.name).toList(),
                  initialIndex: SamplingMode.values.indexOf(samplingMode.value),
                  onChanged: (i) {
                    samplingMode.value = SamplingMode.values[i];
                  },
                  onWillChange: (from, to) async {
                    final next = SamplingMode.values[to];
                    return await onSelectSamplingMode(next, context);
                  },
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ValueListenableBuilder(
                      valueListenable: samplingMode,
                      builder: (context, mode, _) {
                        final showRegion = mode == SamplingMode.byRegion;
                        return Align(
                          alignment: Alignment.topCenter,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            switchInCurve: Curves.easeInOut,
                            switchOutCurve: Curves.easeInOut,
                            transitionBuilder: (child, anim) {
                              // Fade + SizeTransition cho mượt (tránh đọc size thủ công)
                              return FadeTransition(
                                opacity: anim,
                                child: SizeTransition(
                                  sizeFactor: anim,
                                  axisAlignment: -1.0,
                                  child: child,
                                ),
                              );
                            },
                            child: showRegion
                                ? KeyedSubtree(
                                    key: const ValueKey('region'),
                                    child: RegionSelectionList(
                                      locations: locations,
                                      isSelected: isSelected,
                                    ),
                                  )
                                : KeyedSubtree(
                                    key: const ValueKey('search'),
                                    child: SearchItemListWidget(
                                      allItems: (widget.inventory.items ?? [])
                                          .sumSameItemsAndRegions,
                                      samplingItems: samplingItems,
                                      onDeleteSamplingItem:
                                          (context, deletedItem) {
                                            widget.onDeleteSamplingItem?.call(
                                              context,
                                              widget.inventory,
                                              deletedItem,
                                            );
                                          },
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          VerticalDivider(width: 1),
          Expanded(
            flex: 4,
            child: Column(
              spacing: 13,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 8,
                    children: [
                      ValueListenableBuilder(
                        valueListenable: isSelected,
                        builder: (context, value, child) {
                          return ElevatedButton(
                            onPressed: value.any((selected) => selected)
                                ? () {
                                    getItemsByLocations(context);
                                  }
                                : null,
                            child: Text(
                              'Get Items',
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                      ),
                      ValueListenableBuilder(
                        valueListenable: samplingItems,
                        builder: (context, items, child) {
                          return ValueListenableBuilder(
                            valueListenable: widget.isLoading,
                            builder: (context, isLoading, child) {
                              return ElevatedButton(
                                onPressed: !isLoading && items.isNotEmpty
                                    ? () async {
                                        if (samplingItems.value.isNotEmpty) {
                                          await widget.onUploadSampling?.call(
                                            context,
                                            widget.inventory,
                                            samplingItems.value,
                                          );
                                          if (context.mounted) {
                                            samplingItems.value =
                                                await widget.onGetSamplingItems
                                                    ?.call(
                                                      context,
                                                      widget.inventory,
                                                    ) ??
                                                [];
                                          }
                                        }
                                      }
                                    : null,
                                child: isLoading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        'Upload',
                                        textAlign: TextAlign.center,
                                      ),
                              );
                            },
                          );
                        },
                      ),
                      ValueListenableBuilder(
                        valueListenable: samplingItems,
                        builder: (context, value, child) {
                          return ElevatedButton(
                            onPressed: value.isNotEmpty
                                ? () {
                                    if (samplingItems.value.isNotEmpty) {
                                      widget.onExportPdf?.call(
                                        widget.inventory,
                                        samplingItems.value,
                                      );
                                    }
                                  }
                                : null,
                            child: Text(
                              'Export PDF',
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ItemListSamplingWidget(
                    samplingItems: samplingItems,
                    onDeleteSamplingItem: (deletedItem) {
                      widget.onDeleteSamplingItem?.call(
                        context,
                        widget.inventory,
                        deletedItem,
                      );
                    },
                    onDeleteSamplingItems: (deletedItems) {
                      widget.onDeleteSamplingItems?.call(
                        context,
                        widget.inventory,
                        deletedItems,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
