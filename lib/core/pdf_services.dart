import 'package:flutter/services.dart';
import '../../entities/inventory_entity.dart';
import '../../entities/item_inventory_entity.dart';
import '../../entities/sampling_item_entity.dart';
import '../../utils/app_extensions.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';

class PdfServices {
  PdfServices._();
  static Future<Uint8List> generateTable(InventoryEntity inventory) async {
    Map<String, Map<String, Map<String, List<ItemInventoryEntity>>>> data =
        inventory.toNestedMap;
    List<Widget> widgets = [
      Text('Company Name:  '),
      Text(
        'FamilyMart VietNam Joint Stock',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      Text('InventoryDate:  ', textAlign: TextAlign.right),
      Text(
        '${inventory.date?.replaceAll('-', '/')}',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      Text('Store Name:  '),
      Text(
        '${inventory.storeId} - ${inventory.storeName}',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      Text('Print Date:  ', textAlign: TextAlign.right),
      Text(
        DateTime.now().toyyyyMMddhhmmssWithSlash,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      Text('Employee:  '),
      Text('-', style: TextStyle(fontWeight: FontWeight.bold)),
    ];
    final defaultHeaderTableTextStyle = TextStyle(
      fontSize: 8,
      fontWeight: FontWeight.bold,
    );

    final pdf = Document();
    pdf.addPage(
      MultiPage(
        pageTheme: PageTheme(
          margin: const EdgeInsets.all(16),
          pageFormat: PdfPageFormat.a4,
          theme: ThemeData.withFont(
            base: Font.ttf(
              await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
            ),
            bold: Font.ttf(
              await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
            ),
          ),
        ),
        footer: (context) {
          return Center(
            child: Text('Page ${context.pageNumber} of ${context.pagesCount}'),
          );
        },
        header: (context) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Header(
                level: 0,
                child: Center(
                  child: Text(
                    '<<DetailedList>>',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
                decoration: BoxDecoration(),
              ),
              ...List.generate(
                3,
                (index) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: widgets
                      .sublist(
                        index * 4,
                        (index * 4 + 4) > widgets.length
                            ? widgets.length
                            : (index * 4 + 4),
                      )
                      .asMap()
                      .entries
                      .map(
                        (e) => Expanded(
                          flex: e.key % 2 == 0 ? 2 : 3,
                          child: e.value,
                        ),
                      )
                      .toList(),
                ),
              ),
              if (context.pageNumber == 1) ...[
                SizedBox(height: 8),
                Text('Area/Location/Section order view'),
                SizedBox(height: 8),
                SizedBox(height: 8),
                Divider(height: 1),
                SizedBox(height: 1),
                Divider(height: 1),
                SizedBox(height: 4),
                Text('MissCause (Encircle Corresponding Item)'),
                SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('1Qty Mi', textAlign: TextAlign.center),
                      ),
                      Expanded(
                        child: Text('1Qty Ex', textAlign: TextAlign.center),
                      ),
                      Expanded(
                        child: Text('2Qty Mi', textAlign: TextAlign.center),
                      ),
                      Expanded(
                        child: Text('2Qty Ex', textAlign: TextAlign.center),
                      ),
                      Expanded(
                        child: Text('Mixed C', textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('Item Mi', textAlign: TextAlign.center),
                      ),
                      Expanded(
                        child: Text('Others', textAlign: TextAlign.center),
                      ),
                      Expanded(child: Text('')),
                      Expanded(child: Text('')),
                      Expanded(child: Text('')),
                    ],
                  ),
                ),
                SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Text(
                          '(Note) Use the red ballpoint pen. Mark on sheet when required',
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text('Ajis-SV'),
                            SizedBox(height: 4),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: PdfColors.black,
                                  width: 1,
                                ),
                              ),
                              child: Center(child: SizedBox(height: 60)),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text('Store Person'),
                            SizedBox(height: 4),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: PdfColors.black,
                                  width: 1,
                                ),
                              ),
                              child: Center(child: SizedBox(height: 60)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
              ],
              Table(
                children: <TableRow>[
                  TableRow(
                    decoration: const BoxDecoration(color: PdfColors.grey300),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Record',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Area',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Location',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Section',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Shelf',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Face',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Dept',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'SkuCode',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'ItemName',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Price',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Qty',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Facing',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ],
                border: TableBorder(
                  top: BorderSide(
                    color: PdfColors.black,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                  bottom: BorderSide(
                    color: PdfColors.black,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
                columnWidths: {
                  // Record
                  0: const FlexColumnWidth(2.5),
                  // Area
                  1: const FlexColumnWidth(4),
                  // Location
                  2: const FlexColumnWidth(3.5),
                  // Section
                  3: const FlexColumnWidth(3),
                  // Shelf
                  4: const FlexColumnWidth(2.5),
                  // Face
                  5: const FlexColumnWidth(2.5),
                  // Dept
                  6: const FlexColumnWidth(2.5),
                  // SkuCode
                  7: const FlexColumnWidth(5.5),
                  // ItemName
                  8: const FlexColumnWidth(8),
                  // Price
                  9: const FlexColumnWidth(4),
                  // Quantity
                  10: const FlexColumnWidth(3),
                  // Facing
                  11: const FlexColumnWidth(4),
                },
              ),
            ],
          );
        },
        build: (context) {
          return [
            ...data.entries.expand(
              (areaEntry) => areaEntry.value.entries.expand(
                (locationEntry) => locationEntry.value.entries.expand(
                  (sectionEntry) => buildListItems(sectionEntry.value),
                ),
              ),
            ),
          ];
        },
      ),
    );
    return await pdf.save();
  }

  static List<Table> buildListItems(List<ItemInventoryEntity> items) {
    final defaultContentTableTextStyle = const TextStyle(fontSize: 8);
    return [
      Table(
        border: TableBorder(
          horizontalInside: BorderSide(style: BorderStyle.dashed, width: 0.5),
          bottom: BorderSide(style: BorderStyle.dashed, width: 0.5),
          top: BorderSide(style: BorderStyle.dashed, width: 0.5),
          left: BorderSide(style: BorderStyle.dashed, width: 0.5),
          right: BorderSide(style: BorderStyle.dashed, width: 0.5),
        ),
        columnWidths: {
          // Record
          0: const FlexColumnWidth(2.5),
          // Area
          1: const FlexColumnWidth(4),
          // Location
          2: const FlexColumnWidth(3.5),
          // Section
          3: const FlexColumnWidth(3),
          // Shelf
          4: const FlexColumnWidth(2.5),
          // Face
          5: const FlexColumnWidth(2.5),
          // Dept
          6: const FlexColumnWidth(2.5),
          // SkuCode
          7: const FlexColumnWidth(5.5),
          // ItemName
          8: const FlexColumnWidth(8),
          // Price
          9: const FlexColumnWidth(4),
          // Quantity
          10: const FlexColumnWidth(3),
          // Facing
          11: const FlexColumnWidth(4),
        },
        children: <TableRow>[
          ...items.asMap().entries.map(
            (entry) => TableRow(
              verticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                // Record
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 4,
                  ),
                  child: Text(
                    (entry.key + 1).toString(),
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.right,
                  ),
                ),
                // Area
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.regionName ?? '',
                    style: defaultContentTableTextStyle,
                  ),
                ),
                // Location
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.shelf ?? '',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // Section
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    '-',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // Shelf
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.rack ?? '-',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // Face
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    '-',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // Dept
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    '-',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // SkuCode
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.barcode ?? '',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // ItemName
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.itemName ?? '',
                    style: defaultContentTableTextStyle,
                  ),
                ),
                // Price
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.price?.toCurrency ?? '',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.right,
                  ),
                ),
                // Qty
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.quantity.toString(),
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.right,
                  ),
                ),
                // Facing
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    '-',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      Table(
        border: TableBorder(
          bottom: BorderSide(style: BorderStyle.solid, width: 0.5),
          top: BorderSide(style: BorderStyle.solid, width: 0.5),
        ),
        columnWidths: const {
          0: FlexColumnWidth(3),
          1: FlexColumnWidth(1), // Amount
          2: FlexColumnWidth(1), // Quantity
          3: FlexColumnWidth(1), // Records
        },
        children: [
          TableRow(
            decoration: const BoxDecoration(color: PdfColors.grey200),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: Text(
                  '<<**ShelfTotal**>>',
                  style: TextStyle(fontSize: 8),
                  textAlign: TextAlign.center,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Amount: ', style: TextStyle(fontSize: 8)),
                    Text(
                      '${items.totalAmountCurrency}',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Quantity: ', style: TextStyle(fontSize: 8)),
                    Text(
                      '${items.totalQuantity?.round()}',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Records: ', style: TextStyle(fontSize: 8)),
                    Text(
                      '${items.length}',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ];
  }

  static Future<Uint8List> generateSamplingTable(
    InventoryEntity inventory,
    List<SamplingItemEntity> samplingItems,
  ) async {
    Map<String, Map<String, Map<String, List<SamplingItemEntity>>>> data =
        samplingItems.toNestedMap;
    List<Widget> widgets = [
      Text('Company Name:  '),
      Text(
        'FamilyMart VietNam Joint Stock',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      Text('InventoryDate:  ', textAlign: TextAlign.right),
      Text(
        '${inventory.date?.replaceAll('-', '/')}',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      Text('Store Name:  '),
      Text(
        '${inventory.storeId} - ${inventory.storeName}',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      Text('Print Date:  ', textAlign: TextAlign.right),
      Text(
        DateTime.now().toyyyyMMddhhmmssWithSlash,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      Text('Employee:  '),
      Text('-', style: TextStyle(fontWeight: FontWeight.bold)),
    ];
    final defaultHeaderTableTextStyle = TextStyle(
      fontSize: 8,
      fontWeight: FontWeight.bold,
    );

    final pdf = Document();
    pdf.addPage(
      MultiPage(
        pageTheme: PageTheme(
          margin: const EdgeInsets.all(16),
          pageFormat: PdfPageFormat.a4,
          theme: ThemeData.withFont(
            base: Font.ttf(
              await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
            ),
            bold: Font.ttf(
              await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
            ),
          ),
        ),
        footer: (context) {
          return Center(
            child: Text('Page ${context.pageNumber} of ${context.pagesCount}'),
          );
        },
        header: (context) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Header(
                level: 0,
                child: Center(
                  child: Text(
                    '<<Sampling DetailedList>>',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
                decoration: BoxDecoration(),
              ),
              ...List.generate(
                3,
                (index) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: widgets
                      .sublist(
                        index * 4,
                        (index * 4 + 4) > widgets.length
                            ? widgets.length
                            : (index * 4 + 4),
                      )
                      .asMap()
                      .entries
                      .map(
                        (e) => Expanded(
                          flex: e.key % 2 == 0 ? 2 : 3,
                          child: e.value,
                        ),
                      )
                      .toList(),
                ),
              ),
              if (context.pageNumber == 1) ...[
                SizedBox(height: 8),
                Text('Area/Location/Section order view'),
                SizedBox(height: 8),
                SizedBox(height: 8),
                Divider(height: 1),
                SizedBox(height: 1),
                Divider(height: 1),
                SizedBox(height: 4),
                Text('MissCause (Encircle Corresponding Item)'),
                SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('1Qty Mi', textAlign: TextAlign.center),
                      ),
                      Expanded(
                        child: Text('1Qty Ex', textAlign: TextAlign.center),
                      ),
                      Expanded(
                        child: Text('2Qty Mi', textAlign: TextAlign.center),
                      ),
                      Expanded(
                        child: Text('2Qty Ex', textAlign: TextAlign.center),
                      ),
                      Expanded(
                        child: Text('Mixed C', textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('Item Mi', textAlign: TextAlign.center),
                      ),
                      Expanded(
                        child: Text('Others', textAlign: TextAlign.center),
                      ),
                      Expanded(child: Text('')),
                      Expanded(child: Text('')),
                      Expanded(child: Text('')),
                    ],
                  ),
                ),
                SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Text(
                          '(Note) Use the red ballpoint pen. Mark on sheet when required',
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text('ACC'),
                            SizedBox(height: 4),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: PdfColors.black,
                                  width: 1,
                                ),
                              ),
                              child: Center(child: SizedBox(height: 60)),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text('Store Person'),
                            SizedBox(height: 4),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: PdfColors.black,
                                  width: 1,
                                ),
                              ),
                              child: Center(child: SizedBox(height: 60)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
              ],
              Table(
                children: <TableRow>[
                  TableRow(
                    decoration: const BoxDecoration(color: PdfColors.grey300),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Record',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Area',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Location',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Section',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Shelf',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Face',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Dept',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'SkuCode',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'ItemName',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Price',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Qty',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 2,
                        ),
                        child: Text(
                          'Samp. Qty',
                          style: defaultHeaderTableTextStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ],
                border: TableBorder(
                  top: BorderSide(
                    color: PdfColors.black,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                  bottom: BorderSide(
                    color: PdfColors.black,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
                columnWidths: {
                  // Record
                  0: const FlexColumnWidth(2.5),
                  // Area
                  1: const FlexColumnWidth(4),
                  // Location
                  2: const FlexColumnWidth(3.5),
                  // Section
                  3: const FlexColumnWidth(3),
                  // Shelf
                  4: const FlexColumnWidth(2.5),
                  // Face
                  5: const FlexColumnWidth(2.5),
                  // Dept
                  6: const FlexColumnWidth(2.5),
                  // SkuCode
                  7: const FlexColumnWidth(5.5),
                  // ItemName
                  8: const FlexColumnWidth(8),
                  // Price
                  9: const FlexColumnWidth(4),
                  // Quantity
                  10: const FlexColumnWidth(3),
                  // Sampling Quantity
                  11: const FlexColumnWidth(5),
                },
              ),
            ],
          );
        },
        build: (context) {
          return [
            ...data.entries.expand(
              (areaEntry) => areaEntry.value.entries.expand((locationEntry) {
                int index = 0;
                return locationEntry.value.entries.expand((sectionEntry) {
                  index++;
                  final isLastPage =
                      index == locationEntry.value.entries.length;
                  return buildListSamplingItems(
                    sectionEntry.value,
                    pdf,
                    isLastPage,
                  );
                });
              }),
            ),
          ];
        },
      ),
    );
    return await pdf.save();
  }

  static List<Widget> buildListSamplingItems(
    List<SamplingItemEntity> items,
    Document pdf,
    bool isLastPage,
  ) {
    final defaultContentTableTextStyle = const TextStyle(fontSize: 8);
    return [
      Table(
        border: TableBorder(
          horizontalInside: BorderSide(style: BorderStyle.dashed, width: 0.5),
          bottom: BorderSide(style: BorderStyle.dashed, width: 0.5),
          top: BorderSide(style: BorderStyle.dashed, width: 0.5),
          left: BorderSide(style: BorderStyle.dashed, width: 0.5),
          right: BorderSide(style: BorderStyle.dashed, width: 0.5),
        ),
        columnWidths: {
          // Record
          0: const FlexColumnWidth(2.5),
          // Area
          1: const FlexColumnWidth(4),
          // Location
          2: const FlexColumnWidth(3.5),
          // Section
          3: const FlexColumnWidth(3),
          // Shelf
          4: const FlexColumnWidth(2.5),
          // Face
          5: const FlexColumnWidth(2.5),
          // Dept
          6: const FlexColumnWidth(2.5),
          // SkuCode
          7: const FlexColumnWidth(5.5),
          // ItemName
          8: const FlexColumnWidth(8),
          // Price
          9: const FlexColumnWidth(4),
          // Quantity
          10: const FlexColumnWidth(3),
          // Sampling Quantity
          11: const FlexColumnWidth(5),
        },
        children: <TableRow>[
          ...items.asMap().entries.map(
            (entry) => TableRow(
              verticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                // Record
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 4,
                  ),
                  child: Text(
                    (entry.key + 1).toString(),
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.right,
                  ),
                ),
                // Area
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.region ?? '',
                    style: defaultContentTableTextStyle,
                  ),
                ),
                // Location
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.shelf ?? '',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // Section
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    '-',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // Shelf
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.rack ?? '-',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // Face
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    '-',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // Dept
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    '-',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // SkuCode
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.barcode ?? '',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // ItemName
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.name ?? '',
                    style: defaultContentTableTextStyle,
                  ),
                ),
                // Price
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.price?.toCurrency ?? '',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.right,
                  ),
                ),
                // Qty
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    entry.value.quantity.toString(),
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.right,
                  ),
                ),
                // Sampling Qty
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Text(
                    '',
                    style: defaultContentTableTextStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      Table(
        border: TableBorder(
          bottom: BorderSide(style: BorderStyle.solid, width: 0.5),
          top: BorderSide(style: BorderStyle.solid, width: 0.5),
        ),
        columnWidths: const {
          0: FlexColumnWidth(3),
          1: FlexColumnWidth(1), // Amount
          2: FlexColumnWidth(1), // Quantity
          3: FlexColumnWidth(1), // Difference
          4: FlexColumnWidth(1), // Records
        },
        children: [
          TableRow(
            decoration: const BoxDecoration(color: PdfColors.grey200),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: Text(
                  '<<**ShelfTotal**>>',
                  style: TextStyle(fontSize: 8),
                  textAlign: TextAlign.center,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Amount: ', style: TextStyle(fontSize: 8)),
                    Text(
                      '${items.totalAmountCurrency}',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Quantity: ', style: TextStyle(fontSize: 8)),
                    Text(
                      '${items.totalQuantity?.round()}',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Differences: ', style: TextStyle(fontSize: 8)),
                    Text(
                      '_\u2006_\u2006_\u2006_\u2006_',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Records: ', style: TextStyle(fontSize: 8)),
                    Text(
                      '${items.length}',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      if (!isLastPage) NewPage(),
    ];
  }
}
