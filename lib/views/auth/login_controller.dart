import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../core/mapper/user_dto_to_entity_mapper.dart';
import '../../../entities/user_entity.dart';
import '../../../core/repos/local/local_storage_repo.dart';
import '../../../core/repos/remote/auth_repo.dart';
import '../../../core/repos/remote/product_repo.dart';
import '../../../utils/app_state.dart';
import '../../entities/arguments/title_message_argument.dart';
import '../../entities/dto/responses/user_response_dto.dart';
import '../../utils/app_enums.dart';

class LoginController extends GetxController {
  final AppState appState;
  final AuthRepo authRepo;
  final ProductRepo productRepo;
  final LocalStorageRepo localStorageRepo;
  RxBool isLoading = RxBool(false);
  final RxBool isPasswordVisible = false.obs;
  Rx<String> username = ''.obs;
  Rx<String> password = ''.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.toggle();
  }

  LoginController({
    required this.appState,
    required this.authRepo,
    required this.productRepo,
    required this.localStorageRepo,
  });

  @override
  Future<void> onInit() async {
    super.onInit();
  }

  void onChangedUsername(String value) {
    username.value = value;
  }

  void onChangedPassword(String value) {
    password.value = value;
  }

  Future<void> login(BuildContext context) async {
    if (username.value.trim().isEmpty || password.value.trim().isEmpty) {
      return;
    }
    isLoading.value = true;
    final response = await authRepo.login(
      username: username.value.trim(),
      password: password.value.trim(),
    );
    isLoading.value = false;
    response.fold(
      (l) async {
        await context.push(
          DialogNav.ok.path,
          extra: TitleMessageArgument(
            title: 'Login Failed',
            message: l.message,
          ),
        );
      },
      (r) async {
        if (r.code == 100 && r.data is UserResponseDto) {
          UserEntity user = UserDtoToEntityMapper.map(
            r.data as UserResponseDto,
          );
          final expired = DateTime.now().add(Duration(days: 1));
          appState.set(user: user, time: expired);
          localStorageRepo.login(user: user, time: expired);
          context.go(MainNav.report.path);
        } else {
          await context.push(
            DialogNav.ok.path,
            extra: TitleMessageArgument(
              title: 'Login Failed',
              message: r.message,
            ),
          );
        }
      },
    );
  }
}
