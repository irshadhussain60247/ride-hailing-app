import '../../domain/entities/user_entity.dart';
import '../models/user_model.dart';

extension UserModelMapper on UserModel {
  UserEntity toEntity() => UserEntity(
        id: id,
        name: name,
        email: email,
        phone: phone,
        rating: rating,
      );
}

extension UserEntityMapper on UserEntity {
  UserModel toModel() => UserModel(
        id: id,
        name: name,
        email: email,
        phone: phone,
        rating: rating,
      );
}
