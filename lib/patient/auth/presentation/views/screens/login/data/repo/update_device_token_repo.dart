part of 'update_device_token_repo_impl.dart';
abstract interface class UpdateDeviceTokenRepo{
  Future<Either<Failure, void>> updateDeviceToken({
    required String deviceToken,
});
}