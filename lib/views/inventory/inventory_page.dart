import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/app_extensions.dart';
import '../../../utils/app_helpers.dart';
import 'inventory_controller.dart';

class InventoryPage extends GetView<InventoryController> {
  const InventoryPage({super.key});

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
                      controller.date.value.toddMMyyyy,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onPressed: () async {
                    final result = await AppHelpers.pickDate(
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      initialDate: controller.date.value,
                    );
                    if (result != null) {
                      controller.date.value = result;
                    }
                  },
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
                          : const Text('Get Inventory'),
                    );
                  },
                ),
              ],
            ),
          ),
          const Divider(),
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
              // child:
              // InventoryListPageWidget(
              //   key: ValueKey('page_${controller.page.value}'),
              //   inventories: controller.displayedInventories.value,
              //   exportPdf: controller.exportPdf,
              //   exportReport: controller.exportReport,
              //   showDrawer: controller.showDrawer,
              // ),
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
}
