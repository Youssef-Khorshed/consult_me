import 'dart:developer';

import 'package:consult_me/core/Api/dio_concumer.dart';
import 'package:dartz/dartz.dart';
import '../../../../../../../../core/Api/end_point.dart';
import '../../../../../../../../core/Network/local/secure_storage.dart';
import '../../../../../../../../core/error/fauiluire.dart';

part 'update_device_token_repo.dart';

class UpdateDeviceTokenRepoImpl implements UpdateDeviceTokenRepo{
  final DioConsumer apiConsumer;
  const UpdateDeviceTokenRepoImpl(this.apiConsumer);
  @override
  Future<Either<Failure, void>> updateDeviceToken({required String deviceToken}) async {
    log("id is " "${await SharedPreferencesService.read(SharedPreferencesService.idpationt)}");
    if(await SharedPreferencesService.read(SharedPreferencesService.idpationt) == null) return left(CacheFailure());
    final result = await apiConsumer.put(
      EndPoint.updateDeviceToken,
      data: {
        "deviceToken": deviceToken,
        "patientId": await SharedPreferencesService.read(SharedPreferencesService.idpationt)
      }
    );

    return result.fold((l) => Left(l), (r) => Right(r));

  }

}