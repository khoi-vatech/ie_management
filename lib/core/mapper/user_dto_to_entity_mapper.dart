import '../../entities/dto/responses/user_response_dto.dart';
import '../../entities/user_entity.dart';

class UserDtoToEntityMapper {
  static UserEntity map(UserResponseDto dto) {
    return   UserEntity(
      username: dto.ma,
      name: dto.ten,
      phone: dto.sdt,
    );
  }
}
