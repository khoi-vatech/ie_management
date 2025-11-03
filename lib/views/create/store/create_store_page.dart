import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'create_store_controller.dart';

class CreateStorePage extends GetView<CreateStoreController> {
  const CreateStorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ValueListenableBuilder(
          valueListenable: controller.isLoading,
          builder: (context, value, child) {
            return ElevatedButton(
              onPressed: value
                  ? null
                  : () {
                      controller.filePicker(context);
                    },
              child: value
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Create Stores'),
            );
          },
        ),
      ),
    );
  }
}
