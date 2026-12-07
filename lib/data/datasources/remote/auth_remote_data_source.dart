import '../../../core/constants/api_endpoints.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/network/dio_client.dart';
import '../../models/user_model.dart';

class AuthRemoteDataSource {
  final DioClient _client;

  AuthRemoteDataSource(this._client);

  Future<UserModel> fetchCurrentUser() async {
    final response = await _client.get(ApiEndpoints.currentUser);
    final data = response.data;
    if (data is! Map<String, dynamic> || !data.containsKey('id')) {
      throw const UnexpectedResponseException(
        'Unexpected user profile payload.',
      );
    }
    return UserModel.fromJson(data);
  }
}
