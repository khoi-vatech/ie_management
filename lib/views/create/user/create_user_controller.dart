import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../core/repos/remote/user_repo.dart';
import '../../../utils/app_enums.dart';
import '../../../core/repos/local/local_storage_repo.dart';
import '../../../core/repos/remote/auth_repo.dart';
import '../../../entities/arguments/title_message_argument.dart';
import '../../../utils/app_state.dart';

class CreateUserController extends GetxController {
  final AppState appState;
  final AuthRepo authRepo;
  final UserRepo userRepo;
  final LocalStorageRepo localStorageRepo;
  ValueNotifier<bool> isLoading = ValueNotifier(false);

  CreateUserController({
    required this.appState,
    required this.authRepo,
    required this.userRepo,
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
      if (xfile.name.contains('.xls') || xfile.name.contains('.csv')) {
        final res = await userRepo.upload(xfile);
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
