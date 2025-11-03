import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/app_enums.dart';
import '../../../core/repos/local/local_storage_repo.dart';
import '../../../core/repos/remote/auth_repo.dart';
import '../../../core/repos/remote/product_repo.dart';
import '../../../entities/arguments/title_message_argument.dart';
import '../../../utils/app_state.dart';

class CreateItemController extends GetxController {
  final AppState appState;
  final AuthRepo authRepo;
  final ProductRepo productRepo;
  final LocalStorageRepo localStorageRepo;
  ValueNotifier<bool> isLoading = ValueNotifier(false);

  CreateItemController({
    required this.appState,
    required this.authRepo,
    required this.productRepo,
    required this.localStorageRepo,
  });


  @override
  Future<void> onInit() async {
    super.onInit();
  }

  Future<void> filePicker(BuildContext context) async {
    isLoading.value = true;
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
    );
    if (result != null && result.xFiles.isNotEmpty) {
      final xfile = result.xFiles.first;
      if (xfile.name.contains('.xls')) {
        final res = await productRepo.upload(xfile);
        await res.fold(
          (l) async => await context.push(
            DialogNav.ok.path,
            extra: TitleMessageArgument(title: 'Error', message: l.message),
          ),
          (r) async => await context.push(
            DialogNav.ok.path,
            extra: TitleMessageArgument(title: 'Success', message: r),
          ),
        );
      }
    }
    isLoading.value = false;
  }
}
