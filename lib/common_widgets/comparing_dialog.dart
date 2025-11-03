import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ie_manament/entities/sampling_item_entity.dart';
import 'package:ie_manament/utils/app_extensions.dart';

import '../entities/arguments/comparing_argument.dart';

class ComparingDialog extends StatelessWidget {
  const ComparingDialog({super.key, this.args});

  final ComparingArgument? args;

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    if (extra is! ComparingArgument?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Router.neglect(
          context,
          () => context.pop(),
        ); // Close the dialog if args are not provided
      });
      return const SizedBox.shrink();
    }
    final size = MediaQuery.of(context).size;
    return Dialog(
      child: Container(
        width: size.width * 0.4,
        height: size.height * 0.8,
        constraints: BoxConstraints(
          maxWidth: size.width * 0.4,
          maxHeight: size.height * 0.8,
          minWidth: 200,
          minHeight: 500,
        ),
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      args?.title ?? 'Comparing Items',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: context.pop,
                  ),
                ),
              ],
            ),
            const Divider(),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
              },
              border: TableBorder.all(color: Colors.grey.shade300),
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: Colors.white),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'Barcode',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'Quantity',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'Price',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Expanded(
              child: ListView(
                shrinkWrap: true,
                children: (args?.items ?? <SamplingItemEntity>[])
                    .map(
                      (item) => Table(
                        columnWidths: const {
                          0: FlexColumnWidth(3),
                          1: FlexColumnWidth(1),
                          2: FlexColumnWidth(1),
                        },
                        border: TableBorder.all(color: Colors.grey.shade300),
                        children: [
                          TableRow(
                            decoration: BoxDecoration(
                              color: (item.quantity ?? 0) == 0
                                  ? Colors.white
                                  : (item.quantity ?? 0) > 0
                                  ? Colors.greenAccent.withValues(alpha: .3)
                                  : Colors.redAccent.withValues(alpha: .3),
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  item.barcode ?? '',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: (item.quantity ?? 0) == 0
                                        ? Colors.black
                                        : (item.quantity ?? 0) > 0
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  '${item.quantity}',
                                  style: TextStyle(
                                    color: (item.quantity ?? 0) == 0
                                        ? Colors.black
                                        : (item.quantity ?? 0) > 0
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  item.price?.toCurrency ?? '',
                                  style: TextStyle(
                                    color: (item.quantity ?? 0) == 0
                                        ? Colors.black
                                        : (item.quantity ?? 0) > 0
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
