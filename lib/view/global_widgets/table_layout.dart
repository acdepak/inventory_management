import 'package:flutter/material.dart';

class TableLayout extends StatelessWidget {
  final List<DataColumn> columns;
  final List<DataRow> rows;
  final Widget? footer;

  const TableLayout({
    super.key,
    required this.columns,
    required this.rows,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: constraints.maxWidth,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(Colors.grey[200]),
                    horizontalMargin: 8.0,
                    columnSpacing: 10,
                    border: TableBorder(
                      verticalInside: BorderSide(
                        width: 1,
                        style: BorderStyle.solid,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    showBottomBorder: true,
                    columns: columns,
                    rows: rows,
                  ),
                ),
                if (footer != null) footer!,
              ],
            ),
          ),
        );
      },
    );
  }
}
