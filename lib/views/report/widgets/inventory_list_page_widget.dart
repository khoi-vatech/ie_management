import 'package:flutter/material.dart';

import '../../../entities/inventory_entity.dart';
import '../../../common_widgets/optimized_inventory_tile.dart';

class InventoryListPageWidget extends StatefulWidget {
  final List<InventoryEntity> inventories;

  const InventoryListPageWidget({
    super.key,
    required this.inventories,
    required this.exportPdf,
    required this.exportReport,
    required this.showDrawer,
  });
  final Function(InventoryEntity) exportPdf;
  final Function(InventoryEntity, {bool inList, bool report}) exportReport;
  final Function(InventoryEntity) showDrawer;

  @override
  State<InventoryListPageWidget> createState() =>
      _InventoryListPageWidgetState();
}

class _InventoryListPageWidgetState extends State<InventoryListPageWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  final ScrollController scrollCtrl = ScrollController();

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scrollbar(
      controller: scrollCtrl,
      thumbVisibility: true,
      child: CustomScrollView(
        cacheExtent: 1000,
        controller: scrollCtrl,
        slivers: [
          // Header hoặc spacing đầu trang (nếu cần)
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // ✅ SliverList cho virtualized rendering
          SliverList.builder(
            itemCount: widget.inventories.length,
            itemBuilder: (context, i) {
              final inv = widget.inventories[i];
              return RepaintBoundary(
                child: OptimizedInventoryTile(
                  key: ValueKey(inv.id ?? i),
                  inventory: inv,
                  exportPdf: widget.exportPdf,
                  exportReport: widget.exportReport,
                  showDrawer: widget.showDrawer,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
