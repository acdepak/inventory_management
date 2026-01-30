import 'package:inventory_management/controllers/dashboard_controller.dart';
import 'package:inventory_management/view/global_widgets/layout.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());

    return Layout(
      title: 'Aqore Sales Book',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              spacing: 20,
              runSpacing: 30,
              crossAxisAlignment: WrapCrossAlignment.start,
              alignment: WrapAlignment.spaceAround,
              children: controller.addPages.map((item) {
                return _buildIconButton(
                  icon: item['icon'],
                  label: item['label'],
                  page: item['page'],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildIconButton({
  required IconData icon,
  required String label,
  required Widget page,
}) {
  return SizedBox(
    width: 90,
    child: InkWell(
      onTap: () => Get.to(() => page),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        spacing: 2.0,
        children: [
          Icon(icon, size: 50),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.0, height: 1.2),
          ),
        ],
      ),
    ),
  );
}
