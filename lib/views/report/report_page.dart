import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../entities/summarried_inventory_by_region_entity.dart';
import '../../../utils/app_enums.dart';
import '../../../utils/app_extensions.dart';
import '../../../utils/app_helpers.dart';
import '../../entities/summarried_inventory_by_item_entity.dart';
import 'report_controller.dart';
import '../../common_widgets/sliding_pill_nav.dart';
import 'widgets/inventory_list_page_widget.dart';
import 'widgets/safe_stores_multi_dropdown_widget.dart';

class ReportPage extends GetView<ReportController> {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              spacing: 16,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  child: Obx(
                    () => Text(
                      '${controller.startDate.value.toddMMyyyy} - ${controller.endDate.value.toddMMyyyy}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onPressed: () async {
                    final result = await AppHelpers.pickDateRange(
                      initialDateRange: DateTimeRange(
                        start: controller.startDate.value,
                        end: controller.endDate.value,
                      ),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (result != null) {
                      controller.startDate.value = result.start;
                      controller.endDate.value = result.end;
                    }
                  },
                ),
                Expanded(
                  child: Obx(() {
                    return SafeStoresMultiDropdownWidget(
                      size: size,
                      stores: controller.stores.value,
                      selectedStores: controller.selectedStores.value,
                      onChanged: controller.selectStores,
                    );
                  }),
                ),
                ValueListenableBuilder(
                  valueListenable: controller.isLoading,
                  builder: (context, value, child) {
                    return ElevatedButton(
                      onPressed: value ? null : controller.getAllInventory,
                      child: value
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Get Report'),
                    );
                  },
                ),
              ],
            ),
          ),
          const Divider(),
          SlidingPillNav(
            contentInset: const EdgeInsets.all(3),
            labels: ViewMode.values.map((e) => e.name).toList(),
            initialIndex: ViewMode.values.indexOf(controller.viewMode.value),
            onChanged: (index) {
              controller.viewMode.value = ViewMode.values[index];
            },
          ),

          Expanded(
            child: ValueListenableBuilder(
              valueListenable: controller.viewMode,
              builder: (context, value, child) {
                return PageView.builder(
                  itemCount: ViewMode.values.length,
                  controller: controller.pageController,
                  itemBuilder: (context, index) {
                    switch (ViewMode.values[index]) {
                      case ViewMode.detailed:
                        return buildDetailList(context);
                      case ViewMode.summarriedByItem:
                        return buildSummarryByItem(context);
                      case ViewMode.summarriedByRegion:
                        return buildSummarryByRegion(context);
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDetailList(BuildContext context) {
    return Column(
      children: [
        // === DANH SÁCH INVENTORY ===
        Expanded(
          child: Obx(() {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, anim) {
                return FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                );
              },
              // 🔥 Dùng ValueKey(page) để AnimatedSwitcher nhận biết thay đổi trang
              child: InventoryListPageWidget(
                key: ValueKey('page_${controller.page.value}'),
                inventories: controller.displayedInventories.value,
                exportPdf: controller.exportPdf,
                exportReport: controller.exportReport,
                showDrawer: controller.showDrawer,
              ),
            );
          }),
        ),

        // === PAGINATION CỐ ĐỊNH DƯỚI ===
        Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(
              top: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 6,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Obx(
                () => Row(
                  children: [
                    const Text('Total: '),
                    Text(
                      '${controller.total.value}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Text(' inventories'),
                  ],
                ),
              ),
              const SizedBox(width: 24),

              // ← prev
              Obx(
                () => IconButton(
                  onPressed: controller.page.value > 1
                      ? () => controller.page.value--
                      : null,
                  icon: const Icon(Icons.chevron_left, size: 32),
                ),
              ),

              Obx(() {
                int totalPages =
                    ((controller.total.value - 1) / controller.pageSize.value)
                        .ceil();
                if (totalPages == 0) totalPages = 1;
                return Text(
                  'Page ${controller.page.value} / $totalPages',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                );
              }),

              // → next
              Obx(
                () => IconButton(
                  onPressed:
                      (controller.page.value * controller.pageSize.value) <
                          controller.total.value
                      ? () => controller.page.value++
                      : null,
                  icon: const Icon(Icons.chevron_right, size: 32),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildSummarryByRegion(BuildContext context) {
    return Obx(() {
      List<SummarriedInventoryByRegionEntity> sortedItems(
        List<SummarriedInventoryByRegionEntity> items,
        String sortKey,
        bool ascending,
      ) {
        items.sort((a, b) {
          final aValue = a.toJson()[sortKey];
          final bValue = b.toJson()[sortKey];
          if (aValue is Comparable && bValue is Comparable) {
            return ascending
                ? aValue.compareTo(bValue)
                : bValue.compareTo(aValue);
          }
          return 0;
        });
        return items;
      }

      return Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Column(
          children: [
            if (controller.summarriedByRegion.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(1),
                    1: FlexColumnWidth(1.5),
                    2: FlexColumnWidth(1),
                    3: FlexColumnWidth(2),
                    4: FlexColumnWidth(0.5),
                    5: FlexColumnWidth(1),
                    6: FlexColumnWidth(.5),
                  },
                  border: TableBorder.all(
                    color: Theme.of(context).dividerColor,
                  ),
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: Theme.of(context).highlightColor,
                      ),
                      children: List.generate(
                        controller.summarriesHeadersByRegion.length,
                        (i) {
                          final header =
                              controller.summarriesHeadersByRegion[i];
                          final sortKey = header['key']!;
                          final ascending = controller.sortStateRegion[sortKey];
                          return InkWell(
                            onTap: () {
                              for (var h
                                  in controller.summarriesHeadersByRegion) {
                                controller.sortStateRegion[h['key']!] = null;
                              }
                              controller.sortStateRegion[sortKey] =
                                  !(ascending ?? true);
                              controller.sortStateRegion.refresh();
                              final sorted = sortedItems(
                                controller.summarriedByRegion.value.toList(
                                  growable: true,
                                ),
                                sortKey,
                                controller.sortStateRegion[sortKey]!,
                              );
                              controller.summarriedByRegion.value = sorted;
                              controller.summarriedByRegion.refresh();
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  Text(
                                    header['label']!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Icon(
                                    ascending == null
                                        ? Icons.unfold_more
                                        : ascending
                                        ? Icons.arrow_upward
                                        : Icons.arrow_downward,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemBuilder: (context, index) {
                  final inventory = controller.summarriedByRegion.value[index];
                  // Table rows
                  return Table(
                    columnWidths: const {
                      0: FlexColumnWidth(1),
                      1: FlexColumnWidth(1.5),
                      2: FlexColumnWidth(1),
                      3: FlexColumnWidth(2),
                      4: FlexColumnWidth(0.5),
                      5: FlexColumnWidth(1),
                      6: FlexColumnWidth(.5),
                    },
                    border: TableBorder.all(
                      color: Theme.of(context).dividerColor,
                    ),
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                        ),
                        children: [
                          // Flex 1
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('${inventory.region}'),
                          ),
                          // Flex 1.5
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              '${inventory.storeId}: ${inventory.storeName}',
                            ),
                          ),
                          // Flex 1
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              '${inventory.itemId}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          // Flex 2
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('${inventory.itemName}'),
                          ),
                          // Flex 0.5
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('${inventory.total}'),
                          ),
                          // Flex 1
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(inventory.checkTime.tohhmmssddMMyyyy),
                          ),
                          // Flex 0.5
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(inventory.inList == 'Y' ? 'Yes' : 'No'),
                          ),
                        ],
                      ),
                    ],
                  );
                },
                itemCount: controller.summarriedByRegion.value.length,
                shrinkWrap: true,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget buildSummarryByItem(BuildContext context) {
    return Obx(() {
      List<SummarriedInventoryByItemEntity> sortedItems(
        List<SummarriedInventoryByItemEntity> items,
        String sortKey,
        bool ascending,
      ) {
        items.sort((a, b) {
          final aValue = a.toJson()[sortKey];
          final bValue = b.toJson()[sortKey];
          if (aValue is Comparable && bValue is Comparable) {
            return ascending
                ? aValue.compareTo(bValue)
                : bValue.compareTo(aValue);
          }
          return 0;
        });
        return items;
      }

      return Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Column(
          children: [
            if (controller.summarriedByItem.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(1.5),
                    1: FlexColumnWidth(1),
                    2: FlexColumnWidth(1.5),
                    3: FlexColumnWidth(0.5),
                    4: FlexColumnWidth(1),
                    6: FlexColumnWidth(.5),
                  },
                  border: TableBorder.all(
                    color: Theme.of(context).dividerColor,
                  ),
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: Theme.of(context).highlightColor,
                      ),
                      children: List.generate(
                        controller.summarriesHeadersByItem.length,
                        (i) {
                          final header = controller.summarriesHeadersByItem[i];
                          final sortKey = header['key']!;
                          final ascending = controller.sortStateItem[sortKey];
                          return InkWell(
                            onTap: () {
                              for (var h
                                  in controller.summarriesHeadersByItem) {
                                controller.sortStateItem[h['key']!] = null;
                              }
                              controller.sortStateItem[sortKey] =
                                  !(ascending ?? true);
                              controller.sortStateItem.refresh();
                              final sorted = sortedItems(
                                controller.summarriedByItem.value.toList(
                                  growable: true,
                                ),
                                sortKey,
                                controller.sortStateItem[sortKey]!,
                              );
                              controller.summarriedByItem.value = sorted;
                              controller.summarriedByItem.refresh();
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  Text(
                                    header['label']!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Icon(
                                    ascending == null
                                        ? Icons.unfold_more
                                        : ascending
                                        ? Icons.arrow_upward
                                        : Icons.arrow_downward,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemBuilder: (context, index) {
                  final inventory = controller.summarriedByItem.value[index];
                  // Define a list of headers with sort logic
                  // Helper to sort items
                  return Table(
                    columnWidths: const {
                      0: FlexColumnWidth(1.5),
                      1: FlexColumnWidth(1),
                      2: FlexColumnWidth(1.5),
                      3: FlexColumnWidth(0.5),
                      4: FlexColumnWidth(1),
                      6: FlexColumnWidth(.5),
                    },
                    border: TableBorder.all(color: Colors.grey.shade300),
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                        ),
                        children: [
                          // Flex 1.5
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              '${inventory.storeId}: ${inventory.storeName}',
                            ),
                          ),
                          // Flex 1
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              '${inventory.itemId}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          // Flex 1.5
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('${inventory.itemName}'),
                          ),
                          // Flex 0.5
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('${inventory.total}'),
                          ),
                          // Flex 1
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(inventory.checkTime.tohhmmssddMMyyyy),
                          ),
                          // Flex 0.5
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(inventory.inList == 'Y' ? 'Yes' : 'No'),
                          ),
                        ],
                      ),
                    ],
                  );
                },
                itemCount: controller.summarriedByItem.value.length,
                shrinkWrap: true,
              ),
            ),
          ],
        ),
      );
    });
  }
}
